// wl-type: types keys into the focused Wayland window through a virtual
// keyboard (zwp_virtual_keyboard_v1, which labwc and other wlroots
// compositors offer), for tests of keyboard input (as wtype does).
//
//   wl-type [-d MS] [TEXT | -k KEY | -P KEY | -p KEY | -M MOD | -m MOD | -s MS]...
//
// TEXT is typed character by character (Shift and AltGr as the US keymap
// needs them); -k presses and releases a key by keysym name (Return, Tab,
// BackSpace, Left, F1, ...), -P presses it, -p releases it; -M/-m press and
// release a modifier (shift, ctrl, alt, logo, altgr); -s sleeps MS ms; -d sets
// the delay between key events (default 20 ms). The virtual keyboard has its
// own keymap (US layout, built here with libxkbcommon) and modifier state.
#define _QNX_SOURCE 1
#include <fcntl.h>
#include <stdbool.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/mman.h>
#include <time.h>
#include <unistd.h>

#include <wayland-client.h>
#include <xkbcommon/xkbcommon.h>

#include "virtual-keyboard-unstable-v1-client-protocol.h"

static struct wl_display* display;
static struct wl_seat* seat;
static struct zwp_virtual_keyboard_manager_v1* manager;
static struct zwp_virtual_keyboard_v1* vkbd;
static struct xkb_keymap* keymap;
static struct xkb_state* state;
static int delay_ms = 20;
static uint32_t t0;

static void registry_global(void* data, struct wl_registry* r, uint32_t name, const char* iface, uint32_t version) {
  (void)data; (void)version;
  if (strcmp(iface, wl_seat_interface.name) == 0 && !seat)
    seat = wl_registry_bind(r, name, &wl_seat_interface, 1);
  else if (strcmp(iface, zwp_virtual_keyboard_manager_v1_interface.name) == 0)
    manager = wl_registry_bind(r, name, &zwp_virtual_keyboard_manager_v1_interface, 1);
}
static void registry_remove(void* data, struct wl_registry* r, uint32_t name) { (void)data; (void)r; (void)name; }
static const struct wl_registry_listener registry_listener = {registry_global, registry_remove};

static uint32_t ms_now(void) {
  struct timespec ts;
  clock_gettime(CLOCK_MONOTONIC, &ts);
  return (uint32_t)(ts.tv_sec * 1000 + ts.tv_nsec / 1000000) - t0;
}

static void sleep_ms(int ms) {
  if (ms <= 0) return;
  struct timespec ts = {ms / 1000, (long)(ms % 1000) * 1000000L};
  nanosleep(&ts, NULL);
}

// one key event, then the modifier state it leaves (as a keyboard would)
static void key(xkb_keycode_t kc, bool down) {
  zwp_virtual_keyboard_v1_key(vkbd, ms_now(), kc - 8, down ? WL_KEYBOARD_KEY_STATE_PRESSED : WL_KEYBOARD_KEY_STATE_RELEASED);
  xkb_state_update_key(state, kc, down ? XKB_KEY_DOWN : XKB_KEY_UP);
  zwp_virtual_keyboard_v1_modifiers(vkbd, xkb_state_serialize_mods(state, XKB_STATE_MODS_DEPRESSED),
                                    xkb_state_serialize_mods(state, XKB_STATE_MODS_LATCHED),
                                    xkb_state_serialize_mods(state, XKB_STATE_MODS_LOCKED),
                                    xkb_state_serialize_layout(state, XKB_STATE_LAYOUT_EFFECTIVE));
  wl_display_roundtrip(display);
  sleep_ms(delay_ms);
}

// the key and level of the keymap that give this keysym
static bool find_key(xkb_keysym_t sym, xkb_keycode_t* kc_out, xkb_level_index_t* level_out) {
  xkb_keycode_t min = xkb_keymap_min_keycode(keymap), max = xkb_keymap_max_keycode(keymap);
  for (xkb_level_index_t lv = 0; lv < 4; lv++)
    for (xkb_keycode_t kc = min; kc <= max; kc++) {
      if (lv >= xkb_keymap_num_levels_for_key(keymap, kc, 0)) continue;
      const xkb_keysym_t* syms;
      int n = xkb_keymap_key_get_syms_by_level(keymap, kc, 0, lv, &syms);
      if (n == 1 && syms[0] == sym) { *kc_out = kc; *level_out = lv; return true; }
    }
  return false;
}

