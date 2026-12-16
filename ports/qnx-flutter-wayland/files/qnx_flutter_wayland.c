// qnx-flutter-wayland: a small Flutter embedder for QNX Neutrino on Wayland
// (labwc): the engine's software renderer draws into wl_shm buffers of an
// xdg-shell toplevel; wl_pointer events become Flutter pointer events and
// wl_keyboard events (through libxkbcommon) Flutter key events, the
// "flutter/keyevent" messages and text for the "flutter/textinput" channel.
//
//   qnx-flutter-wayland <bundle dir>
//     <bundle dir>/flutter_assets/   (flutter build bundle)
//     <bundle dir>/libapp.so         (gen_snapshot --snapshot_kind=app-aot-elf)
//     <bundle dir>/icudtl.dat        (optional: else the engine's, ICU_DATA_DEFAULT)
//
// The platform task runner is this thread's loop: poll(2) on the Wayland
// display fd and a wake-up pipe, with the next task's (or key repeat's) time
// as the timeout. Everything but the frame copy (raster thread) runs here.
//
// Keyboard: done the way Flutter's Linux (GTK) embedder does it, so that the
// framework sees the same events as on a Linux desktop: every key goes to the
// engine as a FlutterKeyEvent (physical key = USB HID usage from the XKB
// keycode, logical key from the keysym, tables of flutter_key_mapping.h) and
// as a "flutter/keyevent" JSON message in GTK's form (keymap "linux", toolkit
// "gtk"). When neither is handled by the app, a key with a character is typed
// into the text input client (TextField), as GTK's input method would do (no
// compose or IME: the UTF-8 character of the key's keysym). Key repeat follows
// wl_keyboard.repeat_info.
//
// Scale: the buffer scale is the surface's preferred_buffer_scale (wl_surface
// version 6), else the largest scale of the outputs the window is on; it is
// the device pixel ratio the app gets. QNX_FLUTTER_SCALE=<n> sets it.
//
// Renderer (--renderer auto|gl|sw): the engine's software renderer (auto, sw),
// or OpenGL ES (Skia GL or Impeller; only when asked for with gl) into an
// offscreen framebuffer that is read back into the same wl_shm buffers. With
// GL read back through the CPU, the software renderer was the faster of the
// two on the boards measured, so auto does not pick GL. libEGL/libGLESv2 are
// opened at run time, never linked, so the program also starts where there
// is no GL.
#define _QNX_SOURCE 1
#include <dlfcn.h>
#include <errno.h>
#include <fcntl.h>
#include <limits.h>
#include <poll.h>
#include <stdarg.h>
#include <pthread.h>
#include <signal.h>
#include <stdbool.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/mman.h>
#include <sys/wait.h>
#include <time.h>
#include <unistd.h>

#include <wayland-client.h>
#include <xkbcommon/xkbcommon.h>

// EGL and GLES are reached through function pointers only (dlopen): no
// prototypes, so a direct call cannot slip in and add them to DT_NEEDED
#define EGL_EGL_PROTOTYPES 0
#define GL_GLES_PROTOTYPES 0
#include <EGL/egl.h>
#include <EGL/eglext.h>
#include <GLES2/gl2.h>
#include <GLES2/gl2ext.h>
#include <GLES3/gl3.h>  // pixel pack buffers and sync objects (the asynchronous read-back)

#include "flutter_embedder.h"
#include "flutter_key_mapping.h"
#include "xdg-shell-client-protocol.h"

#ifndef ICU_DATA_DEFAULT
#define ICU_DATA_DEFAULT "/usr/local/share/flutter/icudtl.dat"
#endif

#define MAX_TASKS 1024
// three buffers: the compositor can hold one on screen and one queued while
// the engine draws into the third (with two, frames were dropped while both
// were still held, which capped animation at a third of the output rate)
#define NBUF 3
#define MAX_OUTPUTS 8
#define MAX_PRESSED 64

// GDK modifier bits: the "modifiers" of GTK key messages and the state the
// framework's RawKeyEventDataLinux reads
#define GDK_SHIFT_MASK (1u << 0)
#define GDK_LOCK_MASK (1u << 1)
#define GDK_CONTROL_MASK (1u << 2)
#define GDK_MOD1_MASK (1u << 3)
#define GDK_MOD2_MASK (1u << 4)
#define GDK_MOD4_MASK (1u << 6)
#define GDK_META_MASK (1u << 28)

struct buf {
  struct wl_buffer* wl;
  void* data;
  int w, h, stride, scale;
  size_t size;
  bool busy;
};

struct output {
  struct wl_output* wl;
  uint32_t name;
  int scale;
  bool entered;
};

static struct {
  struct wl_display* display;
  struct wl_compositor* compositor;
  uint32_t compositor_version;
  struct wl_shm* shm;
  struct xdg_wm_base* wm_base;
  struct wl_seat* seat;
  struct wl_pointer* pointer;
  struct wl_keyboard* keyboard;
  struct wl_surface* surface;
  struct xdg_surface* xdg_surface;
  struct xdg_toplevel* toplevel;
  int width, height;          // current window size (surface coordinates)
  int scale;                  // buffer scale = device pixel ratio
  int pref_scale;             // wl_surface.preferred_buffer_scale, 0 = none yet
  int forced_scale;           // QNX_FLUTTER_SCALE, 0 = none
  struct output outputs[MAX_OUTPUTS];
  bool configured, closed;

  pthread_mutex_t buf_mu;     // buffers are swapped here and drawn on the raster thread
  struct buf bufs[NBUF];
  struct buf* last_presented;

  FlutterEngine engine;
  pthread_t platform_thread;
  pthread_mutex_t task_mu;
  struct { FlutterTask task; uint64_t target; } tasks[MAX_TASKS];
  int ntasks;
  int wake[2];

  double px, py;              // pointer position (surface coordinates)
  int64_t buttons;
  bool pointer_added;
  int fps_every;              // QNX_FLUTTER_FPS: report interval in seconds, 0 = off
  uint64_t fps_t0;
  int fps_n, fps_dropped;
  uint64_t copy_ns;           // time spent copying frames into wl_shm buffers (per fps interval)
  bool debug_input;            // QNX_FLUTTER_DEBUG_INPUT: log input events

  // keyboard
  struct xkb_context* xkb;
  struct xkb_keymap* keymap;
  struct xkb_state* kstate;
  int32_t repeat_rate, repeat_delay;     // keys per second (0 = off), ms
  uint32_t repeat_key;                   // XKB keycode repeating, 0 = none
  uint64_t repeat_next;                  // ns (engine clock)
  struct { uint64_t physical, logical; } pressed[MAX_PRESSED];
  int npressed;
  struct { uint64_t logical, physical; } mapping[MAX_PRESSED];
  int nmapping;
  bool shift_lock_pressed, caps_lock_pressed, num_lock_pressed;
  bool sent_any_key_event;

  // text input client ("flutter/textinput")
  int64_t client;              // -1 = none
  char input_action[64];
  bool multiline, delta_model;
  uint16_t* text;              // UTF-16, as the framework counts offsets
  size_t text_len, text_cap;
  long sel_base, sel_extent, comp_base, comp_extent;
} g = {.width = 480, .height = 640, .scale = 1, .client = -1, .repeat_rate = 25, .repeat_delay = 600};

static uint64_t now_ns(void) { return FlutterEngineGetCurrentTime(); }

static void wake_up(void) {
  char c = 1;
  (void)!write(g.wake[1], &c, 1);
}

// ---- small growable string ----

struct sbuf { char* p; size_t n, cap; };

static void sb_add(struct sbuf* b, const char* s, size_t n) {
  if (b->n + n + 1 > b->cap) {
    size_t c = b->cap ? b->cap * 2 : 256;
    while (c < b->n + n + 1) c *= 2;
    char* p = realloc(b->p, c);
    if (!p) return;
    b->p = p; b->cap = c;
  }
  memcpy(b->p + b->n, s, n);
  b->n += n;
  b->p[b->n] = 0;
}
static void sb_str(struct sbuf* b, const char* s) { sb_add(b, s, strlen(s)); }
static void sb_fmt(struct sbuf* b, const char* fmt, ...) __attribute__((format(printf, 2, 3)));
static void sb_fmt(struct sbuf* b, const char* fmt, ...) {
  char tmp[256];
  va_list ap;
  va_start(ap, fmt);
  int n = vsnprintf(tmp, sizeof tmp, fmt, ap);
  va_end(ap);
  if (n > 0) sb_add(b, tmp, (size_t)n < sizeof tmp ? (size_t)n : sizeof tmp - 1);
}
// a JSON string of UTF-16 text (everything outside printable ASCII as \uXXXX)
static void sb_json_u16(struct sbuf* b, const uint16_t* s, size_t n) {
  sb_str(b, "\"");
  for (size_t i = 0; i < n; i++) {
    uint16_t c = s[i];
    if (c == '"' || c == '\\') { char e[2] = {'\\', (char)c}; sb_add(b, e, 2); }
    else if (c >= 0x20 && c < 0x7f) { char e = (char)c; sb_add(b, &e, 1); }
    else sb_fmt(b, "\\u%04x", c);
  }
  sb_str(b, "\"");
}

// ---- UTF-8 / UTF-16 ----

static size_t utf8_to_u16(const char* s, uint16_t* out, size_t max) {
  size_t n = 0;
  const unsigned char* p = (const unsigned char*)s;
  while (*p) {
    uint32_t cp;
    int extra;
    if (*p < 0x80) { cp = *p; extra = 0; }
    else if ((*p & 0xe0) == 0xc0) { cp = *p & 0x1f; extra = 1; }
    else if ((*p & 0xf0) == 0xe0) { cp = *p & 0x0f; extra = 2; }
    else if ((*p & 0xf8) == 0xf0) { cp = *p & 0x07; extra = 3; }
    else { p++; continue; }
    p++;
    for (int i = 0; i < extra && (*p & 0xc0) == 0x80; i++, p++) cp = (cp << 6) | (*p & 0x3f);
    if (cp >= 0x10000) {
      if (n + 2 > max) break;
      cp -= 0x10000;
      out[n++] = (uint16_t)(0xd800 | (cp >> 10));
      out[n++] = (uint16_t)(0xdc00 | (cp & 0x3ff));
    } else {
      if (n + 1 > max) break;
      out[n++] = (uint16_t)cp;
    }
  }
  return n;
}

static void put_utf8(struct sbuf* b, uint32_t cp) {
  char o[4];
  if (cp < 0x80) { o[0] = (char)cp; sb_add(b, o, 1); }
  else if (cp < 0x800) { o[0] = (char)(0xc0 | (cp >> 6)); o[1] = (char)(0x80 | (cp & 0x3f)); sb_add(b, o, 2); }
  else if (cp < 0x10000) {
    o[0] = (char)(0xe0 | (cp >> 12)); o[1] = (char)(0x80 | ((cp >> 6) & 0x3f)); o[2] = (char)(0x80 | (cp & 0x3f));
    sb_add(b, o, 3);
  } else {
    o[0] = (char)(0xf0 | (cp >> 18)); o[1] = (char)(0x80 | ((cp >> 12) & 0x3f));
    o[2] = (char)(0x80 | ((cp >> 6) & 0x3f)); o[3] = (char)(0x80 | (cp & 0x3f));
    sb_add(b, o, 4);
  }
}

static void u16_to_utf8(struct sbuf* b, const uint16_t* s, size_t n) {
  for (size_t i = 0; i < n; i++) {
    uint32_t cp = s[i];
    if (cp >= 0xd800 && cp < 0xdc00 && i + 1 < n && s[i + 1] >= 0xdc00 && s[i + 1] < 0xe000) {
      cp = 0x10000 + ((cp - 0xd800) << 10) + (s[i + 1] - 0xdc00);
      i++;
    }
    put_utf8(b, cp);
  }
}

// ---- a small JSON reader (the JSON message and method codecs) ----

struct jv {
  char t;            // 'n' number, 's' string, 'b' bool, 'z' null, 'a' array, 'o' object
  double num;
  char* s;           // UTF-8
  int n;
  struct jv* v;      // array items / object values
  char** k;          // object keys
};

static void jv_free(struct jv* j) {
  if (!j) return;
  free(j->s);
  for (int i = 0; i < j->n; i++) {
    jv_free(&j->v[i]);
    if (j->k) free(j->k[i]);
  }
  free(j->v);
  free(j->k);
  memset(j, 0, sizeof *j);
}

static void js_ws(const char** p, const char* e) {
  while (*p < e && (**p == ' ' || **p == '\t' || **p == '\n' || **p == '\r')) (*p)++;
}

static int js_hex4(const char* p, const char* e, uint32_t* out) {
  if (e - p < 4) return -1;
  uint32_t v = 0;
  for (int i = 0; i < 4; i++) {
    char c = p[i];
    v <<= 4;
    if (c >= '0' && c <= '9') v |= (uint32_t)(c - '0');
    else if (c >= 'a' && c <= 'f') v |= (uint32_t)(c - 'a' + 10);
    else if (c >= 'A' && c <= 'F') v |= (uint32_t)(c - 'A' + 10);
    else return -1;
  }
  *out = v;
  return 0;
}

static int js_string(const char** p, const char* e, char** out) {
  struct sbuf b = {0};
  (*p)++;  // "
  while (*p < e && **p != '"') {
    char c = **p;
    if (c != '\\') { sb_add(&b, *p, 1); (*p)++; continue; }
    (*p)++;
    if (*p >= e) break;
    c = **p;
    (*p)++;
    switch (c) {
      case 'n': sb_str(&b, "\n"); break;
      case 't': sb_str(&b, "\t"); break;
      case 'r': sb_str(&b, "\r"); break;
      case 'b': sb_str(&b, "\b"); break;
      case 'f': sb_str(&b, "\f"); break;
      case 'u': {
        uint32_t cp, lo;
        if (js_hex4(*p, e, &cp) != 0) { free(b.p); return -1; }
        *p += 4;
        if (cp >= 0xd800 && cp < 0xdc00 && e - *p >= 6 && (*p)[0] == '\\' && (*p)[1] == 'u' &&
            js_hex4(*p + 2, e, &lo) == 0 && lo >= 0xdc00 && lo < 0xe000) {
          cp = 0x10000 + ((cp - 0xd800) << 10) + (lo - 0xdc00);
          *p += 6;
        }
        put_utf8(&b, cp);
        break;
      }
      default: sb_add(&b, &c, 1); break;  // \" \\ \/
    }
  }
  if (*p >= e) { free(b.p); return -1; }
  (*p)++;  // "
  if (!b.p) sb_add(&b, "", 0);
  *out = b.p ? b.p : strdup("");
  return 0;
}

static int js_value(const char** p, const char* e, struct jv* j, int depth) {
  memset(j, 0, sizeof *j);
  if (depth > 32) return -1;
  js_ws(p, e);
  if (*p >= e) return -1;
  char c = **p;
  if (c == '"') { j->t = 's'; return js_string(p, e, &j->s); }
  if (c == '{' || c == '[') {
    bool obj = c == '{';
    j->t = obj ? 'o' : 'a';
    (*p)++;
    js_ws(p, e);
    if (*p < e && **p == (obj ? '}' : ']')) { (*p)++; return 0; }
    for (;;) {
      char* key = NULL;
      if (obj) {
        js_ws(p, e);
        if (*p >= e || **p != '"' || js_string(p, e, &key) != 0) return -1;
        js_ws(p, e);
        if (*p >= e || **p != ':') { free(key); return -1; }
        (*p)++;
      }
      struct jv* nv = realloc(j->v, sizeof *nv * (size_t)(j->n + 1));
      if (!nv) { free(key); return -1; }
      j->v = nv;
      if (obj) {
        char** nk = realloc(j->k, sizeof *nk * (size_t)(j->n + 1));
        if (!nk) { free(key); return -1; }
        j->k = nk;
        j->k[j->n] = key;
      }
      j->n++;
      if (js_value(p, e, &j->v[j->n - 1], depth + 1) != 0) return -1;
      js_ws(p, e);
      if (*p < e && **p == ',') { (*p)++; continue; }
      if (*p < e && **p == (obj ? '}' : ']')) { (*p)++; return 0; }
      return -1;
    }
  }
  if (e - *p >= 4 && strncmp(*p, "true", 4) == 0) { j->t = 'b'; j->num = 1; *p += 4; return 0; }
  if (e - *p >= 5 && strncmp(*p, "false", 5) == 0) { j->t = 'b'; j->num = 0; *p += 5; return 0; }
  if (e - *p >= 4 && strncmp(*p, "null", 4) == 0) { j->t = 'z'; *p += 4; return 0; }
  char tmp[64];
  size_t n = 0;
  while (*p + n < e && n < sizeof tmp - 1 && strchr("+-0123456789.eE", (*p)[n])) { tmp[n] = (*p)[n]; n++; }
  if (n == 0) return -1;
  tmp[n] = 0;
  j->t = 'n';
  j->num = strtod(tmp, NULL);
  *p += n;
  return 0;
}