static xkb_keycode_t keycode_of(const char* keysym_name) {
  xkb_keysym_t sym = xkb_keysym_from_name(keysym_name, XKB_KEYSYM_CASE_INSENSITIVE);
  xkb_keycode_t kc;
  xkb_level_index_t lv;
  if (sym == XKB_KEY_NoSymbol || !find_key(sym, &kc, &lv)) return 0;
  return kc;
}

static const char* modifier_key(const char* mod) {
  if (strcmp(mod, "shift") == 0) return "Shift_L";
  if (strcmp(mod, "ctrl") == 0) return "Control_L";
  if (strcmp(mod, "alt") == 0) return "Alt_L";
  if (strcmp(mod, "logo") == 0) return "Super_L";
  if (strcmp(mod, "altgr") == 0) return "ISO_Level3_Shift";
  return NULL;
}

// a character: its key, with Shift and/or AltGr held for the level it is on
static int type_char(uint32_t cp) {
  xkb_keysym_t sym = xkb_utf32_to_keysym(cp);
  xkb_keycode_t kc;
  xkb_level_index_t lv;
  if (sym == XKB_KEY_NoSymbol || !find_key(sym, &kc, &lv)) {
    fprintf(stderr, "wl-type: no key for U+%04X in the keymap\n", cp);
    return -1;
  }
  xkb_keycode_t shift = (lv & 1) ? keycode_of("Shift_L") : 0;
  xkb_keycode_t altgr = (lv & 2) ? keycode_of("ISO_Level3_Shift") : 0;
  if (shift) key(shift, true);
  if (altgr) key(altgr, true);
  key(kc, true);
  key(kc, false);
  if (altgr) key(altgr, false);
  if (shift) key(shift, false);
  return 0;
}

static int type_text(const char* s) {
  const unsigned char* p = (const unsigned char*)s;
  while (*p) {
    uint32_t cp;
    int extra;
    if (*p < 0x80) { cp = *p; extra = 0; }
    else if ((*p & 0xe0) == 0xc0) { cp = *p & 0x1f; extra = 1; }
    else if ((*p & 0xf0) == 0xe0) { cp = *p & 0x0f; extra = 2; }
    else { cp = *p & 0x07; extra = 3; }
    p++;
    for (int i = 0; i < extra && *p; i++, p++) cp = (cp << 6) | (*p & 0x3f);
    if (type_char(cp) != 0) return -1;
  }
  return 0;
}

static void usage(FILE* f) {
  fprintf(f,
          "usage: wl-type [-d MS] [TEXT | -k KEY | -P KEY | -p KEY | -M MOD | -m MOD | -s MS]...\n"
          "Types into the focused Wayland window with a virtual keyboard (US keymap).\n"
          "  TEXT     typed character by character\n"
          "  -k KEY   press and release a key by keysym name (Return, Tab, BackSpace, Left, ...)\n"
          "  -P KEY / -p KEY   press / release a key\n"
          "  -M MOD / -m MOD   press / release a modifier: shift, ctrl, alt, logo, altgr\n"
          "  -s MS    sleep MS milliseconds;  -d MS  delay between key events (default 20)\n"
          "Needs WAYLAND_DISPLAY and XDG_RUNTIME_DIR; the compositor must offer\n"
          "zwp_virtual_keyboard_manager_v1.\n");
}