static int jv_parse(const uint8_t* data, size_t size, struct jv* j) {
  const char* p = (const char*)data;
  if (js_value(&p, p + size, j, 0) != 0) { jv_free(j); return -1; }
  return 0;
}

static const struct jv* jv_get(const struct jv* o, const char* key) {
  if (!o || o->t != 'o') return NULL;
  for (int i = 0; i < o->n; i++)
    if (strcmp(o->k[i], key) == 0) return &o->v[i];
  return NULL;
}
static long jv_int(const struct jv* j, long dflt) { return j && j->t == 'n' ? (long)j->num : dflt; }

// ---- wl_shm buffers ----

static void buffer_release(void* data, struct wl_buffer* wl) {
  (void)wl;
  struct buf* b = data;
  pthread_mutex_lock(&g.buf_mu);
  b->busy = false;
  pthread_mutex_unlock(&g.buf_mu);
}
static const struct wl_buffer_listener buffer_listener = {buffer_release};

static void destroy_buf(struct buf* b) {
  if (b->wl) wl_buffer_destroy(b->wl);
  if (b->data) munmap(b->data, b->size);
  memset(b, 0, sizeof(*b));
}

static bool create_buf(struct buf* b, int w, int h, int scale) {
  int stride = w * 4;
  size_t size = (size_t)stride * h;
  char name[64];
  snprintf(name, sizeof name, "/qnx-flutter-%d-%p", getpid(), (void*)b);
  int fd = shm_open(name, O_RDWR | O_CREAT | O_EXCL, 0600);
  if (fd < 0) return false;
  shm_unlink(name);
  if (ftruncate(fd, (off_t)size) != 0) { close(fd); return false; }
  void* data = mmap(NULL, size, PROT_READ | PROT_WRITE, MAP_SHARED, fd, 0);
  if (data == MAP_FAILED) { close(fd); return false; }
  struct wl_shm_pool* pool = wl_shm_create_pool(g.shm, fd, (int32_t)size);
  b->wl = wl_shm_pool_create_buffer(pool, 0, w, h, stride, WL_SHM_FORMAT_ARGB8888);
  wl_shm_pool_destroy(pool);
  close(fd);
  b->data = data;
  b->w = w; b->h = h; b->stride = stride; b->size = size; b->scale = scale; b->busy = false;
  wl_buffer_add_listener(b->wl, &buffer_listener, b);
  return true;
}

// buffers in device pixels: the window size times the scale
static void resize_bufs(void) {
  int w = g.width * g.scale, h = g.height * g.scale;
  pthread_mutex_lock(&g.buf_mu);
  for (int i = 0; i < NBUF; i++) {
    destroy_buf(&g.bufs[i]);
    if (!create_buf(&g.bufs[i], w, h, g.scale)) fprintf(stderr, "wl_shm buffer %dx%d failed\n", w, h);
  }
  pthread_mutex_unlock(&g.buf_mu);
}

// ---- OpenGL ES state (the GL renderer below; declared here for the frame statistics) ----

#ifndef GL_RGBA8
#define GL_RGBA8 0x8058
#endif
#ifndef GL_DEPTH24_STENCIL8
#define GL_DEPTH24_STENCIL8 0x88F0
#endif
#ifndef GL_PACK_ROW_LENGTH
#define GL_PACK_ROW_LENGTH 0x0D02
#endif
#ifndef EGL_OPENGL_ES3_BIT_KHR
#define EGL_OPENGL_ES3_BIT_KHR 0x0040
#endif

// One of the two framebuffers the engine draws into with the asynchronous
// read-back (one only when synchronous): its own colour and depth/stencil
// renderbuffers; the reader thread reads the colour renderbuffer through a
// framebuffer object of its own context (framebuffers are not shared,
// renderbuffers are).
enum { SLOT_FREE, SLOT_RENDERING, SLOT_QUEUED, SLOT_READING };
struct gl_slot {
  GLuint fbo, color_rb, ds_rb;   // render context
  GLuint rd_fbo;                 // reader context
  int w, h;                      // size made, 0 = make it again
  bool bgra;                     // byte order of the frame queued
  GLsync fence;                  // signalled when the frame is drawn
  int state;
  uint64_t seq;                  // frame order
};

static struct {
  bool active;                   // the engine renders with GL
  void* egl_so;
  void* gles_so;
  EGLDisplay dpy;
  EGLConfig cfg;
  EGLContext ctx, res_ctx;       // raster thread, IO thread (resource uploads); one share group
  EGLSurface surf, res_surf;     // 1x1 pbuffers, or EGL_NO_SURFACE (EGL_KHR_surfaceless_context)
  bool surfaceless;
  int es;                        // context version: 3 or 2
  bool rgba8, packed_ds;         // renderbuffer formats: RGBA8, DEPTH24_STENCIL8
  bool bgra_read;                // glReadPixels in BGRA (GL_EXT_read_format_bgra) = wl_shm's byte order
  struct gl_slot slot[2];
  int cur;                       // the slot the engine draws into now
  int fbo_w, fbo_h;              // its size (0 = no complete framebuffer for this frame)
  uint8_t* pixels;               // read-back rows (the thread that reads)
  size_t pixels_size;
  uint64_t read_ns;              // time in glReadPixels (per fps interval)
  int nread;
  uint64_t raster_ns;            // asynchronous: raster thread time in the read-back callbacks
  int nraster;
  uint64_t wait_ns;              // asynchronous: the reader's wait for the frame's fence
  int nwait;
  int read_errors;               // read-backs that failed (logged a few times)
  // asynchronous read-back (GLES 3): the engine draws into the two
  // framebuffers in turn; a fence marks each finished frame and a reader
  // thread (own context in the share group) waits for it, reads the frame
  // with glReadPixels and copies it into a wl_shm buffer while the engine
  // draws the next one
  bool async;                    // set up for it (GLES 3, fences, a reader context)
  bool async_off;                // it failed at run time: synchronous from then on
  bool rd_started, rd_quit;
  int rd_ready;                  // 1 = the reader thread has its context, -1 = it could not
  pthread_t rd_thread;
  pthread_mutex_t rd_mu;
  pthread_cond_t rd_cv;
  EGLContext rd_ctx;
  EGLSurface rd_surf;
  uint64_t seq;
  // the framebuffer cannot be made: the platform thread restarts the engine
  // with the software renderer
  bool lost;
  int frames;                    // gl_fbo calls (frames asked for)
  int fault_fbo, fault_once;     // QNX_FLUTTER_GL_FAULT (tests): break the framebuffer from / at frame n
  char info[256];                // for the "renderer" line
  PFNEGLGETPROCADDRESSPROC GetProcAddress;
  PFNEGLGETDISPLAYPROC GetDisplay;
  PFNEGLINITIALIZEPROC Initialize;
  PFNEGLTERMINATEPROC Terminate;
  PFNEGLQUERYSTRINGPROC QueryString;
  PFNEGLBINDAPIPROC BindAPI;
  PFNEGLCHOOSECONFIGPROC ChooseConfig;
  PFNEGLCREATECONTEXTPROC CreateContext;
  PFNEGLDESTROYCONTEXTPROC DestroyContext;
  PFNEGLCREATEPBUFFERSURFACEPROC CreatePbufferSurface;
  PFNEGLDESTROYSURFACEPROC DestroySurface;
  PFNEGLMAKECURRENTPROC MakeCurrent;
  PFNEGLGETERRORPROC GetError;
  PFNEGLRELEASETHREADPROC ReleaseThread;
  PFNGLGETSTRINGPROC GetString;
  PFNGLGETERRORPROC glGetError_;
  PFNGLGETINTEGERVPROC GetIntegerv;
  PFNGLREADPIXELSPROC ReadPixels;
  PFNGLPIXELSTOREIPROC PixelStorei;
  PFNGLGENFRAMEBUFFERSPROC GenFramebuffers;
  PFNGLBINDFRAMEBUFFERPROC BindFramebuffer;
  PFNGLFRAMEBUFFERRENDERBUFFERPROC FramebufferRenderbuffer;
  PFNGLCHECKFRAMEBUFFERSTATUSPROC CheckFramebufferStatus;
  PFNGLGENRENDERBUFFERSPROC GenRenderbuffers;
  PFNGLBINDRENDERBUFFERPROC BindRenderbuffer;
  PFNGLRENDERBUFFERSTORAGEPROC RenderbufferStorage;
  PFNGLDELETEFRAMEBUFFERSPROC DeleteFramebuffers;
  PFNGLDELETERENDERBUFFERSPROC DeleteRenderbuffers;
  PFNGLFLUSHPROC Flush;
  // GLES 3 (NULL with GLES 2): fences for the asynchronous read-back, and
  // glBindBuffer to keep a pixel pack buffer of the engine out of the read
  PFNGLBINDBUFFERPROC BindBuffer;
  PFNGLFENCESYNCPROC FenceSync;
  PFNGLCLIENTWAITSYNCPROC ClientWaitSync;
  PFNGLDELETESYNCPROC DeleteSync;
} gl = {.dpy = EGL_NO_DISPLAY, .ctx = EGL_NO_CONTEXT, .res_ctx = EGL_NO_CONTEXT, .surf = EGL_NO_SURFACE,
        .res_surf = EGL_NO_SURFACE, .rd_ctx = EGL_NO_CONTEXT, .rd_surf = EGL_NO_SURFACE,
        .rd_mu = PTHREAD_MUTEX_INITIALIZER};

// Raster thread: copy a frame into a free buffer and show it. The rows are
// 32-bit pixels in BGRA byte order (WL_SHM_FORMAT_ARGB8888 on little-endian:
// the software renderer's order) unless swap_rb (RGBA, from GL); flip = the
// rows are bottom-up (GL's read-back order).
static bool present_rows(const void* src, size_t row_bytes, size_t height, bool flip, bool swap_rb) {
  pthread_mutex_lock(&g.buf_mu);
  struct buf* b = NULL;
  for (int i = 0; i < NBUF; i++)
    if (g.bufs[i].wl && !g.bufs[i].busy) { b = &g.bufs[i]; break; }
  if (b == NULL) {  // the compositor still holds them all: drop this frame
    g.fps_dropped++;
    pthread_mutex_unlock(&g.buf_mu);
    return true;
  }
  uint64_t t0 = g.fps_every ? now_ns() : 0;
  size_t rows = height < (size_t)b->h ? height : (size_t)b->h;
  size_t n = row_bytes < (size_t)b->stride ? row_bytes : (size_t)b->stride;
  for (size_t y = 0; y < rows; y++) {
    uint32_t* dst = (uint32_t*)((char*)b->data + y * b->stride);
    memcpy(dst, (const char*)src + (flip ? height - 1 - y : y) * row_bytes, n);
    if (swap_rb)
      for (size_t x = 0; x < n / 4; x++) {
        uint32_t p = dst[x];
        dst[x] = (p & 0xff00ff00u) | ((p >> 16) & 0xffu) | ((p & 0xffu) << 16);
      }
  }
  b->busy = true;
  g.last_presented = b;
  if (g.fps_every) {  // QNX_FLUTTER_FPS=<seconds>: frames presented per second
    uint64_t t = now_ns();
    g.copy_ns += t - t0;
    if (g.fps_t0 == 0) g.fps_t0 = t;
    g.fps_n++;
    if (t - g.fps_t0 >= (uint64_t)g.fps_every * 1000000000ULL) {
      // glReadPixels = time in glReadPixels (on the reader thread with the
      // asynchronous read-back); raster = what the read-back then still costs
      // the raster thread (fence, waiting for a free framebuffer)
      char glr[128] = "";
      if (gl.active && gl.nread) {
        int n = snprintf(glr, sizeof glr, ", glReadPixels %.2f ms/frame", gl.read_ns / 1e6 / gl.nread);
        if (gl.nraster)
          snprintf(glr + n, sizeof glr - n, " (reader thread), fence wait %.2f, raster %.2f ms/frame",
                   gl.nwait ? gl.wait_ns / 1e6 / gl.nwait : 0.0, gl.raster_ns / 1e6 / gl.nraster);
      }
      fprintf(stderr, "qnx-flutter-wayland: %.1f fps (%dx%d), %d frame(s) dropped, copy %.2f ms/frame%s\n",
              g.fps_n * 1e9 / (double)(t - g.fps_t0), b->w, b->h, g.fps_dropped, g.copy_ns / 1e6 / g.fps_n, glr);
      g.fps_t0 = t; g.fps_n = 0; g.fps_dropped = 0; g.copy_ns = 0;
      gl.read_ns = 0; gl.nread = 0; gl.raster_ns = 0; gl.nraster = 0; gl.wait_ns = 0; gl.nwait = 0;
    }
  }
  if (g.compositor_version >= WL_SURFACE_SET_BUFFER_SCALE_SINCE_VERSION)
    wl_surface_set_buffer_scale(g.surface, b->scale);
  wl_surface_attach(g.surface, b->wl, 0, 0);
  wl_surface_damage_buffer(g.surface, 0, 0, b->w, b->h);
  wl_surface_commit(g.surface);
  pthread_mutex_unlock(&g.buf_mu);
  wl_display_flush(g.display);
  return true;
}

// Software renderer: the engine's frame is 32-bit native = BGRA in memory.
static bool present(void* user_data, const void* allocation, size_t row_bytes, size_t height) {
  (void)user_data;
  return present_rows(allocation, row_bytes, height, false, false);
}

// ---- OpenGL ES renderer (GPU-PLAN path A: offscreen FBO read back into wl_shm) ----
//
// The engine (Skia GL or Impeller GLES) draws into a framebuffer object made
// here: an RGBA8 colour renderbuffer and a depth24/stencil8 one, sized to the
// frame the engine asks for. present reads it back with glReadPixels (BGRA
// when GL_EXT_read_format_bgra allows, else RGBA with red and blue swapped on
// the copy) and the rows go bottom-up into a free wl_shm buffer, so the
// compositor still only sees wl_shm (labwc with the pixman renderer is fine).
// EGL: Screen's default display; a GLES 3 context (else GLES 2) for the
// raster thread and one in its share group for the IO thread's uploads, both
// without a window surface (surfaceless, else a 1x1 pbuffer each). The GL
// state this code changes (framebuffer, renderbuffer and pixel pack buffer
// bindings, pack alignment) is put back, since Skia and Impeller keep their
// own record of it.
//
// Read-back: with GLES 3 it is asynchronous. The engine draws into two
// framebuffers in turn (it asks for one each frame: fbo_reset_after_present);
// present puts a fence after the frame and returns at once, and a reader
// thread with a third context of the share group waits for the fence, reads
// the colour renderbuffer with glReadPixels (through a framebuffer object of
// its own) and copies the frame into a wl_shm buffer while the engine draws
// the next frame into the other framebuffer. Frames are shown in order and
// as soon as they are read, the last one too (an app that stops drawing
// still shows its last frame). Both framebuffers busy = the raster thread
// waits for one. (glReadPixels into pixel pack buffers did not help: Mesa's
// V3D driver does the read inside that call, on the calling thread.)
// Without GLES 3 (or QNX_FLUTTER_GL_READ=sync), or when a fence wait fails,
// one framebuffer is read straight into memory on the raster thread.
// Errors: a BGRA read refused as a format (GL_INVALID_ENUM/OPERATION) turns to
// RGBA for good; any other read error (GL_INVALID_FRAMEBUFFER_OPERATION, ...)
// skips that frame only. A framebuffer that is not complete is made again
// with new renderbuffers; when that fails too, the engine is restarted with
// the software renderer (one log line).

static bool has_ext(const char* list, const char* name) {
  size_t n = strlen(name);
  for (const char* p = list; p && (p = strstr(p, name)) != NULL; p += n)
    if ((p == list || p[-1] == ' ') && (p[n] == ' ' || p[n] == 0)) return true;
  return false;
}

static void* gl_proc(void* user_data, const char* name) {
  (void)user_data;
  void* p = gl.gles_so ? dlsym(gl.gles_so, name) : NULL;
  if (!p && gl.GetProcAddress) p = (void*)gl.GetProcAddress(name);
  return p;
}

static void* open_lib(const char* env, const char* name1, const char* name2, char* why, size_t whyn) {
  const char* e = getenv(env);
  void* h = dlopen(e && *e ? e : name1, RTLD_NOW | RTLD_GLOBAL);
  if (!h && !(e && *e)) h = dlopen(name2, RTLD_NOW | RTLD_GLOBAL);
  if (!h) {
    const char* d = dlerror();
    snprintf(why, whyn, "cannot open %s (%s)", e && *e ? e : name1, d ? d : "dlopen failed");
  }
  return h;
}

// status of framebuffer fb (the render context is current; bindings kept)
static GLenum gl_fb_status(GLuint fb) {
  GLint old_fb = 0;
  gl.GetIntegerv(GL_FRAMEBUFFER_BINDING, &old_fb);
  gl.BindFramebuffer(GL_FRAMEBUFFER, fb);
  GLenum st = gl.CheckFramebufferStatus(GL_FRAMEBUFFER);
  gl.BindFramebuffer(GL_FRAMEBUFFER, (GLuint)old_fb);
  return st;
}