int main(int argc, char** argv) {
  if (argc < 2) { usage(stderr); return 2; }
  if (strcmp(argv[1], "-h") == 0 || strcmp(argv[1], "--help") == 0) { usage(stdout); return 0; }
  for (int i = 1; i < argc; i++)  // check the options before typing anything
    if (argv[i][0] == '-' && argv[i][1] && strchr("kPpMmsd", argv[i][1]) && !argv[i][2] && i + 1 >= argc) {
      fprintf(stderr, "wl-type: %s needs an argument\n", argv[i]);
      return 2;
    }
  struct timespec ts;
  clock_gettime(CLOCK_MONOTONIC, &ts);
  t0 = (uint32_t)(ts.tv_sec * 1000 + ts.tv_nsec / 1000000) - 1;

  struct xkb_context* ctx = xkb_context_new(XKB_CONTEXT_NO_FLAGS);
  struct xkb_rule_names names = {.rules = "evdev", .model = "pc105", .layout = "us"};
  keymap = ctx ? xkb_keymap_new_from_names(ctx, &names, XKB_KEYMAP_COMPILE_NO_FLAGS) : NULL;
  if (!keymap) { fprintf(stderr, "wl-type: no US keymap (xkeyboard-config data)\n"); return 1; }
  state = xkb_state_new(keymap);
  char* km = xkb_keymap_get_as_string(keymap, XKB_KEYMAP_FORMAT_TEXT_V1);
  if (!state || !km) return 1;

  display = wl_display_connect(NULL);
  if (!display) { fprintf(stderr, "wl-type: cannot connect to the Wayland display\n"); return 1; }
  struct wl_registry* reg = wl_display_get_registry(display);
  wl_registry_add_listener(reg, &registry_listener, NULL);
  wl_display_roundtrip(display);
  if (!seat || !manager) { fprintf(stderr, "wl-type: the compositor has no virtual keyboard (zwp_virtual_keyboard_manager_v1)\n"); return 1; }
  vkbd = zwp_virtual_keyboard_manager_v1_create_virtual_keyboard(manager, seat);

  size_t size = strlen(km) + 1;
  char name[64];
  snprintf(name, sizeof name, "/wl-type-%d", getpid());
  int fd = shm_open(name, O_RDWR | O_CREAT | O_EXCL, 0600);
  if (fd < 0) { perror("wl-type: shm_open"); return 1; }
  shm_unlink(name);
  if (ftruncate(fd, (off_t)size) != 0) { perror("wl-type: ftruncate"); return 1; }
  void* p = mmap(NULL, size, PROT_READ | PROT_WRITE, MAP_SHARED, fd, 0);
  if (p == MAP_FAILED) { perror("wl-type: mmap"); return 1; }
  memcpy(p, km, size);
  munmap(p, size);
  zwp_virtual_keyboard_v1_keymap(vkbd, WL_KEYBOARD_KEYMAP_FORMAT_XKB_V1, fd, (uint32_t)size);
  wl_display_roundtrip(display);
  close(fd);
  free(km);
  sleep_ms(100);  // the compositor sends the new keymap to the focused client

  int rc = 0;
  for (int i = 1; i < argc && rc == 0; i++) {
    const char* a = argv[i];
    if (strcmp(a, "--") == 0) {
      for (i++; i < argc && rc == 0; i++) rc = type_text(argv[i]);
      break;
    }
    if (a[0] != '-' || !a[1] || a[2]) { rc = type_text(a); continue; }
    const char* v = argv[++i];
    switch (a[1]) {
      case 'd': delay_ms = atoi(v); break;
      case 's': sleep_ms(atoi(v)); break;
      case 'k': case 'P': case 'p': {
        xkb_keycode_t kc = keycode_of(v);
        if (!kc) { fprintf(stderr, "wl-type: no key %s in the keymap\n", v); rc = 1; break; }
        if (a[1] != 'p') key(kc, true);
        if (a[1] != 'P') key(kc, false);
        break;
      }
      case 'M': case 'm': {
        const char* k = modifier_key(v);
        xkb_keycode_t kc = k ? keycode_of(k) : 0;
        if (!kc) { fprintf(stderr, "wl-type: unknown modifier %s\n", v); rc = 1; break; }
        key(kc, a[1] == 'M');
        break;
      }
      default: fprintf(stderr, "wl-type: unknown option %s\n", a); usage(stderr); rc = 2; break;
    }
  }
  zwp_virtual_keyboard_v1_destroy(vkbd);
  wl_display_roundtrip(display);
  wl_display_disconnect(display);
  return rc;
}