// (re)make slot s's framebuffer at w x h; the render context is current. 0
// when it is complete, else its status (and size 0: made again next time)
static GLenum gl_make_fbo(struct gl_slot* s, int w, int h) {
  GLint old_fb = 0, old_rb = 0;
  gl.GetIntegerv(GL_FRAMEBUFFER_BINDING, &old_fb);
  gl.GetIntegerv(GL_RENDERBUFFER_BINDING, &old_rb);
  if (!s->fbo) gl.GenFramebuffers(1, &s->fbo);
  if (!s->color_rb) gl.GenRenderbuffers(1, &s->color_rb);
  if (!s->ds_rb) gl.GenRenderbuffers(1, &s->ds_rb);
  // QNX_FLUTTER_GL_FAULT=fbo:<n> (tests): from frame n on, a colour buffer of no size = never complete
  int cw = w, ch = h;
  if (gl.fault_fbo && gl.frames >= gl.fault_fbo) cw = ch = 0;
  gl.BindRenderbuffer(GL_RENDERBUFFER, s->color_rb);
  gl.RenderbufferStorage(GL_RENDERBUFFER, gl.rgba8 ? GL_RGBA8 : GL_RGBA4, cw, ch);
  gl.BindRenderbuffer(GL_RENDERBUFFER, s->ds_rb);
  gl.RenderbufferStorage(GL_RENDERBUFFER, gl.packed_ds ? GL_DEPTH24_STENCIL8 : GL_STENCIL_INDEX8, w, h);
  gl.BindFramebuffer(GL_FRAMEBUFFER, s->fbo);
  gl.FramebufferRenderbuffer(GL_FRAMEBUFFER, GL_COLOR_ATTACHMENT0, GL_RENDERBUFFER, s->color_rb);
  if (gl.packed_ds) gl.FramebufferRenderbuffer(GL_FRAMEBUFFER, GL_DEPTH_ATTACHMENT, GL_RENDERBUFFER, s->ds_rb);
  gl.FramebufferRenderbuffer(GL_FRAMEBUFFER, GL_STENCIL_ATTACHMENT, GL_RENDERBUFFER, s->ds_rb);
  GLenum st = gl.CheckFramebufferStatus(GL_FRAMEBUFFER);
  gl.BindFramebuffer(GL_FRAMEBUFFER, (GLuint)old_fb);
  gl.BindRenderbuffer(GL_RENDERBUFFER, (GLuint)old_rb);
  if (st != GL_FRAMEBUFFER_COMPLETE) {
    s->w = s->h = 0;
    return st ? st : (GLenum)-1;
  }
  s->w = w;
  s->h = h;
  return 0;
}

// slot s's framebuffer and renderbuffers go (made anew by gl_make_fbo; the
// reader's framebuffer object on the old colour renderbuffer is re-attached
// before every read)
static void gl_drop_fbo(struct gl_slot* s) {
  if (s->fbo) gl.DeleteFramebuffers(1, &s->fbo);
  GLuint rb[2] = {s->color_rb, s->ds_rb};
  gl.DeleteRenderbuffers(2, rb);
  s->fbo = s->color_rb = s->ds_rb = 0;
  s->w = s->h = 0;
}

// GL cannot go on: the platform thread restarts the engine with the software renderer
static void gl_set_lost(const char* why) {
  if (gl.lost) return;
  gl.lost = true;
  fprintf(stderr, "qnx-flutter-wayland: %s: restarting the app with the software renderer\n", why);
  wake_up();
}

static void gl_reader_stop(void) {
  if (!gl.rd_started) return;
  pthread_mutex_lock(&gl.rd_mu);
  gl.rd_quit = true;
  pthread_cond_broadcast(&gl.rd_cv);
  pthread_mutex_unlock(&gl.rd_mu);
  pthread_join(gl.rd_thread, NULL);
  pthread_cond_destroy(&gl.rd_cv);
  gl.rd_started = false;
  gl.rd_quit = false;
  gl.rd_ready = 0;
}

static void gl_fini(void) {
  gl_reader_stop();  // it finishes the frames queued (shown, not lost), then ends
  if (gl.dpy != EGL_NO_DISPLAY) {
    gl.MakeCurrent(gl.dpy, EGL_NO_SURFACE, EGL_NO_SURFACE, EGL_NO_CONTEXT);
    if (gl.rd_ctx != EGL_NO_CONTEXT) gl.DestroyContext(gl.dpy, gl.rd_ctx);
    if (gl.res_ctx != EGL_NO_CONTEXT) gl.DestroyContext(gl.dpy, gl.res_ctx);
    if (gl.ctx != EGL_NO_CONTEXT) gl.DestroyContext(gl.dpy, gl.ctx);
    if (gl.rd_surf != EGL_NO_SURFACE) gl.DestroySurface(gl.dpy, gl.rd_surf);
    if (gl.res_surf != EGL_NO_SURFACE) gl.DestroySurface(gl.dpy, gl.res_surf);
    if (gl.surf != EGL_NO_SURFACE) gl.DestroySurface(gl.dpy, gl.surf);
    gl.Terminate(gl.dpy);
    if (gl.ReleaseThread) gl.ReleaseThread();
  }
  // the libraries stay loaded: some drivers do not survive dlclose
  gl.dpy = EGL_NO_DISPLAY;
  gl.ctx = gl.res_ctx = gl.rd_ctx = EGL_NO_CONTEXT;
  gl.surf = gl.res_surf = gl.rd_surf = EGL_NO_SURFACE;
  memset(gl.slot, 0, sizeof gl.slot);  // framebuffers, renderbuffers and fences went with the contexts
  gl.cur = 0;
  gl.fbo_w = gl.fbo_h = 0;
  gl.async = gl.async_off = false;
  gl.active = false;
  gl.lost = false;
  free(gl.pixels);
  gl.pixels = NULL;
  gl.pixels_size = 0;
}

#define GL_FAIL(...) do { snprintf(why, whyn, __VA_ARGS__); gl_fini(); return false; } while (0)
#define EGL_LOAD(f) do { if (!(gl.f = (void*)dlsym(gl.egl_so, "egl" #f))) GL_FAIL("libEGL lacks egl" #f); } while (0)
#define GLES_LOAD(m, f) do { if (!(gl.m = gl_proc(NULL, "gl" #f))) GL_FAIL("GLES lacks gl" #f); } while (0)

// EGL display, contexts and a first framebuffer; false with the reason in why
static bool gl_init(char* why, size_t whyn) {
  if (!gl.egl_so && !(gl.egl_so = open_lib("QNX_FLUTTER_EGL_LIB", "libEGL.so.1", "libEGL.so", why, whyn))) return false;
  if (!gl.gles_so &&
      !(gl.gles_so = open_lib("QNX_FLUTTER_GLES_LIB", "libGLESv2.so.1", "libGLESv2.so", why, whyn)))
    return false;
  EGL_LOAD(GetProcAddress); EGL_LOAD(GetDisplay); EGL_LOAD(Initialize); EGL_LOAD(Terminate);
  EGL_LOAD(QueryString); EGL_LOAD(BindAPI); EGL_LOAD(ChooseConfig); EGL_LOAD(CreateContext);
  EGL_LOAD(DestroyContext); EGL_LOAD(CreatePbufferSurface); EGL_LOAD(DestroySurface);
  EGL_LOAD(MakeCurrent); EGL_LOAD(GetError);
  gl.ReleaseThread = (PFNEGLRELEASETHREADPROC)dlsym(gl.egl_so, "eglReleaseThread");

  gl.dpy = gl.GetDisplay(EGL_DEFAULT_DISPLAY);
  if (gl.dpy == EGL_NO_DISPLAY) GL_FAIL("no default EGL display");
  EGLint major = 0, minor = 0;
  if (!gl.Initialize(gl.dpy, &major, &minor)) {
    EGLint e = gl.GetError();
    gl.dpy = EGL_NO_DISPLAY;
    GL_FAIL("eglInitialize failed (0x%x)", e);
  }
  const char* exts = gl.QueryString(gl.dpy, EGL_EXTENSIONS);
  bool can_surfaceless = has_ext(exts, "EGL_KHR_surfaceless_context");
  if (!gl.BindAPI(EGL_OPENGL_ES_API)) GL_FAIL("eglBindAPI(OpenGL ES) failed (0x%x)", gl.GetError());

  // a GLES 3 context, else GLES 2; the config also has pbuffers when it can
  for (int es = 3; es >= 2 && gl.ctx == EGL_NO_CONTEXT; es--) {
    for (int pb = 1; pb >= 0 && gl.ctx == EGL_NO_CONTEXT; pb--) {
      if (!pb && !can_surfaceless) break;
      EGLint attrs[] = {EGL_RENDERABLE_TYPE, es == 3 ? EGL_OPENGL_ES3_BIT_KHR : EGL_OPENGL_ES2_BIT,
                        EGL_SURFACE_TYPE, pb ? EGL_PBUFFER_BIT : EGL_DONT_CARE,
                        EGL_RED_SIZE, 8, EGL_GREEN_SIZE, 8, EGL_BLUE_SIZE, 8, EGL_ALPHA_SIZE, 8, EGL_NONE};
      EGLint n = 0;
      if (!gl.ChooseConfig(gl.dpy, attrs, &gl.cfg, 1, &n) || n < 1) continue;
      EGLint cattrs[] = {EGL_CONTEXT_CLIENT_VERSION, es, EGL_NONE};
      gl.ctx = gl.CreateContext(gl.dpy, gl.cfg, EGL_NO_CONTEXT, cattrs);
      if (gl.ctx == EGL_NO_CONTEXT) continue;
      gl.res_ctx = gl.CreateContext(gl.dpy, gl.cfg, gl.ctx, cattrs);
      if (gl.res_ctx == EGL_NO_CONTEXT) fprintf(stderr, "qnx-flutter-wayland: no shared resource context (0x%x): uploads on the raster thread\n", gl.GetError());
      gl.es = es;
    }
  }
  if (gl.ctx == EGL_NO_CONTEXT) GL_FAIL("no OpenGL ES 2 or 3 context (EGL %d.%d, 0x%x)", major, minor, gl.GetError());
  // QNX_FLUTTER_GL_READ: "rgba" = always read RGBA and swap, "sync" = read on
  // the raster thread (both for tests and comparisons; "rgba,sync" = both)
  const char* rf = getenv("QNX_FLUTTER_GL_READ");
  bool want_async = gl.es >= 3 && !(rf && strstr(rf, "sync"));
  // the reader thread's context, in the same share group (renderbuffers and fences)
  if (want_async) {
    EGLint cattrs[] = {EGL_CONTEXT_CLIENT_VERSION, gl.es, EGL_NONE};
    gl.rd_ctx = gl.CreateContext(gl.dpy, gl.cfg, gl.ctx, cattrs);
  }

  gl.surfaceless = can_surfaceless && gl.MakeCurrent(gl.dpy, EGL_NO_SURFACE, EGL_NO_SURFACE, gl.ctx);
  if (!gl.surfaceless) {
    EGLint pattrs[] = {EGL_WIDTH, 1, EGL_HEIGHT, 1, EGL_NONE};
    gl.surf = gl.CreatePbufferSurface(gl.dpy, gl.cfg, pattrs);
    if (gl.res_ctx != EGL_NO_CONTEXT) gl.res_surf = gl.CreatePbufferSurface(gl.dpy, gl.cfg, pattrs);
    if (gl.rd_ctx != EGL_NO_CONTEXT) gl.rd_surf = gl.CreatePbufferSurface(gl.dpy, gl.cfg, pattrs);
    if (gl.surf == EGL_NO_SURFACE) GL_FAIL("no pbuffer surface (0x%x)", gl.GetError());
    if (!gl.MakeCurrent(gl.dpy, gl.surf, gl.surf, gl.ctx)) GL_FAIL("eglMakeCurrent failed (0x%x)", gl.GetError());
  }

  GLES_LOAD(GetString, GetString); GLES_LOAD(glGetError_, GetError); GLES_LOAD(GetIntegerv, GetIntegerv);
  GLES_LOAD(ReadPixels, ReadPixels); GLES_LOAD(PixelStorei, PixelStorei);
  GLES_LOAD(GenFramebuffers, GenFramebuffers); GLES_LOAD(BindFramebuffer, BindFramebuffer);
  GLES_LOAD(FramebufferRenderbuffer, FramebufferRenderbuffer);
  GLES_LOAD(CheckFramebufferStatus, CheckFramebufferStatus); GLES_LOAD(GenRenderbuffers, GenRenderbuffers);
  GLES_LOAD(BindRenderbuffer, BindRenderbuffer); GLES_LOAD(RenderbufferStorage, RenderbufferStorage);
  GLES_LOAD(DeleteFramebuffers, DeleteFramebuffers); GLES_LOAD(DeleteRenderbuffers, DeleteRenderbuffers);
  GLES_LOAD(Flush, Flush);
  const char* version = (const char*)gl.GetString(GL_VERSION);
  const char* renderer = (const char*)gl.GetString(GL_RENDERER);
  const char* glext = (const char*)gl.GetString(GL_EXTENSIONS);
  if (!version || strncmp(version, "OpenGL ES", 9) != 0) GL_FAIL("not an OpenGL ES context (%s)", version ? version : "no GL_VERSION");
  gl.rgba8 = gl.es >= 3 || has_ext(glext, "GL_OES_rgb8_rgba8") || has_ext(glext, "GL_ARM_rgba8");
  gl.packed_ds = gl.es >= 3 || has_ext(glext, "GL_OES_packed_depth_stencil");
  gl.bgra_read = has_ext(glext, "GL_EXT_read_format_bgra");
  if (rf && strstr(rf, "rgba")) gl.bgra_read = false;
  // the asynchronous read-back: GLES 3 fences and the reader's context (else synchronous)
  const char* sync_why = NULL;
  if (gl.es >= 3) {
    gl.BindBuffer = gl_proc(NULL, "glBindBuffer");
    gl.FenceSync = gl_proc(NULL, "glFenceSync");
    gl.ClientWaitSync = gl_proc(NULL, "glClientWaitSync");
    gl.DeleteSync = gl_proc(NULL, "glDeleteSync");
  }
  if (!want_async)
    sync_why = gl.es < 3 ? "GLES 2" : "QNX_FLUTTER_GL_READ=sync";
  else if (!gl.FenceSync || !gl.ClientWaitSync || !gl.DeleteSync)
    sync_why = "no GLES 3 fences";
  else if (gl.rd_ctx == EGL_NO_CONTEXT || (!gl.surfaceless && gl.rd_surf == EGL_NO_SURFACE))
    sync_why = "no context for the reader thread";
  gl.async = sync_why == NULL;
  const char* e = getenv("QNX_FLUTTER_GL_FAULT");  // tests: fbo:<n> | fbo-once:<n>
  if (e && strncmp(e, "fbo:", 4) == 0) gl.fault_fbo = atoi(e + 4);
  if (e && strncmp(e, "fbo-once:", 9) == 0) gl.fault_once = atoi(e + 9);
  gl.frames = 0;
  if (gl_make_fbo(&gl.slot[0], 64, 64)) GL_FAIL("cannot make a framebuffer object");
  char rb[96];
  if (gl.async) snprintf(rb, sizeof rb, "asynchronous: two framebuffers, a reader thread");
  else snprintf(rb, sizeof rb, "synchronous: %s", sync_why);
  snprintf(gl.info, sizeof gl.info, "%s, %s, EGL %d.%d %s%s, read-back %s (%s)", renderer ? renderer : "?", version, major,
           minor, gl.surfaceless ? "surfaceless" : "pbuffer", gl.res_ctx != EGL_NO_CONTEXT ? " + resource context" : "",
           gl.bgra_read ? "BGRA" : "RGBA (swapped on copy)", rb);
  gl.MakeCurrent(gl.dpy, EGL_NO_SURFACE, EGL_NO_SURFACE, EGL_NO_CONTEXT);  // the raster thread takes it
  return true;
}

// QNX's libEGL ends the whole process (exit) when it finds no graphics
// configuration ("libkhronos: Exiting: Failed to open configuration file":
// Screen is not running, no /dev/screen/.config), and a GPU driver may fail
// as hard. So without a Screen the answer is no at once, and otherwise GL is
// first set up in a child process that reports back through a pipe.
static bool gl_probe(char* why, size_t whyn) {
  char root[PATH_MAX] = "";
  size_t rn = confstr(_CS_GRAPHICS, root, sizeof root);
  const char* other_egl = getenv("QNX_FLUTTER_EGL_LIB");  // not the OS's libEGL: no Screen needed
  if (!(other_egl && *other_egl) && (rn <= 1 || !root[0]) && access("/dev/screen/.config", F_OK) != 0) {
    snprintf(why, whyn, "no Screen graphics (no /dev/screen/.config)");
    return false;
  }
  const char* probe = getenv("QNX_FLUTTER_GL_PROBE");  // "0": no child process, set GL up here only
  if (probe && strcmp(probe, "0") == 0) return true;
  int p[2];
  if (pipe(p) != 0) return true;  // cannot probe: try it in this process
  fflush(stdout);
  fflush(stderr);
  pid_t pid = fork();
  if (pid < 0) { close(p[0]); close(p[1]); return true; }
  if (pid == 0) {
    close(p[0]);
    char w[256] = "";
    bool ok = gl_init(w, sizeof w);
    if (!ok) (void)!write(p[1], w, strlen(w));
    _exit(ok ? 0 : 3);
  }
  close(p[1]);
  char msg[256];
  size_t n = 0;
  ssize_t r;
  while (n < sizeof msg - 1 && ((r = read(p[0], msg + n, sizeof msg - 1 - n)) > 0 || (r < 0 && errno == EINTR)))
    if (r > 0) n += (size_t)r;
  msg[n] = 0;
  close(p[0]);
  int st = 0;
  while (waitpid(pid, &st, 0) < 0 && errno == EINTR) {}
  if (WIFEXITED(st) && WEXITSTATUS(st) == 0) return true;
  if (WIFEXITED(st) && WEXITSTATUS(st) == 3) snprintf(why, whyn, "%s", msg);
  else if (WIFSIGNALED(st)) snprintf(why, whyn, "the GL probe process died (signal %d)", WTERMSIG(st));
  else snprintf(why, whyn, "libEGL ended the GL probe process (exit %d)", WIFEXITED(st) ? WEXITSTATUS(st) : -1);
  return false;
}

static bool gl_make_current(void* user_data) {
  (void)user_data;
  return gl.MakeCurrent(gl.dpy, gl.surf, gl.surf, gl.ctx);
}
static bool gl_clear_current(void* user_data) {
  (void)user_data;
  return gl.MakeCurrent(gl.dpy, EGL_NO_SURFACE, EGL_NO_SURFACE, EGL_NO_CONTEXT);
}
static bool gl_make_resource_current(void* user_data) {
  (void)user_data;
  if (gl.res_ctx == EGL_NO_CONTEXT) return false;  // the engine then uploads on the raster thread
  return gl.MakeCurrent(gl.dpy, gl.res_surf, gl.res_surf, gl.res_ctx);
}

// glReadPixels of the bound framebuffer into dst; GL_NO_ERROR or the error.
// A BGRA read refused as a format (GL_INVALID_ENUM or GL_INVALID_OPERATION)
// is tried as RGBA, and if that works RGBA is read from then on; any other
// error (such as GL_INVALID_FRAMEBUFFER_OPERATION: the framebuffer is not
// complete) is not about the format and keeps BGRA.
static GLenum gl_read(int w, int h, void* dst) {
  for (int i = 0; i < 8 && gl.glGetError_() != GL_NO_ERROR; i++) {}
  if (gl.bgra_read) {
    gl.ReadPixels(0, 0, w, h, GL_BGRA_EXT, GL_UNSIGNED_BYTE, dst);
    GLenum e = gl.glGetError_();
    if (e != GL_INVALID_ENUM && e != GL_INVALID_OPERATION) return e;
    gl.ReadPixels(0, 0, w, h, GL_RGBA, GL_UNSIGNED_BYTE, dst);
    GLenum e2 = gl.glGetError_();
    if (e2 != GL_NO_ERROR) return e;  // RGBA fails too: not the format
    fprintf(stderr, "qnx-flutter-wayland: glReadPixels BGRA refused (0x%x): reading RGBA\n", e);
    gl.bgra_read = false;
    return GL_NO_ERROR;
  }
  gl.ReadPixels(0, 0, w, h, GL_RGBA, GL_UNSIGNED_BYTE, dst);
  return gl.glGetError_();
}

// a read-back that failed: that frame is not shown; an incomplete
// framebuffer is made again for its next frame
static void gl_read_failed(struct gl_slot* s, int w, int h, GLenum err) {
  if (err == GL_INVALID_FRAMEBUFFER_OPERATION) s->w = s->h = 0;
  if (++gl.read_errors <= 5)
    fprintf(stderr, "qnx-flutter-wayland: GL read-back of a %dx%d frame failed (0x%x): frame skipped\n", w, h, err);
}

static bool gl_pixels_for(size_t need) {
  if (need <= gl.pixels_size) return true;
  uint8_t* p = realloc(gl.pixels, need);
  if (!p) return false;
  gl.pixels = p;
  gl.pixels_size = need;
  return true;
}

// frame statistics (the fps line)
static void gl_stat(uint64_t* ns, int* n, uint64_t d) {
  pthread_mutex_lock(&g.buf_mu);
  *ns += d;
  (*n)++;
  pthread_mutex_unlock(&g.buf_mu);
}

static void gl_async_off(const char* why) {
  pthread_mutex_lock(&gl.rd_mu);
  bool was = gl.async_off;
  gl.async_off = true;
  pthread_cond_broadcast(&gl.rd_cv);
  pthread_mutex_unlock(&gl.rd_mu);
  if (!was) fprintf(stderr, "qnx-flutter-wayland: asynchronous GL read-back off (%s): reading on the raster thread\n", why);
}

static struct timespec deadline_ms(int ms) {
  struct timespec ts;
  clock_gettime(CLOCK_MONOTONIC, &ts);
  ts.tv_sec += ms / 1000;
  ts.tv_nsec += (long)(ms % 1000) * 1000000L;
  if (ts.tv_nsec >= 1000000000L) { ts.tv_sec++; ts.tv_nsec -= 1000000000L; }
  return ts;
}

// The reader thread: takes the queued frames in order, waits for each
// frame's fence, reads its colour renderbuffer and copies it into a wl_shm
// buffer. It ends when told to and nothing is queued (the last frames are
// still shown).
static void* gl_reader(void* arg) {
  (void)arg;
  bool ok = gl.MakeCurrent(gl.dpy, gl.rd_surf, gl.rd_surf, gl.rd_ctx);
  if (ok) gl.PixelStorei(GL_PACK_ALIGNMENT, 4);
  pthread_mutex_lock(&gl.rd_mu);
  gl.rd_ready = ok ? 1 : -1;
  pthread_cond_broadcast(&gl.rd_cv);
  while (ok) {
    struct gl_slot* s = NULL;
    for (int i = 0; i < 2; i++)
      if (gl.slot[i].state == SLOT_QUEUED && (!s || gl.slot[i].seq < s->seq)) s = &gl.slot[i];
    if (!s) {
      if (gl.rd_quit) break;
      pthread_cond_wait(&gl.rd_cv, &gl.rd_mu);
      continue;
    }
    s->state = SLOT_READING;
    pthread_mutex_unlock(&gl.rd_mu);
    int w = s->w, h = s->h;
    uint64_t tw = now_ns();
    GLenum wr = gl.ClientWaitSync(s->fence, GL_SYNC_FLUSH_COMMANDS_BIT, 2000000000ULL);
    gl_stat(&gl.wait_ns, &gl.nwait, now_ns() - tw);
    gl.DeleteSync(s->fence);
    s->fence = NULL;
    if (wr == GL_ALREADY_SIGNALED || wr == GL_CONDITION_SATISFIED) {
      if (!s->rd_fbo) gl.GenFramebuffers(1, &s->rd_fbo);
      gl.BindFramebuffer(GL_FRAMEBUFFER, s->rd_fbo);
      // attached again each time: the render context may have given the slot new renderbuffers
      gl.FramebufferRenderbuffer(GL_FRAMEBUFFER, GL_COLOR_ATTACHMENT0, GL_RENDERBUFFER, s->color_rb);
      uint64_t t0 = now_ns();
      GLenum err = gl_pixels_for((size_t)w * h * 4) ? gl_read(w, h, gl.pixels) : GL_OUT_OF_MEMORY;
      gl_stat(&gl.read_ns, &gl.nread, now_ns() - t0);
      if (err == GL_NO_ERROR) present_rows(gl.pixels, (size_t)w * 4, (size_t)h, true, !gl.bgra_read);
      else gl_read_failed(s, w, h, err);
    } else {  // this frame is lost; the next ones are read on the raster thread
      gl_async_off(wr == GL_TIMEOUT_EXPIRED ? "a frame was not done in 2 s" : "glClientWaitSync failed");
    }
    pthread_mutex_lock(&gl.rd_mu);
    s->state = SLOT_FREE;
    pthread_cond_broadcast(&gl.rd_cv);
  }
  pthread_mutex_unlock(&gl.rd_mu);
  gl.MakeCurrent(gl.dpy, EGL_NO_SURFACE, EGL_NO_SURFACE, EGL_NO_CONTEXT);
  if (gl.ReleaseThread) gl.ReleaseThread();
  return NULL;
}

// the asynchronous read-back can be used (starts the reader thread the first time)
static bool gl_async_ready(void) {
  if (!gl.async || gl.async_off) return false;
  if (gl.rd_started) return true;
  pthread_condattr_t ca;
  pthread_condattr_init(&ca);
  pthread_condattr_setclock(&ca, CLOCK_MONOTONIC);
  pthread_cond_init(&gl.rd_cv, &ca);
  pthread_condattr_destroy(&ca);
  gl.rd_ready = 0;
  gl.rd_quit = false;
  if (pthread_create(&gl.rd_thread, NULL, gl_reader, NULL) != 0) {
    pthread_cond_destroy(&gl.rd_cv);
    gl_async_off("no reader thread");
    return false;
  }
  gl.rd_started = true;
  pthread_mutex_lock(&gl.rd_mu);
  while (gl.rd_ready == 0) pthread_cond_wait(&gl.rd_cv, &gl.rd_mu);
  int ready = gl.rd_ready;
  pthread_mutex_unlock(&gl.rd_mu);
  if (ready < 0) {
    gl_async_off("eglMakeCurrent failed in the reader thread");
    return false;
  }
  return true;
}

// wait until the reader thread has shown every queued frame (up to ms); true when it has
static bool gl_drain(int ms) {
  if (!gl.rd_started) return true;
  struct timespec until = deadline_ms(ms);
  pthread_mutex_lock(&gl.rd_mu);
  for (;;) {
    bool busy = false;
    for (int i = 0; i < 2; i++) busy |= gl.slot[i].state == SLOT_QUEUED || gl.slot[i].state == SLOT_READING;
    if (!busy) { pthread_mutex_unlock(&gl.rd_mu); return true; }
    if (pthread_cond_timedwait(&gl.rd_cv, &gl.rd_mu, &until) == ETIMEDOUT) break;
  }
  pthread_mutex_unlock(&gl.rd_mu);
  return false;
}

// a free framebuffer for the engine (waits up to 2 s while the reader has
// both): its index, marked as drawn into; -1 = none (asynchronous off)
static int gl_take_slot(void) {
  struct timespec until = deadline_ms(2000);
  int i = -1;
  pthread_mutex_lock(&gl.rd_mu);
  while (!gl.async_off) {
    for (int k = 0; k < 2 && i < 0; k++)
      if (gl.slot[k].state == SLOT_FREE) i = k;
    if (i >= 0) { gl.slot[i].state = SLOT_RENDERING; break; }
    if (pthread_cond_timedwait(&gl.rd_cv, &gl.rd_mu, &until) == ETIMEDOUT) break;
  }
  pthread_mutex_unlock(&gl.rd_mu);
  if (i < 0 && !gl.async_off) gl_async_off("no framebuffer free for 2 s");
  return i;
}

// the framebuffer for a frame of the given size (raster thread, render context current)
static uint32_t gl_fbo(void* user_data, const FlutterFrameInfo* info) {
  (void)user_data;
  int w = (int)info->size.width, h = (int)info->size.height;
  if (w < 1) w = 1;
  if (h < 1) h = 1;
  gl.frames++;
  if (gl.lost) return gl.slot[gl.cur].fbo;
  uint64_t t0 = now_ns();
  struct gl_slot* s = &gl.slot[gl.cur];
  bool async = gl_async_ready();
  // asynchronous: the next free framebuffer (the one drawn into stays when
  // the engine asks again before presenting it, e.g. a frame given up on resize)
  if (async && s->state != SLOT_RENDERING) {
    int i = gl_take_slot();
    if (i >= 0) { gl.cur = i; s = &gl.slot[i]; }
    else async = false;
  }
  if (!async) {  // synchronous: framebuffer 0, once the reader has shown what it had
    if (gl.rd_started) gl_drain(2000);
    gl.cur = 0;
    s = &gl.slot[0];
    s->state = SLOT_RENDERING;
  }
  // a new size, or the framebuffer is no longer complete (a failed read-back
  // set its size to 0, or the driver lost it): make it again; if that fails,
  // once more with new renderbuffers; then give up on GL
  if (w != s->w || h != s->h || gl_fb_status(s->fbo) != GL_FRAMEBUFFER_COMPLETE) {
    GLenum st = gl_make_fbo(s, w, h);
    if (st) {
      gl_drop_fbo(s);
      st = gl_make_fbo(s, w, h);
    }
    if (st) {
      char why[96];
      snprintf(why, sizeof why, "GL framebuffer %dx%d incomplete (0x%x) after a retry", w, h, st);
      gl_set_lost(why);
    }
  }
  if (gl.fault_once && gl.frames == gl.fault_once && !gl.lost) {
    // QNX_FLUTTER_GL_FAULT=fbo-once:<n> (tests): this frame's colour buffer
    // loses its storage after the check, as if the driver dropped it
    GLint old_rb = 0;
    gl.GetIntegerv(GL_RENDERBUFFER_BINDING, &old_rb);
    gl.BindRenderbuffer(GL_RENDERBUFFER, s->color_rb);
    gl.RenderbufferStorage(GL_RENDERBUFFER, gl.rgba8 ? GL_RGBA8 : GL_RGBA4, 0, 0);
    gl.BindRenderbuffer(GL_RENDERBUFFER, (GLuint)old_rb);
  }
  gl.fbo_w = s->w;
  gl.fbo_h = s->h;
  if (async) gl_stat(&gl.raster_ns, &gl.nraster, now_ns() - t0);
  return s->fbo;
}

// the frame is done (raster thread): a fence for the reader thread, or read
// it back here into a wl_shm buffer
static bool gl_present(void* user_data, const FlutterPresentInfo* info) {
  (void)user_data;
  if (gl.lost) return false;
  struct gl_slot* s = &gl.slot[gl.cur];
  int w = s->w, h = s->h;
  if (gl.async && !gl.async_off && s->state != SLOT_RENDERING) {
    // presented again without asking for a framebuffer: the reader may be on it
    gl_async_off("the engine drew two frames into one framebuffer");
    gl_drain(2000);
  }
  if (w < 1 || h < 1) {  // no complete framebuffer for this frame
    s->state = SLOT_FREE;
    return false;
  }
  uint64_t t0 = now_ns();
  if (gl.async && !gl.async_off && gl.rd_started) {
    GLsync f = gl.FenceSync(GL_SYNC_GPU_COMMANDS_COMPLETE, 0);
    if (f) {
      gl.Flush();
      pthread_mutex_lock(&gl.rd_mu);
      s->fence = f;
      s->seq = ++gl.seq;
      s->state = SLOT_QUEUED;
      pthread_cond_broadcast(&gl.rd_cv);
      pthread_mutex_unlock(&gl.rd_mu);
      gl_stat(&gl.raster_ns, &gl.nraster, now_ns() - t0);
      return true;
    }
    gl_async_off("glFenceSync failed");
  }
  // synchronous: frames still queued go first (in order); then into memory here
  if (gl.rd_started) gl_drain(2000);
  GLint old_fb = 0, old_align = 4, old_row = 0, old_pbo = 0;
  gl.GetIntegerv(GL_FRAMEBUFFER_BINDING, &old_fb);
  gl.GetIntegerv(GL_PACK_ALIGNMENT, &old_align);
  if (gl.es >= 3) gl.GetIntegerv(GL_PACK_ROW_LENGTH, &old_row);
  if (gl.BindBuffer) {  // a pixel pack buffer bound by the engine would take the rows
    gl.GetIntegerv(GL_PIXEL_PACK_BUFFER_BINDING, &old_pbo);
    if (old_pbo) gl.BindBuffer(GL_PIXEL_PACK_BUFFER, 0);
  }
  gl.BindFramebuffer(GL_FRAMEBUFFER, info && info->fbo_id ? info->fbo_id : s->fbo);
  gl.PixelStorei(GL_PACK_ALIGNMENT, 4);
  if (gl.es >= 3) gl.PixelStorei(GL_PACK_ROW_LENGTH, 0);
  uint64_t t1 = now_ns();
  GLenum err = gl_pixels_for((size_t)w * h * 4) ? gl_read(w, h, gl.pixels) : GL_OUT_OF_MEMORY;
  gl_stat(&gl.read_ns, &gl.nread, now_ns() - t1);
  gl.PixelStorei(GL_PACK_ALIGNMENT, old_align);
  if (gl.es >= 3) gl.PixelStorei(GL_PACK_ROW_LENGTH, old_row);
  if (old_pbo) gl.BindBuffer(GL_PIXEL_PACK_BUFFER, (GLuint)old_pbo);
  gl.BindFramebuffer(GL_FRAMEBUFFER, (GLuint)old_fb);
  s->state = SLOT_FREE;
  if (err != GL_NO_ERROR) {  // this frame only: not shown
    gl_read_failed(s, w, h, err);
    return false;
  }
  return present_rows(gl.pixels, (size_t)w * 4, (size_t)h, true, !gl.bgra_read);
}

// Wayland events for up to ms milliseconds (the self-test's display time)
static int wl_wait(int ms) {
  while (wl_display_prepare_read(g.display) != 0) wl_display_dispatch_pending(g.display);
  wl_display_flush(g.display);
  struct pollfd f = {wl_display_get_fd(g.display), POLLIN, 0};
  if (poll(&f, 1, ms) > 0) {
    if (wl_display_read_events(g.display) < 0) return -1;
  } else {
    wl_display_cancel_read(g.display);
  }
  return wl_display_dispatch_pending(g.display);
}

// QNX_FLUTTER_GL_SELFTEST=<s>: without the engine, draw a known frame with
// GL into the same framebuffer (top half red, bottom half blue, an 8x8 green
// square at the top left), present it through the same read-back and copy,
// check those pixels in the wl_shm buffer (row order and byte order), time
// glReadPixels (and, asynchronous, 10 frames through the reader thread), show
// the frame for <s> seconds and exit (0 = right).
static PFNGLCLEARCOLORPROC st_ClearColor;
static PFNGLCLEARPROC st_Clear;
static PFNGLSCISSORPROC st_Scissor;
static PFNGLENABLEPROC st_Enable;
static PFNGLDISABLEPROC st_Disable;

// one self-test frame through gl_fbo / gl_present
static void st_frame(int w, int h) {
  FlutterFrameInfo fi = {sizeof fi, {(uint32_t)w, (uint32_t)h}};
  GLuint fbo = gl_fbo(NULL, &fi);
  gl.BindFramebuffer(GL_FRAMEBUFFER, fbo);
  st_Enable(GL_SCISSOR_TEST);
  struct { int x, y, w, h; float r, g, b; } parts[] = {  // GL rows count from the bottom
      {0, h / 2, w, h - h / 2, 1, 0, 0}, {0, 0, w, h / 2, 0, 0, 1}, {0, h - 8, 8, 8, 0, 1, 0}};
  for (int i = 0; i < 3; i++) {
    st_Scissor(parts[i].x, parts[i].y, parts[i].w, parts[i].h);
    st_ClearColor(parts[i].r, parts[i].g, parts[i].b, 1);
    st_Clear(GL_COLOR_BUFFER_BIT);
  }
  st_Disable(GL_SCISSOR_TEST);
  gl.BindFramebuffer(GL_FRAMEBUFFER, 0);
  FlutterPresentInfo pi = {0};
  pi.struct_size = sizeof pi;
  pi.fbo_id = fbo;
  gl_present(NULL, &pi);
}

static int gl_selftest(int hold) {
  st_ClearColor = gl_proc(NULL, "glClearColor");
  st_Clear = gl_proc(NULL, "glClear");
  st_Scissor = gl_proc(NULL, "glScissor");
  st_Enable = gl_proc(NULL, "glEnable");
  st_Disable = gl_proc(NULL, "glDisable");
  if (!st_ClearColor || !st_Clear || !st_Scissor || !st_Enable || !st_Disable || !gl_make_current(NULL)) {
    fprintf(stderr, "qnx-flutter-wayland: GL self-test: no GL context\n");
    return 1;
  }
  int w = g.width * g.scale, h = g.height * g.scale;
  g.last_presented = NULL;
  uint64_t t0 = now_ns();
  st_frame(w, h);
  bool drained = gl_drain(3000);  // asynchronous: until the reader thread has shown it
  uint64_t t1 = now_ns();
  int fails = !drained || gl.lost;
  if (fails) fprintf(stderr, "qnx-flutter-wayland: GL self-test: %s\n", gl.lost ? "GL lost" : "frame not shown in 3 s");
  pthread_mutex_lock(&g.buf_mu);
  struct buf* b = g.last_presented;
  struct { const char* what; int x, y; uint32_t want; } at[] = {
      {"top left (green)", 2, 2, 0xff00ff00u}, {"top (red)", w / 2, h / 4, 0xffff0000u},
      {"bottom (blue)", w / 2, (3 * h) / 4, 0xff0000ffu}, {"bottom right (blue)", w - 2, h - 2, 0xff0000ffu}};
  for (int i = 0; i < 4; i++) {
    uint32_t px = b && at[i].x < b->w && at[i].y < b->h ? ((uint32_t*)((char*)b->data + at[i].y * b->stride))[at[i].x] : 0;
    bool ok = px == at[i].want;
    fails += !ok;
    fprintf(stderr, "qnx-flutter-wayland: GL self-test: %s at %d,%d = 0x%08x (want 0x%08x) %s\n", at[i].what, at[i].x, at[i].y,
            px, at[i].want, ok ? "ok" : "WRONG");
  }
  pthread_mutex_unlock(&g.buf_mu);
  // glReadPixels alone into memory, 10 times, on this thread (the frame
  // present above: draw + read-back + copy + commit)
  uint64_t t2 = now_ns(), t3 = t2;
  if (gl_pixels_for((size_t)w * h * 4)) {
    GLint old_fb = 0;
    gl.GetIntegerv(GL_FRAMEBUFFER_BINDING, &old_fb);
    gl.BindFramebuffer(GL_FRAMEBUFFER, gl.slot[gl.cur].fbo);
    for (int i = 0; i < 10; i++) gl.ReadPixels(0, 0, w, h, gl.bgra_read ? GL_BGRA_EXT : GL_RGBA, GL_UNSIGNED_BYTE, gl.pixels);
    t3 = now_ns();
    gl.BindFramebuffer(GL_FRAMEBUFFER, (GLuint)old_fb);
  }
  // asynchronous: 10 frames of the same picture through the reader thread
  if (gl.rd_started && !gl.async_off && !fails) {
    pthread_mutex_lock(&g.buf_mu);
    gl.read_ns = gl.raster_ns = 0;
    gl.nread = gl.nraster = 0;
    pthread_mutex_unlock(&g.buf_mu);
    uint64_t a = now_ns();
    for (int i = 0; i < 10; i++) st_frame(w, h);
    uint64_t r = now_ns();
    bool ok = gl_drain(3000);
    uint64_t e = now_ns();
    pthread_mutex_lock(&g.buf_mu);
    double rd = gl.nread ? gl.read_ns / 1e6 / gl.nread : 0;
    int n = gl.nread;
    pthread_mutex_unlock(&g.buf_mu);
    fprintf(stderr, "qnx-flutter-wayland: GL self-test: asynchronous, 10 frames: raster thread %.2f ms/frame, reader "
            "glReadPixels %.2f ms/frame (%d read), %.2f ms/frame in all%s\n", (r - a) / 1e7, rd, n, (e - a) / 1e7,
            ok && n == 10 ? "" : " (NOT ALL READ)");
    if (!ok || n != 10) fails++;
  }
  fprintf(stderr, "qnx-flutter-wayland: GL self-test: %dx%d, present %.2f ms, glReadPixels %.2f ms (mean of 10): %s\n", w, h,
          (t1 - t0) / 1e6, (t3 - t2) / 1e7, fails ? "FAIL" : "PASS");
  gl_clear_current(NULL);
  for (uint64_t end = now_ns() + (uint64_t)hold * 1000000000ULL; now_ns() < end;)
    if (wl_wait(100) < 0) break;
  return fails ? 1 : 0;
}

static void gl_renderer_config(FlutterRendererConfig* rc) {
  memset(rc, 0, sizeof *rc);
  rc->type = kOpenGL;
  rc->open_gl.struct_size = sizeof(FlutterOpenGLRendererConfig);
  rc->open_gl.make_current = gl_make_current;
  rc->open_gl.clear_current = gl_clear_current;
  rc->open_gl.present_with_info = gl_present;
  rc->open_gl.fbo_with_frame_info_callback = gl_fbo;
  rc->open_gl.make_resource_current = gl_make_resource_current;
  rc->open_gl.fbo_reset_after_present = gl.async;  // asynchronous: a framebuffer asked for every frame
  rc->open_gl.gl_proc_resolver = gl_proc;
}

// ---- engine events ----

static void send_metrics(void) {
  FlutterWindowMetricsEvent ev = {0};
  ev.struct_size = sizeof ev;
  ev.width = (size_t)(g.width * g.scale);
  ev.height = (size_t)(g.height * g.scale);
  ev.pixel_ratio = (double)g.scale;
  FlutterEngineSendWindowMetricsEvent(g.engine, &ev);
  if (g.debug_input)
    fprintf(stderr, "qnx-flutter-wayland: metrics %dx%d scale %d (%zux%zu device pixels)\n", g.width, g.height, g.scale,
            ev.width, ev.height);
}

static void send_pointer(FlutterPointerPhase phase) {
  FlutterPointerEvent ev = {0};
  ev.struct_size = sizeof ev;
  ev.phase = phase;
  ev.timestamp = (size_t)(now_ns() / 1000);
  ev.x = g.px * g.scale;
  ev.y = g.py * g.scale;
  ev.device = 0;
  ev.signal_kind = kFlutterPointerSignalKindNone;
  ev.device_kind = kFlutterPointerDeviceKindMouse;
  ev.buttons = g.buttons;
  FlutterEngineSendPointerEvent(g.engine, &ev, 1);
}

// ---- scale ----

static void update_scale(void) {
  int s = g.forced_scale;
  if (s == 0) s = g.pref_scale;
  if (s == 0) {
    for (int i = 0; i < MAX_OUTPUTS; i++)
      if (g.outputs[i].wl && g.outputs[i].entered && g.outputs[i].scale > s) s = g.outputs[i].scale;
  }
  if (s < 1) s = 1;
  if (s > 8) s = 8;
  if (s == g.scale) return;
  g.scale = s;
  if (g.configured) {
    resize_bufs();
    if (g.engine) send_metrics();
  }
}

static struct output* find_output(struct wl_output* o) {
  for (int i = 0; i < MAX_OUTPUTS; i++)
    if (g.outputs[i].wl == o) return &g.outputs[i];
  return NULL;
}

static void out_geometry(void* data, struct wl_output* o, int32_t x, int32_t y, int32_t pw, int32_t ph, int32_t sub,
                         const char* make, const char* model, int32_t transform) {
  (void)data; (void)o; (void)x; (void)y; (void)pw; (void)ph; (void)sub; (void)make; (void)model; (void)transform;
}
static void out_mode(void* data, struct wl_output* o, uint32_t flags, int32_t w, int32_t h, int32_t refresh) {
  (void)data; (void)o; (void)flags; (void)w; (void)h; (void)refresh;
}
static void out_done(void* data, struct wl_output* o) { (void)data; (void)o; update_scale(); }
static void out_scale(void* data, struct wl_output* o, int32_t factor) {
  (void)data;
  struct output* out = find_output(o);
  if (out) out->scale = factor;
}
static void out_name(void* data, struct wl_output* o, const char* name) { (void)data; (void)o; (void)name; }
static void out_description(void* data, struct wl_output* o, const char* d) { (void)data; (void)o; (void)d; }
static const struct wl_output_listener output_listener = {out_geometry, out_mode, out_done, out_scale, out_name,
                                                          out_description};

static void surf_enter(void* data, struct wl_surface* s, struct wl_output* o) {
  (void)data; (void)s;
  struct output* out = find_output(o);
  if (out) { out->entered = true; update_scale(); }
}
static void surf_leave(void* data, struct wl_surface* s, struct wl_output* o) {
  (void)data; (void)s;
  struct output* out = find_output(o);
  if (out) { out->entered = false; update_scale(); }
}
static void surf_preferred_scale(void* data, struct wl_surface* s, int32_t factor) {
  (void)data; (void)s;
  g.pref_scale = factor;
  update_scale();
}
static void surf_preferred_transform(void* data, struct wl_surface* s, uint32_t t) { (void)data; (void)s; (void)t; }
static const struct wl_surface_listener surface_listener = {surf_enter, surf_leave, surf_preferred_scale,
                                                            surf_preferred_transform};

// ---- xdg-shell ----

static void wm_base_ping(void* data, struct xdg_wm_base* wm, uint32_t serial) {
  (void)data;
  xdg_wm_base_pong(wm, serial);
}
static const struct xdg_wm_base_listener wm_base_listener = {wm_base_ping};

// A configure ends with this: the toplevel's new size (if any) is in
// g.width/height; new buffers and window metrics when the size changed.
static void xdg_surface_configure(void* data, struct xdg_surface* s, uint32_t serial) {
  (void)data;
  xdg_surface_ack_configure(s, serial);
  if (!g.configured || g.bufs[0].w != g.width * g.scale || g.bufs[0].h != g.height * g.scale) {
    resize_bufs();
    if (g.engine) send_metrics();
  }
  g.configured = true;
}
static const struct xdg_surface_listener xdg_surface_listener = {xdg_surface_configure};

static void toplevel_configure(void* data, struct xdg_toplevel* t, int32_t w, int32_t h,
                               struct wl_array* states) {
  (void)data; (void)t; (void)states;
  if (w > 0 && h > 0) { g.width = w; g.height = h; }
}
static void toplevel_close(void* data, struct xdg_toplevel* t) {
  (void)data; (void)t;
  g.closed = true;
}
static void toplevel_configure_bounds(void* data, struct xdg_toplevel* t, int32_t w, int32_t h) {
  (void)data; (void)t; (void)w; (void)h;
}
static void toplevel_wm_capabilities(void* data, struct xdg_toplevel* t, struct wl_array* c) {
  (void)data; (void)t; (void)c;
}
static const struct xdg_toplevel_listener toplevel_listener = {
    toplevel_configure, toplevel_close, toplevel_configure_bounds, toplevel_wm_capabilities};

// ---- pointer ----

static void ptr_enter(void* data, struct wl_pointer* p, uint32_t serial, struct wl_surface* s,
                      wl_fixed_t x, wl_fixed_t y) {
  (void)data; (void)p; (void)serial; (void)s;
  g.px = wl_fixed_to_double(x);
  g.py = wl_fixed_to_double(y);
  if (!g.pointer_added) { send_pointer(kAdd); g.pointer_added = true; }
  send_pointer(kHover);
}
static void ptr_leave(void* data, struct wl_pointer* p, uint32_t serial, struct wl_surface* s) {
  (void)data; (void)p; (void)serial; (void)s;
  if (g.pointer_added && g.buttons == 0) { send_pointer(kRemove); g.pointer_added = false; }
}
static void ptr_motion(void* data, struct wl_pointer* p, uint32_t time, wl_fixed_t x, wl_fixed_t y) {
  (void)data; (void)p; (void)time;
  g.px = wl_fixed_to_double(x);
  g.py = wl_fixed_to_double(y);
  if (!g.pointer_added) { send_pointer(kAdd); g.pointer_added = true; }
  send_pointer(g.buttons ? kMove : kHover);
}
static void ptr_button(void* data, struct wl_pointer* p, uint32_t serial, uint32_t time,
                       uint32_t button, uint32_t state) {
  (void)data; (void)p; (void)serial; (void)time;
  int64_t bit = button == 0x110 /* BTN_LEFT */ ? kFlutterPointerButtonMousePrimary
              : button == 0x111 /* BTN_RIGHT */ ? kFlutterPointerButtonMouseSecondary
              : button == 0x112 /* BTN_MIDDLE */ ? kFlutterPointerButtonMouseMiddle : 0;
  if (bit == 0) return;
  if (!g.pointer_added) { send_pointer(kAdd); g.pointer_added = true; }
  if (state == WL_POINTER_BUTTON_STATE_PRESSED) {
    bool first = g.buttons == 0;
    g.buttons |= bit;
    send_pointer(first ? kDown : kMove);
  } else {
    g.buttons &= ~bit;
    send_pointer(g.buttons == 0 ? kUp : kMove);
  }
}
// Wheel and touchpad scrolling: a Flutter pointer signal (scroll) at the
// pointer position. Wayland gives the distance in surface pixels per event
// (about 10-15 for one wheel notch); Flutter scrolls by the logical pixels it
// is given, so a notch is made about three lines of a list.
static void ptr_axis(void* data, struct wl_pointer* p, uint32_t time, uint32_t axis, wl_fixed_t v) {
  (void)data; (void)p; (void)time;
  double d = wl_fixed_to_double(v) * 4.0 * g.scale;
  if (g.debug_input) fprintf(stderr, "qnx-flutter-wayland: axis %u value %.3f -> scroll %.1f at %.0f,%.0f\n", axis, wl_fixed_to_double(v), d, g.px, g.py);
  if (!g.pointer_added) { send_pointer(kAdd); g.pointer_added = true; }
  FlutterPointerEvent ev = {0};
  ev.struct_size = sizeof ev;
  ev.phase = g.buttons ? kMove : kHover;
  ev.timestamp = (size_t)(now_ns() / 1000);
  ev.x = g.px * g.scale;
  ev.y = g.py * g.scale;
  ev.device = 0;
  ev.signal_kind = kFlutterPointerSignalKindScroll;
  ev.device_kind = kFlutterPointerDeviceKindMouse;
  ev.buttons = g.buttons;
  if (axis == WL_POINTER_AXIS_VERTICAL_SCROLL) ev.scroll_delta_y = d;
  else ev.scroll_delta_x = d;
  FlutterEngineSendPointerEvent(g.engine, &ev, 1);
}
static void ptr_frame(void* data, struct wl_pointer* p) { (void)data; (void)p; }
static void ptr_axis_source(void* data, struct wl_pointer* p, uint32_t s) { (void)data; (void)p; (void)s; }
static void ptr_axis_stop(void* data, struct wl_pointer* p, uint32_t t, uint32_t a) {
  (void)data; (void)p; (void)t; (void)a;
}
static void ptr_axis_discrete(void* data, struct wl_pointer* p, uint32_t a, int32_t d) {
  (void)data; (void)p; (void)a; (void)d;
}
static const struct wl_pointer_listener pointer_listener = {
    ptr_enter, ptr_leave, ptr_motion, ptr_button, ptr_axis,
    ptr_frame, ptr_axis_source, ptr_axis_stop, ptr_axis_discrete};

// ---- text input ("flutter/textinput", JSON method codec) ----

static void send_platform_message(const char* channel, const char* json) {
  FlutterPlatformMessage m = {0};
  m.struct_size = sizeof m;
  m.channel = channel;
  m.message = (const uint8_t*)json;
  m.message_size = strlen(json);
  FlutterEngineSendPlatformMessage(g.engine, &m);
}

static void text_reserve(size_t n) {
  if (n <= g.text_cap) return;
  size_t c = g.text_cap ? g.text_cap : 64;
  while (c < n) c *= 2;
  uint16_t* t = realloc(g.text, c * sizeof *t);
  if (!t) return;
  g.text = t;
  g.text_cap = c;
}

static void clamp_selection(void) {
  long n = (long)g.text_len;
  if (g.sel_base < 0) g.sel_base = 0;
  if (g.sel_extent < 0) g.sel_extent = 0;
  if (g.sel_base > n) g.sel_base = n;
  if (g.sel_extent > n) g.sel_extent = n;
}

static void log_text(const char* what) {
  if (!g.debug_input) return;
  struct sbuf b = {0};
  u16_to_utf8(&b, g.text, g.text_len);
  fprintf(stderr, "qnx-flutter-wayland: text %s \"%s\" selection %ld..%ld\n", what, b.p ? b.p : "", g.sel_base, g.sel_extent);
  free(b.p);
}

static void add_editing_value(struct sbuf* b) {
  sb_str(b, "\"selectionBase\":");
  sb_fmt(b, "%ld,\"selectionExtent\":%ld,", g.sel_base, g.sel_extent);
  sb_str(b, "\"selectionAffinity\":\"TextAffinity.downstream\",\"selectionIsDirectional\":false,");
  sb_fmt(b, "\"composingBase\":%ld,\"composingExtent\":%ld", g.comp_base, g.comp_extent);
}

// tell the framework the new editing state (as a delta when it asked for those)
static void update_editing_state(const uint16_t* old, size_t old_len, const uint16_t* delta, size_t delta_len,
                                 long dstart, long dend) {
  struct sbuf b = {0};
  if (g.delta_model) {
    sb_fmt(&b, "{\"method\":\"TextInputClient.updateEditingStateWithDeltas\",\"args\":[%ld,{\"deltas\":[{\"oldText\":",
           (long)g.client);
    sb_json_u16(&b, old, old_len);
    sb_str(&b, ",\"deltaText\":");
    sb_json_u16(&b, delta, delta_len);
    sb_fmt(&b, ",\"deltaStart\":%ld,\"deltaEnd\":%ld,", dstart, dend);
    add_editing_value(&b);
    sb_str(&b, "}]}]}");
  } else {
    sb_fmt(&b, "{\"method\":\"TextInputClient.updateEditingState\",\"args\":[%ld,{\"text\":", (long)g.client);
    sb_json_u16(&b, g.text, g.text_len);
    sb_str(&b, ",");
    add_editing_value(&b);
    sb_str(&b, "}]}");
  }
  if (b.p) send_platform_message("flutter/textinput", b.p);
  free(b.p);
  log_text("sent");
}

// replace the selection with UTF-8 text (a typed character or a newline)
static void text_insert(const char* utf8) {
  uint16_t ins[16];
  size_t n = utf8_to_u16(utf8, ins, 16);
  if (n == 0) return;
  clamp_selection();
  long start = g.sel_base < g.sel_extent ? g.sel_base : g.sel_extent;
  long end = g.sel_base < g.sel_extent ? g.sel_extent : g.sel_base;
  if (g.comp_base >= 0 && g.comp_extent >= 0) {  // replace a composing range (set by the framework)
    start = g.comp_base < g.comp_extent ? g.comp_base : g.comp_extent;
    end = g.comp_base < g.comp_extent ? g.comp_extent : g.comp_base;
    if (end > (long)g.text_len) end = (long)g.text_len;
  }
  uint16_t* old = malloc((g.text_len + 1) * sizeof *old);
  size_t old_len = g.text_len;
  if (old) memcpy(old, g.text, g.text_len * sizeof *old);
  text_reserve(g.text_len - (size_t)(end - start) + n + 1);
  memmove(g.text + start + n, g.text + end, (g.text_len - (size_t)end) * sizeof *g.text);
  memcpy(g.text + start, ins, n * sizeof *ins);
  g.text_len = g.text_len - (size_t)(end - start) + n;
  g.sel_base = g.sel_extent = start + (long)n;
  g.comp_base = g.comp_extent = -1;
  update_editing_state(old ? old : ins, old ? old_len : 0, ins, n, start, end);
  free(old);
}

static void text_move(long pos, bool extend) {
  clamp_selection();
  if (extend) g.sel_extent = pos;
  else g.sel_base = g.sel_extent = pos;
  update_editing_state(g.text, g.text_len, NULL, 0, -1, -1);
}

static void perform_action(void) {
  struct sbuf b = {0};
  sb_fmt(&b, "{\"method\":\"TextInputClient.performAction\",\"args\":[%ld,\"%s\"]}", (long)g.client, g.input_action);
  if (b.p) send_platform_message("flutter/textinput", b.p);
  free(b.p);
}

static void text_config(const struct jv* cfg) {
  const struct jv* a = jv_get(cfg, "inputAction");
  snprintf(g.input_action, sizeof g.input_action, "%s", a && a->t == 's' ? a->s : "TextInputAction.done");
  const struct jv* d = jv_get(cfg, "enableDeltaModel");
  g.delta_model = d && d->t == 'b' && d->num != 0;
  const struct jv* t = jv_get(jv_get(cfg, "inputType"), "name");
  g.multiline = t && t->t == 's' && strcmp(t->s, "TextInputType.multiline") == 0;
}

// a TextInput.* method call from the framework; returns the JSON reply
static const char* text_input_call(const struct jv* call) {
  const struct jv* m = jv_get(call, "method");
  const struct jv* args = jv_get(call, "args");
  if (!m || m->t != 's') return NULL;
  if (g.debug_input) fprintf(stderr, "qnx-flutter-wayland: textinput %s\n", m->s);
  if (strcmp(m->s, "TextInput.setClient") == 0) {
    if (!args || args->t != 'a' || args->n < 2) return "[\"Bad Arguments\",\"Expected 2-element list\",null]";
    g.client = (int64_t)jv_int(&args->v[0], -1);
    text_config(&args->v[1]);
  } else if (strcmp(m->s, "TextInput.updateConfig") == 0) {
    text_config(args);
  } else if (strcmp(m->s, "TextInput.clearClient") == 0) {
    g.client = -1;
  } else if (strcmp(m->s, "TextInput.setEditingState") == 0) {
    const struct jv* t = jv_get(args, "text");
    const char* s = t && t->t == 's' ? t->s : "";
    size_t n = strlen(s) + 1;
    text_reserve(n);
    g.text_len = utf8_to_u16(s, g.text, g.text_cap);
    g.sel_base = jv_int(jv_get(args, "selectionBase"), -1);
    g.sel_extent = jv_int(jv_get(args, "selectionExtent"), -1);
    if (g.sel_base == -1 && g.sel_extent == -1) g.sel_base = g.sel_extent = 0;
    g.comp_base = jv_int(jv_get(args, "composingBase"), -1);
    g.comp_extent = jv_int(jv_get(args, "composingExtent"), -1);
    clamp_selection();
    log_text("set");
  } else if (strncmp(m->s, "TextInput.", 10) != 0) {
    return NULL;
  }
  // show, hide, setEditableSizeAndTransform, setMarkedTextRect, setStyle, ...:
  // nothing to do without an input method
  return "[null]";
}

// GTK's text input handler for a key the app did not handle: Home/End move
// the cursor, Enter performs the action (and is a newline in multi-line
// fields), a character is typed (what GTK's simple input method commits).
static bool text_input_key(uint32_t keysym, uint32_t state) {
  if (g.client < 0) return false;
  bool shift = state & GDK_SHIFT_MASK;
  switch (keysym) {
    case XKB_KEY_End: case XKB_KEY_KP_End:
      text_move((long)g.text_len, shift);
      return true;
    case XKB_KEY_Home: case XKB_KEY_KP_Home:
      text_move(0, shift);
      return true;
    case XKB_KEY_Return: case XKB_KEY_KP_Enter: case XKB_KEY_ISO_Enter: {
      bool changed = false;
      if (g.multiline && strcmp(g.input_action, "TextInputAction.newline") == 0) { text_insert("\n"); changed = true; }
      perform_action();
      return changed;
    }
  }
  if (state & (GDK_CONTROL_MASK | GDK_MOD1_MASK | GDK_MOD4_MASK | GDK_META_MASK)) return false;
  uint32_t cp = xkb_keysym_to_utf32(keysym);
  if (cp < 0x20 || cp == 0x7f || (cp >= 0x80 && cp < 0xa0)) return false;
  char utf8[8];
  if (xkb_keysym_to_utf8(keysym, utf8, sizeof utf8) <= 1) return false;
  text_insert(utf8);
  return true;
}

// ---- keyboard ----
//
// One key message goes two ways, like GTK's keyboard manager: a
// FlutterKeyEvent to the engine and a "flutter/keyevent" message; when both
// have answered and neither handled it, it goes to the text input client.

struct pending_key {
  int waiting;
  bool handled, press;
  uint32_t keysym, state;
};

static void pending_done(struct pending_key* p, bool handled) {
  p->handled = p->handled || handled;
  if (--p->waiting > 0) return;
  bool typed = false;
  if (!p->handled && p->press) typed = text_input_key(p->keysym, p->state);
  if (g.debug_input)
    fprintf(stderr, "qnx-flutter-wayland: key 0x%x %s: %s\n", p->keysym, p->press ? "down" : "up",
            p->handled ? "handled by the app" : typed ? "typed into the text field" : "not handled");
  free(p);
}

static void key_event_cb(bool handled, void* user_data) { pending_done(user_data, handled); }

static void key_message_cb(const uint8_t* data, size_t size, void* user_data) {
  struct jv j;
  bool handled = false;
  if (data && size && jv_parse(data, size, &j) == 0) {
    const struct jv* h = jv_get(&j, "handled");
    handled = h && h->t == 'b' && h->num != 0;
    jv_free(&j);
  }
  pending_done(user_data, handled);
}

static int key_pair_cmp(const void* k, const void* e) {
  uint64_t a = *(const uint64_t*)k, b = ((const struct key_pair*)e)->from;
  return a < b ? -1 : a > b;
}
static uint64_t lookup(const struct key_pair* t, size_t n, uint64_t key) {
  const struct key_pair* f = bsearch(&key, t, n, sizeof *t, key_pair_cmp);
  return f ? f->to : 0;
}

static uint64_t to_lower(uint64_t n) {
  if (n >= 0x41 && n <= 0x5a) return n - 0x41 + 0x61;
  if (n >= 0xc0 && n <= 0xde && n != 0xd7) return n - 0xc0 + 0xe0;
  return n;
}

static uint64_t physical_of(uint32_t keycode) {
  uint64_t p = lookup(xkb_to_physical, sizeof xkb_to_physical / sizeof *xkb_to_physical, keycode);
  return p ? p : ((keycode & kValueMask) | kGtkPlane);
}

static uint64_t logical_of_keysym(uint32_t keysym) {
  uint64_t l = lookup(keysym_to_logical, sizeof keysym_to_logical / sizeof *keysym_to_logical, keysym);
  if (l) return l;
  if (keysym < 256) return to_lower(keysym) | kUnicodePlane;
  return (keysym & kValueMask) | kGtkPlane;
}

static uint32_t level_char(uint32_t keycode, xkb_layout_index_t layout, xkb_level_index_t level) {
  const xkb_keysym_t* syms;
  int n = xkb_keymap_key_get_syms_by_level(g.keymap, keycode, layout, level, &syms);
  if (n != 1) return 0;
  uint32_t c = xkb_keysym_to_utf32(syms[0]);
  return c <= 0xd7ff ? c : 0xffff;
}

// The logical key of letter, digit and US punctuation keys follows the layout
// (Flutter's "layout goals", as GTK's keyboard manager derives them): a key
// whose unshifted or shifted character is a letter or digit is that letter or
// digit; keys without a Latin character are their US-layout key.
static uint64_t specified_logical(uint32_t keycode) {
  size_t ng = sizeof layout_goals / sizeof *layout_goals;
  const struct layout_goal* goal = NULL;
  for (size_t i = 0; i < ng; i++)
    if (layout_goals[i].keycode == keycode) { goal = &layout_goals[i]; break; }
  if (!goal || !g.keymap) return 0;
  xkb_layout_index_t layout = xkb_state_key_get_layout(g.kstate, keycode);
  if (layout == XKB_LAYOUT_INVALID) layout = 0;
  uint32_t clues[2] = {level_char(keycode, layout, 0), level_char(keycode, layout, 1)};
  for (int c = 0; c < 2; c++)
    for (size_t i = 0; i < ng; i++)
      if (layout_goals[i].mandatory && layout_goals[i].logical == clues[c]) return clues[c];
  bool eascii = (clues[0] && clues[0] < 0x80) || (clues[1] && clues[1] < 0x80);
  if (!eascii || goal->mandatory) return goal->logical;
  return 0;
}

static uint32_t gdk_state(void) {
  uint32_t s = 0;
  if (!g.kstate) return 0;
  if (xkb_state_mod_name_is_active(g.kstate, XKB_MOD_NAME_SHIFT, XKB_STATE_MODS_EFFECTIVE) > 0) s |= GDK_SHIFT_MASK;
  if (xkb_state_mod_name_is_active(g.kstate, XKB_MOD_NAME_CAPS, XKB_STATE_MODS_EFFECTIVE) > 0) s |= GDK_LOCK_MASK;
  if (xkb_state_mod_name_is_active(g.kstate, XKB_MOD_NAME_CTRL, XKB_STATE_MODS_EFFECTIVE) > 0) s |= GDK_CONTROL_MASK;
  if (xkb_state_mod_name_is_active(g.kstate, XKB_MOD_NAME_ALT, XKB_STATE_MODS_EFFECTIVE) > 0) s |= GDK_MOD1_MASK;
  if (xkb_state_mod_name_is_active(g.kstate, XKB_MOD_NAME_NUM, XKB_STATE_MODS_EFFECTIVE) > 0) s |= GDK_MOD2_MASK;
  // Super (logo) is Mod4, as in GTK; GDK's META bit (the framework's
  // metaLeft/metaRight) is not set: XKB's evdev keymaps have no Meta key of
  // its own (Meta shares Alt's modifier)
  if (xkb_state_mod_name_is_active(g.kstate, XKB_MOD_NAME_LOGO, XKB_STATE_MODS_EFFECTIVE) > 0) s |= GDK_MOD4_MASK;
  return s;
}

static uint64_t pressed_logical(uint64_t physical) {
  for (int i = 0; i < g.npressed; i++)
    if (g.pressed[i].physical == physical) return g.pressed[i].logical;
  return 0;
}
static uint64_t pressed_physical_of(uint64_t logical) {
  for (int i = 0; i < g.npressed; i++)
    if (g.pressed[i].logical == logical) return g.pressed[i].physical;
  return 0;
}
static void set_pressed(uint64_t physical, uint64_t logical) {
  for (int i = 0; i < g.npressed; i++)
    if (g.pressed[i].physical == physical) {
      if (logical) g.pressed[i].logical = logical;
      else g.pressed[i] = g.pressed[--g.npressed];
      return;
    }
  if (logical && g.npressed < MAX_PRESSED) {
    g.pressed[g.npressed].physical = physical;
    g.pressed[g.npressed].logical = logical;
    g.npressed++;
  }
}
static uint64_t mapped_physical(uint64_t logical) {
  for (int i = 0; i < g.nmapping; i++)
    if (g.mapping[i].logical == logical) return g.mapping[i].physical;
  return 0;
}
static void set_mapping(uint64_t physical, uint64_t logical) {
  for (int i = 0; i < g.nmapping; i++)
    if (g.mapping[i].logical == logical) { g.mapping[i].physical = physical; return; }
  if (g.nmapping < MAX_PRESSED) {
    g.mapping[g.nmapping].logical = logical;
    g.mapping[g.nmapping].physical = physical;
    g.nmapping++;
  }
}

static void send_key(FlutterKeyEventType type, uint64_t physical, uint64_t logical, const char* ch, bool synthesized,
                     double ts, struct pending_key* p) {
  FlutterKeyEvent ev = {0};
  ev.struct_size = sizeof ev;
  ev.timestamp = ts;
  ev.type = type;
  ev.physical = physical;
  ev.logical = logical;
  ev.character = ch;
  ev.synthesized = synthesized;
  ev.device_type = kFlutterKeyEventDeviceTypeKeyboard;
  g.sent_any_key_event = true;
  if (g.debug_input)
    fprintf(stderr, "qnx-flutter-wayland: key event %s physical 0x%llx logical 0x%llx%s%s%s%s\n",
            type == kFlutterKeyEventTypeDown ? "down" : type == kFlutterKeyEventTypeUp ? "up" : "repeat",
            (unsigned long long)physical, (unsigned long long)logical, ch && (unsigned char)ch[0] >= 0x20 ? " char \"" : "",
            ch && (unsigned char)ch[0] >= 0x20 ? ch : "", ch && (unsigned char)ch[0] >= 0x20 ? "\"" : "",
            synthesized ? " (synthesized)" : "");
  if (FlutterEngineSendKeyEvent(g.engine, &ev, p ? key_event_cb : NULL, p) != kSuccess && p) pending_done(p, false);
}

// The modifier keys the state says are down (or up) but the record does not:
// synthesize their events first (GTK's synchronize_pressed_states).
static void sync_modifiers(uint32_t state, double ts) {
  static const struct { uint32_t bit; uint64_t physical, logical, logical2; } mods[] = {
      {GDK_SHIFT_MASK, 0x0000700e1, 0x00200000102, 0x00200000103},
      {GDK_CONTROL_MASK, 0x0000700e0, 0x00200000100, 0x00200000101},
      {GDK_MOD1_MASK, 0x0000700e2, 0x00200000104, 0x00200000105},
  };
  for (size_t m = 0; m < sizeof mods / sizeof *mods; m++) {
    bool by_state = (state & mods[m].bit) != 0, by_record = false;
    uint64_t logicals[2] = {mods[m].logical, mods[m].logical2};
    for (int i = 0; i < 2; i++) {
      uint64_t phys = pressed_physical_of(logicals[i]);
      if (!phys) continue;
      by_record = true;
      if (!by_state) {
        send_key(kFlutterKeyEventTypeUp, phys, logicals[i], NULL, true, ts, NULL);
        set_pressed(phys, 0);
      }
    }
    if (by_state && !by_record) {
      uint64_t phys = mapped_physical(mods[m].logical);
      if (!phys) { phys = mods[m].physical; set_mapping(phys, mods[m].logical); }
      send_key(kFlutterKeyEventTypeDown, phys, mods[m].logical, NULL, true, ts, NULL);
      set_pressed(phys, mods[m].logical);
    }
  }
}

static void handle_key(uint32_t keycode, bool press) {
  if (!g.kstate || !g.engine) return;
  uint32_t keysym = xkb_state_key_get_one_sym(g.kstate, keycode);
  uint32_t state = gdk_state();  // before this key (wl_keyboard.modifiers comes after it)
  uint64_t spec = specified_logical(keycode);
  uint64_t logical = spec ? spec : logical_of_keysym(keysym);
  uint64_t physical = physical_of(keycode);
  double ts = (double)(now_ns() / 1000);
  char ch[8] = {0};
  if (press && xkb_keysym_to_utf8(keysym, ch, sizeof ch) <= 0) ch[0] = 0;

  struct pending_key* p = calloc(1, sizeof *p);
  if (!p) return;
  p->press = press;
  p->keysym = keysym;
  p->state = state;
  p->waiting = 2;

  // the embedder API's key event
  g.sent_any_key_event = false;
  sync_modifiers(state, ts);
  uint64_t last = pressed_logical(physical);
  if (press) {
    FlutterKeyEventType type = last ? kFlutterKeyEventTypeRepeat : kFlutterKeyEventTypeDown;
    if (!last) set_pressed(physical, logical);
    set_mapping(physical, logical);
    send_key(type, physical, last ? last : logical, ch[0] ? ch : NULL, false, ts, p);
  } else if (last) {
    set_pressed(physical, 0);
    send_key(kFlutterKeyEventTypeUp, physical, last, NULL, false, ts, p);
  } else {
    p->waiting--;  // a release of a key not down: nothing to send (GTK counts it handled)
    p->handled = true;
  }
  if (!g.sent_any_key_event) {  // the framework needs some key data before the message
    FlutterKeyEvent empty = {0};
    empty.struct_size = sizeof empty;
    empty.type = kFlutterKeyEventTypeDown;
    FlutterEngineSendKeyEvent(g.engine, &empty, NULL, NULL);
  }

  // the "flutter/keyevent" message, as GTK's key channel responder sends it
  // (the lock bits are the lock keys' pressed state, not their lock state)
  switch (keysym) {
    case XKB_KEY_Num_Lock: g.num_lock_pressed = press; break;
    case XKB_KEY_Caps_Lock: g.caps_lock_pressed = press; break;
    case XKB_KEY_Shift_Lock: g.shift_lock_pressed = press; break;
  }
  uint32_t mstate = state & ~(GDK_LOCK_MASK | GDK_MOD2_MASK);
  if (g.shift_lock_pressed || g.caps_lock_pressed) mstate |= GDK_LOCK_MASK;
  if (g.num_lock_pressed) mstate |= GDK_MOD2_MASK;
  struct sbuf b = {0};
  sb_fmt(&b, "{\"type\":\"%s\",\"keymap\":\"linux\",\"scanCode\":%u,\"toolkit\":\"gtk\",\"keyCode\":%u,\"modifiers\":%u",
         press ? "keydown" : "keyup", keycode, keysym, mstate);
  uint32_t u = xkb_keysym_to_utf32(keysym);
  if (u) sb_fmt(&b, ",\"unicodeScalarValues\":%u", u);
  if (spec) sb_fmt(&b, ",\"specifiedLogicalKey\":%llu", (unsigned long long)spec);
  sb_str(&b, "}");
  FlutterPlatformMessageResponseHandle* h = NULL;
  if (b.p && FlutterPlatformMessageCreateResponseHandle(g.engine, key_message_cb, p, &h) == kSuccess) {
    FlutterPlatformMessage m = {0};
    m.struct_size = sizeof m;
    m.channel = "flutter/keyevent";
    m.message = (const uint8_t*)b.p;
    m.message_size = b.n;
    m.response_handle = h;
    if (FlutterEngineSendPlatformMessage(g.engine, &m) != kSuccess) pending_done(p, false);
    FlutterPlatformMessageReleaseResponseHandle(g.engine, h);
  } else {
    pending_done(p, false);
  }
  free(b.p);
}

// focus left the window: release what is down, so no key stays stuck
static void release_all_keys(void) {
  g.repeat_key = 0;
  double ts = (double)(now_ns() / 1000);
  while (g.npressed > 0) {
    uint64_t phys = g.pressed[g.npressed - 1].physical, logical = g.pressed[g.npressed - 1].logical;
    g.npressed--;
    if (g.engine) send_key(kFlutterKeyEventTypeUp, phys, logical, NULL, true, ts, NULL);
  }
}

static void kb_keymap(void* data, struct wl_keyboard* k, uint32_t format, int32_t fd, uint32_t size) {
  (void)data; (void)k;
  if (format != WL_KEYBOARD_KEYMAP_FORMAT_XKB_V1 || size == 0) { close(fd); return; }
  char* map = mmap(NULL, size, PROT_READ, MAP_PRIVATE, fd, 0);
  close(fd);
  if (map == MAP_FAILED) { fprintf(stderr, "qnx-flutter-wayland: cannot map the keymap\n"); return; }
  struct xkb_keymap* km = xkb_keymap_new_from_buffer(g.xkb, map, strnlen(map, size), XKB_KEYMAP_FORMAT_TEXT_V1,
                                                     XKB_KEYMAP_COMPILE_NO_FLAGS);
  munmap(map, size);
  if (!km) { fprintf(stderr, "qnx-flutter-wayland: the compositor's keymap does not compile\n"); return; }
  struct xkb_state* st = xkb_state_new(km);
  if (!st) { xkb_keymap_unref(km); return; }
  if (g.kstate) xkb_state_unref(g.kstate);
  if (g.keymap) xkb_keymap_unref(g.keymap);
  g.keymap = km;
  g.kstate = st;
  if (g.debug_input) fprintf(stderr, "qnx-flutter-wayland: keymap (%u bytes)\n", size);
}
static void kb_enter(void* data, struct wl_keyboard* k, uint32_t serial, struct wl_surface* s, struct wl_array* keys) {
  (void)data; (void)k; (void)serial; (void)s; (void)keys;
  if (g.debug_input) fprintf(stderr, "qnx-flutter-wayland: keyboard focus in\n");
}
static void kb_leave(void* data, struct wl_keyboard* k, uint32_t serial, struct wl_surface* s) {
  (void)data; (void)k; (void)serial; (void)s;
  if (g.debug_input) fprintf(stderr, "qnx-flutter-wayland: keyboard focus out\n");
  release_all_keys();
}
static void kb_key(void* data, struct wl_keyboard* k, uint32_t serial, uint32_t time, uint32_t key, uint32_t state) {
  (void)data; (void)k; (void)serial; (void)time;
  uint32_t keycode = key + 8;  // evdev code -> XKB keycode
  bool press = state == WL_KEYBOARD_KEY_STATE_PRESSED;
  handle_key(keycode, press);
  if (press && g.keymap && g.repeat_rate > 0 && xkb_keymap_key_repeats(g.keymap, keycode)) {
    g.repeat_key = keycode;
    g.repeat_next = now_ns() + (uint64_t)g.repeat_delay * 1000000ULL;
  } else if (!press && keycode == g.repeat_key) {
    g.repeat_key = 0;
  }
}
static void kb_modifiers(void* data, struct wl_keyboard* k, uint32_t serial, uint32_t dep, uint32_t lat, uint32_t lock,
                         uint32_t group) {
  (void)data; (void)k; (void)serial;
  if (g.kstate) xkb_state_update_mask(g.kstate, dep, lat, lock, 0, 0, group);
}
static void kb_repeat_info(void* data, struct wl_keyboard* k, int32_t rate, int32_t delay) {
  (void)data; (void)k;
  g.repeat_rate = rate;
  g.repeat_delay = delay;
  if (rate <= 0) g.repeat_key = 0;
}
static const struct wl_keyboard_listener keyboard_listener = {kb_keymap, kb_enter, kb_leave, kb_key, kb_modifiers,
                                                              kb_repeat_info};

// the held key's next repeat, when due; returns the poll timeout (ms) until it
static int run_key_repeat(int timeout) {
  if (!g.repeat_key || g.repeat_rate <= 0) return timeout;
  uint64_t now = now_ns();
  if (now >= g.repeat_next) {
    handle_key(g.repeat_key, true);
    g.repeat_next = now + 1000000000ULL / (uint64_t)g.repeat_rate;
  }
  int ms = (int)((g.repeat_next - now + 999999) / 1000000);
  return timeout < 0 || ms < timeout ? ms : timeout;
}

// ---- platform messages from the app ----

// "flutter/keyboard" getKeyboardState: the keys down, {physical: logical}, in
// the standard method codec
static void reply_keyboard_state(const FlutterPlatformMessageResponseHandle* h) {
  uint8_t out[3 + MAX_PRESSED * 18];
  size_t n = 0;
  out[n++] = 0;   // success envelope
  out[n++] = 13;  // map
  out[n++] = (uint8_t)g.npressed;
  for (int i = 0; i < g.npressed; i++) {
    uint64_t kv[2] = {g.pressed[i].physical, g.pressed[i].logical};
    for (int j = 0; j < 2; j++) {
      out[n++] = 4;  // int64, little-endian
      for (int b = 0; b < 8; b++) out[n++] = (uint8_t)(kv[j] >> (8 * b));
    }
  }
  FlutterEngineSendPlatformMessageResponse(g.engine, h, out, n);
}

static void platform_message(const FlutterPlatformMessage* msg, void* user_data) {
  (void)user_data;
  if (strcmp(msg->channel, "flutter/textinput") == 0) {
    struct jv j;
    const char* reply = NULL;
    if (jv_parse(msg->message, msg->message_size, &j) == 0) {
      reply = text_input_call(&j);
      jv_free(&j);
    }
    FlutterEngineSendPlatformMessageResponse(g.engine, msg->response_handle, (const uint8_t*)reply,
                                             reply ? strlen(reply) : 0);
    return;
  }
  if (strcmp(msg->channel, "flutter/keyboard") == 0 && msg->message_size > 2 && msg->message[0] == 7 &&
      msg->message_size - 2 >= 16 && memcmp(msg->message + 2, "getKeyboardState", 16) == 0) {
    reply_keyboard_state(msg->response_handle);
    return;
  }
  // anything else is not implemented here (the app gets MissingPluginException)
  FlutterEngineSendPlatformMessageResponse(g.engine, msg->response_handle, NULL, 0);
}

// ---- seat and registry ----

static void seat_caps(void* data, struct wl_seat* seat, uint32_t caps) {
  (void)data;
  if ((caps & WL_SEAT_CAPABILITY_POINTER) && g.pointer == NULL) {
    g.pointer = wl_seat_get_pointer(seat);
    wl_pointer_add_listener(g.pointer, &pointer_listener, NULL);
  } else if (!(caps & WL_SEAT_CAPABILITY_POINTER) && g.pointer != NULL) {
    // The seat lost its last pointer device (a remote-desktop server removes
    // its virtual pointer when a viewer leaves, and adds a new one for the
    // next viewer). The compositor sends nothing more to this wl_pointer:
    // end the Flutter pointer and take a new wl_pointer when one is back.
    if (g.pointer_added) {
      if (g.buttons) { g.buttons = 0; send_pointer(kUp); }
      send_pointer(kRemove);
      g.pointer_added = false;
    }
    wl_pointer_release(g.pointer);
    g.pointer = NULL;
  }
  if ((caps & WL_SEAT_CAPABILITY_KEYBOARD) && g.keyboard == NULL) {
    g.keyboard = wl_seat_get_keyboard(seat);
    wl_keyboard_add_listener(g.keyboard, &keyboard_listener, NULL);
  } else if (!(caps & WL_SEAT_CAPABILITY_KEYBOARD) && g.keyboard != NULL) {
    release_all_keys();
    wl_keyboard_release(g.keyboard);
    g.keyboard = NULL;
  }
}
static void seat_name(void* data, struct wl_seat* seat, const char* name) {
  (void)data; (void)seat; (void)name;
}
static const struct wl_seat_listener seat_listener = {seat_caps, seat_name};

static void registry_global(void* data, struct wl_registry* r, uint32_t name, const char* iface,
                            uint32_t version) {
  (void)data;
  if (strcmp(iface, wl_compositor_interface.name) == 0) {
    g.compositor_version = version < 6 ? version : 6;
    g.compositor = wl_registry_bind(r, name, &wl_compositor_interface, g.compositor_version);
  } else if (strcmp(iface, wl_shm_interface.name) == 0)
    g.shm = wl_registry_bind(r, name, &wl_shm_interface, 1);
  else if (strcmp(iface, xdg_wm_base_interface.name) == 0) {
    g.wm_base = wl_registry_bind(r, name, &xdg_wm_base_interface, 1);
    xdg_wm_base_add_listener(g.wm_base, &wm_base_listener, NULL);
  } else if (strcmp(iface, wl_seat_interface.name) == 0 && g.seat == NULL) {
    g.seat = wl_registry_bind(r, name, &wl_seat_interface, version < 5 ? version : 5);
    wl_seat_add_listener(g.seat, &seat_listener, NULL);
  } else if (strcmp(iface, wl_output_interface.name) == 0 && version >= 2) {
    for (int i = 0; i < MAX_OUTPUTS; i++)
      if (g.outputs[i].wl == NULL) {
        g.outputs[i].wl = wl_registry_bind(r, name, &wl_output_interface, version < 4 ? version : 4);
        g.outputs[i].name = name;
        g.outputs[i].scale = 1;
        g.outputs[i].entered = false;
        wl_output_add_listener(g.outputs[i].wl, &output_listener, NULL);
        break;
      }
  }
}
static void registry_remove(void* data, struct wl_registry* r, uint32_t name) {
  (void)data; (void)r;
  for (int i = 0; i < MAX_OUTPUTS; i++)
    if (g.outputs[i].wl && g.outputs[i].name == name) {
      if (wl_output_get_version(g.outputs[i].wl) >= WL_OUTPUT_RELEASE_SINCE_VERSION) wl_output_release(g.outputs[i].wl);
      else wl_output_destroy(g.outputs[i].wl);
      memset(&g.outputs[i], 0, sizeof g.outputs[i]);
      update_scale();
    }
}
static const struct wl_registry_listener registry_listener = {registry_global, registry_remove};

// ---- platform task runner ----

static bool runs_on_platform(void* user_data) {
  (void)user_data;
  return pthread_equal(pthread_self(), g.platform_thread);
}

static void post_task(FlutterTask task, uint64_t target_time, void* user_data) {
  (void)user_data;
  pthread_mutex_lock(&g.task_mu);
  if (g.ntasks < MAX_TASKS) {
    g.tasks[g.ntasks].task = task;
    g.tasks[g.ntasks].target = target_time;
    g.ntasks++;
  } else {
    fprintf(stderr, "task queue full\n");
  }
  pthread_mutex_unlock(&g.task_mu);
  wake_up();
}

// Runs the tasks that are due; returns the poll timeout (ms) until the next one.
static int run_due_tasks(void) {
  for (;;) {
    FlutterTask t;
    bool found = false;
    uint64_t now = now_ns(), next = UINT64_MAX;
    pthread_mutex_lock(&g.task_mu);
    for (int i = 0; i < g.ntasks; i++) {
      if (g.tasks[i].target <= now) {
        t = g.tasks[i].task;
        g.tasks[i] = g.tasks[--g.ntasks];
        found = true;
        break;
      }
      if (g.tasks[i].target < next) next = g.tasks[i].target;
    }
    pthread_mutex_unlock(&g.task_mu);
    if (found) {
      FlutterEngineRunTask(g.engine, &t);
      continue;
    }
    if (next == UINT64_MAX) return -1;
    uint64_t ms = (next - now + 999999) / 1000000;
    return ms > 1000 ? 1000 : (int)ms;
  }
}

static void on_signal(int s) {
  (void)s;
  g.closed = true;
  wake_up();
}

static void usage(FILE* f, const char* prog) {
  fprintf(f,
          "usage: %s [--size WxH] [--title TEXT] [--app-id ID] <bundle dir>\n"
          "Runs a Flutter app (release AOT) in a Wayland window (labwc).\n"
          "  <bundle dir>/flutter_assets/  assets (flutter build bundle)\n"
          "  <bundle dir>/libapp.so        the app's AOT code (gen_snapshot app-aot-elf)\n"
          "  <bundle dir>/icudtl.dat       optional, else %s\n"
          "  --size WxH     window size the app starts with (default 480x640);\n"
          "                 the compositor may still resize it\n"
          "  --title TEXT   window title (default \"Flutter on QNX\")\n"
          "  --app-id ID    Wayland app id (default qnx-flutter-wayland)\n"
          "  --renderer R   auto (default) and sw: the software renderer (CPU);\n"
          "                 gl: OpenGL ES, read back into the window's buffers\n"
          "                 (fails at start when GL cannot be used; if its\n"
          "                 framebuffer breaks later, the app restarts in software)\n"
          "  --impeller, --no-impeller\n"
          "                 with --renderer gl: Impeller (default) or Skia\n"
          "Mouse, wheel and keyboard input; typed characters go to text fields (no IME).\n"
          "The device pixel ratio is the output's scale (wl_output, preferred_buffer_scale).\n"
          "QNX_FLUTTER_RENDERER=auto|gl|sw and QNX_FLUTTER_IMPELLER=1|0 are the same as\n"
          "the options; QNX_FLUTTER_EGL_LIB / QNX_FLUTTER_GLES_LIB name other EGL/GLES libraries.\n"
          "QNX_FLUTTER_GL_SELFTEST=<s> checks the GL read-back with a known frame (no app\n"
          "code runs; uses GL unless --renderer sw), shows it for <s> s and exits\n"
          "(0 = the pixels are right);\n"
          "QNX_FLUTTER_GL_READ=rgba reads RGBA and swaps even where BGRA can be read,\n"
          "=sync reads on the raster thread (with GLES 3 a reader thread reads the\n"
          "frames from two framebuffers), =rgba,sync both;\n"
          "QNX_FLUTTER_GL_PROBE=0 skips the trial GL set-up in a child process;\n"
          "QNX_FLUTTER_GL_FAULT=fbo:<n>|fbo-once:<n> (tests) breaks the framebuffer from,\n"
          "or only at, frame <n>.\n"
          "QNX_FLUTTER_FPS=<s> prints the frames presented per second every <s> s.\n"
          "QNX_FLUTTER_SCALE=<n> sets the scale (1-8); QNX_FLUTTER_DEBUG_INPUT=1 logs input.\n"
          "Needs WAYLAND_DISPLAY and XDG_RUNTIME_DIR of the desktop session.\n",
          prog, ICU_DATA_DEFAULT);
}

enum renderer { RENDER_AUTO, RENDER_GL, RENDER_SW };

static int parse_renderer(const char* s) {
  if (strcmp(s, "auto") == 0) return RENDER_AUTO;
  if (strcmp(s, "gl") == 0) return RENDER_GL;
  if (strcmp(s, "sw") == 0 || strcmp(s, "software") == 0) return RENDER_SW;
  return -1;
}

static FlutterEngineResult run_sw_engine(const FlutterProjectArgs* args) {
  FlutterRendererConfig rc;
  memset(&rc, 0, sizeof rc);
  rc.type = kSoftware;
  rc.software.struct_size = sizeof(FlutterSoftwareRendererConfig);
  rc.software.surface_present_callback = present;
  return FlutterEngineRun(FLUTTER_ENGINE_VERSION, &rc, args, NULL, &g.engine);
}

// GL is lost (its framebuffer cannot be made): the engine goes and a new one
// runs the app with the software renderer (the app starts again). Platform thread.
static bool restart_in_software(FlutterProjectArgs* args) {
  FlutterEngineShutdown(g.engine);
  g.engine = NULL;
  gl_fini();
  pthread_mutex_lock(&g.task_mu);
  g.ntasks = 0;  // the old engine's tasks
  pthread_mutex_unlock(&g.task_mu);
  g.pointer_added = false;  // the new engine has not seen the pointer, keys or text client yet
  g.buttons = 0;
  g.npressed = 0;
  g.nmapping = 0;
  g.repeat_key = 0;
  g.sent_any_key_event = false;
  g.client = -1;
  args->command_line_argc = 0;
  args->command_line_argv = NULL;
  FlutterEngineResult r = run_sw_engine(args);
  if (r != kSuccess) {
    fprintf(stderr, "qnx-flutter-wayland: FlutterEngineRun (software) failed: %d\n", (int)r);
    return false;
  }
  printf("qnx-flutter-wayland: renderer software (CPU)\n");
  fflush(stdout);
  send_metrics();
  return true;
}

int main(int argc, char** argv) {
  const char* title = "Flutter on QNX";
  const char* app_id = "qnx-flutter-wayland";
  const char* dir = NULL;
  int renderer = RENDER_AUTO;
  bool impeller = true;
  const char* env_r = getenv("QNX_FLUTTER_RENDERER");
  if (env_r && *env_r && (renderer = parse_renderer(env_r)) < 0) {
    fprintf(stderr, "bad QNX_FLUTTER_RENDERER %s (want auto, gl or sw)\n", env_r); return 2;
  }
  const char* env_i = getenv("QNX_FLUTTER_IMPELLER");
  if (env_i && *env_i) {
    if (strcmp(env_i, "1") == 0) impeller = true;
    else if (strcmp(env_i, "0") == 0) impeller = false;
    else { fprintf(stderr, "bad QNX_FLUTTER_IMPELLER %s (want 1 or 0)\n", env_i); return 2; }
  }
  for (int i = 1; i < argc; i++) {
    if (strcmp(argv[i], "-h") == 0 || strcmp(argv[i], "--help") == 0) { usage(stdout, argv[0]); return 0; }
    if (strcmp(argv[i], "--size") == 0 && i + 1 < argc) {
      int w = 0, h = 0;
      if (sscanf(argv[++i], "%dx%d", &w, &h) != 2 || w < 64 || h < 64 || w > 8192 || h > 8192) {
        fprintf(stderr, "bad --size %s (want WxH, 64..8192)\n", argv[i]); return 2;
      }
      g.width = w; g.height = h;
    } else if (strcmp(argv[i], "--title") == 0 && i + 1 < argc) title = argv[++i];
    else if (strcmp(argv[i], "--app-id") == 0 && i + 1 < argc) app_id = argv[++i];
    else if (strcmp(argv[i], "--renderer") == 0 && i + 1 < argc) {
      if ((renderer = parse_renderer(argv[++i])) < 0) {
        fprintf(stderr, "bad --renderer %s (want auto, gl or sw)\n", argv[i]); return 2;
      }
    } else if (strcmp(argv[i], "--impeller") == 0) impeller = true;
    else if (strcmp(argv[i], "--no-impeller") == 0) impeller = false;
    else if (argv[i][0] == '-') { fprintf(stderr, "unknown option %s\n", argv[i]); usage(stderr, argv[0]); return 2; }
    else if (!dir) dir = argv[i];
    else { usage(stderr, argv[0]); return 2; }
  }
  if (!dir) { usage(stderr, argv[0]); return 2; }
  const char* fps = getenv("QNX_FLUTTER_FPS");
  if (fps && *fps) { g.fps_every = atoi(fps); if (g.fps_every <= 0) g.fps_every = 5; }
  const char* sc = getenv("QNX_FLUTTER_SCALE");
  if (sc && *sc) {
    g.forced_scale = atoi(sc);
    if (g.forced_scale < 1 || g.forced_scale > 8) { fprintf(stderr, "bad QNX_FLUTTER_SCALE %s (want 1..8)\n", sc); return 2; }
    g.scale = g.forced_scale;
  }
  g.debug_input = getenv("QNX_FLUTTER_DEBUG_INPUT") != NULL;
  char assets[PATH_MAX], icu[PATH_MAX], elf[PATH_MAX];
  snprintf(assets, sizeof assets, "%s/flutter_assets", dir);
  snprintf(icu, sizeof icu, "%s/icudtl.dat", dir);
  if (access(icu, R_OK) != 0) snprintf(icu, sizeof icu, "%s", ICU_DATA_DEFAULT);
  snprintf(elf, sizeof elf, "%s/libapp.so", dir);

  pthread_mutex_init(&g.buf_mu, NULL);
  pthread_mutex_init(&g.task_mu, NULL);
  if (pipe2(g.wake, O_CLOEXEC | O_NONBLOCK) != 0) { perror("pipe2"); return 1; }
  g.platform_thread = pthread_self();
  signal(SIGINT, on_signal);
  signal(SIGTERM, on_signal);
  g.xkb = xkb_context_new(XKB_CONTEXT_NO_DEFAULT_INCLUDES | XKB_CONTEXT_NO_ENVIRONMENT_NAMES);
  if (!g.xkb) { fprintf(stderr, "xkb_context_new failed\n"); return 1; }

  g.display = wl_display_connect(NULL);
  if (!g.display) { fprintf(stderr, "cannot connect to the Wayland display (WAYLAND_DISPLAY, XDG_RUNTIME_DIR)\n"); return 1; }
  struct wl_registry* reg = wl_display_get_registry(g.display);
  wl_registry_add_listener(reg, &registry_listener, NULL);
  wl_display_roundtrip(g.display);
  wl_display_roundtrip(g.display);
  if (!g.compositor || !g.shm || !g.wm_base) { fprintf(stderr, "compositor lacks wl_compositor/wl_shm/xdg_wm_base\n"); return 1; }

  g.surface = wl_compositor_create_surface(g.compositor);
  wl_surface_add_listener(g.surface, &surface_listener, NULL);
  g.xdg_surface = xdg_wm_base_get_xdg_surface(g.wm_base, g.surface);
  xdg_surface_add_listener(g.xdg_surface, &xdg_surface_listener, NULL);
  g.toplevel = xdg_surface_get_toplevel(g.xdg_surface);
  xdg_toplevel_add_listener(g.toplevel, &toplevel_listener, NULL);
  xdg_toplevel_set_title(g.toplevel, title);
  xdg_toplevel_set_app_id(g.toplevel, app_id);
  wl_surface_commit(g.surface);
  while (!g.configured && wl_display_dispatch(g.display) != -1) {}

  FlutterEngineAOTDataSource src = {0};
  src.type = kFlutterEngineAOTDataSourceTypeElfPath;
  src.elf_path = elf;
  FlutterEngineAOTData aot = NULL;
  if (FlutterEngineCreateAOTData(&src, &aot) != kSuccess) { fprintf(stderr, "cannot load %s\n", elf); return 1; }

  FlutterTaskRunnerDescription platform = {0};
  platform.struct_size = sizeof platform;
  platform.runs_task_on_current_thread_callback = runs_on_platform;
  platform.post_task_callback = post_task;
  FlutterCustomTaskRunners runners = {0};
  runners.struct_size = sizeof runners;
  runners.platform_task_runner = &platform;

  FlutterProjectArgs args = {0};
  args.struct_size = sizeof args;
  args.assets_path = assets;
  args.icu_data_path = icu;
  args.aot_data = aot;
  args.custom_task_runners = &runners;
  args.platform_message_callback = platform_message;

  // auto = the software renderer: with the read-back through the CPU it was
  // faster than GL on the boards measured; GL only when asked for (--renderer
  // gl, or the GL self-test)
  const char* st = getenv("QNX_FLUTTER_GL_SELFTEST");
  if (renderer == RENDER_AUTO && st && *st) renderer = RENDER_GL;
  if (renderer == RENDER_AUTO) {
    fprintf(stderr, "qnx-flutter-wayland: renderer auto: the software renderer (OpenGL ES with --renderer gl)\n");
    renderer = RENDER_SW;
  }
  FlutterRendererConfig rc;
  FlutterEngineResult r = kInvalidArguments;
  if (renderer == RENDER_GL) {
    char why[256] = "";
    if (!gl_probe(why, sizeof why) || !gl_init(why, sizeof why)) {
      fprintf(stderr, "qnx-flutter-wayland: --renderer gl: OpenGL ES is not available: %s\n", why);
      FlutterEngineCollectAOTData(aot);
      return 1;
    } else {
      fprintf(stderr, "qnx-flutter-wayland: OpenGL ES set up: %s\n", gl.info);
      if (st && *st) {
        int rc_st = gl_selftest(atoi(st));
        gl_fini();
        FlutterEngineCollectAOTData(aot);
        return rc_st;
      }
      gl_renderer_config(&rc);
      const char* eargv[] = {argv[0], impeller ? "--enable-impeller=true" : "--enable-impeller=false"};
      args.command_line_argc = 2;
      args.command_line_argv = eargv;
      gl.active = true;
      r = FlutterEngineRun(FLUTTER_ENGINE_VERSION, &rc, &args, NULL, &g.engine);
      args.command_line_argc = 0;
      args.command_line_argv = NULL;
      if (r != kSuccess) {
        gl_fini();
        g.engine = NULL;
        fprintf(stderr, "qnx-flutter-wayland: --renderer gl: the Flutter engine cannot render with OpenGL ES "
                        "(FlutterEngineRun: %d; an engine built without GL?)\n", (int)r);
        FlutterEngineCollectAOTData(aot);
        return 1;
      }
    }
  }
  if (!gl.active) {
    r = run_sw_engine(&args);
    if (r != kSuccess) { fprintf(stderr, "FlutterEngineRun failed: %d\n", (int)r); return 1; }
    printf("qnx-flutter-wayland: renderer software (CPU)\n");
  } else {
    printf("qnx-flutter-wayland: renderer gl, %s: %s\n", impeller ? "Impeller" : "Skia", gl.info);
  }
  send_metrics();
  printf("qnx-flutter-wayland: running %s (%dx%d, scale %d)\n", dir, g.width, g.height, g.scale);
  fflush(stdout);

  int exit_rc = 0;
  while (!g.closed) {
    if (gl.lost && gl.active && !restart_in_software(&args)) { exit_rc = 1; break; }
    int timeout = run_key_repeat(run_due_tasks());
    while (wl_display_prepare_read(g.display) != 0) wl_display_dispatch_pending(g.display);
    wl_display_flush(g.display);
    struct pollfd fds[2] = {{wl_display_get_fd(g.display), POLLIN, 0}, {g.wake[0], POLLIN, 0}};
    int n = poll(fds, 2, timeout);
    if (n > 0 && (fds[0].revents & POLLIN)) {
      if (wl_display_read_events(g.display) == -1) break;
    } else {
      wl_display_cancel_read(g.display);
    }
    if (fds[0].revents & (POLLERR | POLLHUP)) break;
    if (fds[1].revents & POLLIN) {
      char tmp[64];
      while (read(g.wake[0], tmp, sizeof tmp) > 0) {}
    }
    wl_display_dispatch_pending(g.display);
  }

  if (g.engine) FlutterEngineShutdown(g.engine);
  if (gl.active) gl_fini();
  FlutterEngineCollectAOTData(aot);
  for (int i = 0; i < NBUF; i++) destroy_buf(&g.bufs[i]);
  if (g.kstate) xkb_state_unref(g.kstate);
  if (g.keymap) xkb_keymap_unref(g.keymap);
  xkb_context_unref(g.xkb);
  free(g.text);
  wl_display_disconnect(g.display);
  return exit_rc;
}
