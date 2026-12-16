# qnx-flutter-wayland: a small Flutter embedder for QNX on Wayland (labwc).
# Written for this tree (files/qnx_flutter_wayland.c, C): an xdg-shell window
# on wl_shm buffers that the engine's software renderer draws into; its own
# platform task runner (poll on the Wayland fd, a wake pipe and the next
# task's time). Input: mouse (pointer, wheel) and keyboard. Keys are handled
# as Flutter's Linux (GTK) embedder handles them: libxkbcommon reads the
# compositor's keymap; every key goes to the app as a Flutter key event
# (physical and logical key from Flutter's GTK key tables, in
# files/flutter_key_mapping.h) and as a "flutter/keyevent" message in GTK's
# form; key repeat at the compositor's rate. Text input: the
# "flutter/textinput" channel (setClient, setEditingState, clearClient, ...);
# a key the app does not handle types its character into the text field
# (Home/End, Enter as in GTK). No input method (IME) or compose keys.
# Scale: the device pixel ratio is the surface's preferred buffer scale, else
# the largest scale of the outputs the window is on (integer scales,
# QNX_FLUTTER_SCALE=<n> sets one); a window resized by the compositor gets
# new buffers and window metrics. QNX_FLUTTER_FPS=<s> prints the frame rate,
# QNX_FLUTTER_DEBUG_INPUT=1 logs input and text editing.
# Renderer: --renderer auto|gl|sw (QNX_FLUTTER_RENDERER). auto (the
# default) and sw = the engine's software renderer: with GL read back through
# the CPU, software was the faster of the two on the GPU boards measured, so
# GL is used only when asked for. gl = OpenGL ES (Impeller by default, Skia GL
# with --no-impeller / QNX_FLUTTER_IMPELLER=0) into an offscreen framebuffer,
# read back into the same wl_shm buffers (rows flipped, BGRA when
# GL_EXT_read_format_bgra, else RGBA swapped on the copy). With GLES 3 the
# read-back is asynchronous: the engine draws into two framebuffers in turn
# (it asks for one each frame); after a frame a fence, and a reader thread
# (its own context in the share group) waits for it, reads that framebuffer's
# colour renderbuffer with glReadPixels and copies the frame out while the
# engine draws the next one; frames stay in order and the last frame of an app
# that stops drawing is still shown. (Reading into pixel pack buffers instead
# did not help: Mesa's V3D driver does that read inside glReadPixels.) GLES 2,
# QNX_FLUTTER_GL_READ=sync or a failed fence = one framebuffer read on the
# raster thread. A BGRA read refused as a format turns to RGBA; any other read
# error skips that frame only. A framebuffer that is not complete is made
# again with new renderbuffers; if that fails as well, the app restarts with
# the software renderer (one log line). EGL on Screen's default display, a GLES 3 (else 2)
# context for the raster thread and shared ones for the IO thread and the
# reader, no window surface (surfaceless, else 1x1 pbuffers). libEGL.so.1 and
# libGLESv2.so.1 are dlopen'ed, never linked (no new DT_NEEDED, no new
# RUNTIME_DEPS: they are the OS's), so the same binary starts without GL;
# --renderer gl then ends at once (rc 1) saying why. QNX's libEGL exit()s the
# process when Screen is not running (no /dev/screen/.config): that case is
# caught before any EGL call, and GL is first set up in a forked child so that
# a failing driver cannot end the app (QNX_FLUTTER_GL_PROBE=0 skips that).
# QNX_FLUTTER_GL_SELFTEST=<s>: a known frame drawn with GL goes through the
# same framebuffer, read-back and copy; its pixels are checked in the wl_shm
# buffer and glReadPixels (and the asynchronous read-back) is timed (no
# engine frame: works with any engine). QNX_FLUTTER_GL_FAULT=fbo:<n> or
# fbo-once:<n> breaks the framebuffer from or at frame n (on-target test).
#
#   qnx-flutter-wayland [--size WxH] [--title T] [--app-id ID] [--renderer R]
#     [--impeller|--no-impeller] <bundle dir>
#     (flutter_assets/, libapp.so[, icudtl.dat]); --size sets the starting window size
#
# $PREFIX/libexec/qnx-flutter-wayland/wl-type (files/qnx_wl_type.c) types
# text and keys into the focused window through a virtual keyboard
# (zwp_virtual_keyboard_v1; the protocol file is wlroots' copy, in files/):
# the on-target test uses it.
#
# QNX's loader does not expand $ORIGIN in RPATH/RUNPATH, so the program names
# $PREFIX/lib as its RPATH (DT_RPATH) to find libflutter_engine.so and
# libwayland-client. The loader uses it for the program's own NEEDED only, not
# for those libraries' (libffi of libwayland-client): outside a desktop session
# (whose LD_LIBRARY_PATH has $PREFIX/lib) an app's launcher sets
# LD_LIBRARY_PATH, as flutter-counter does.
VERSION=0.3
DEPS="flutter-engine wayland wayland-protocols libxkbcommon"
RUNTIME_DEPS="flutter-engine wayland libxkbcommon"
BUILDSYS=custom
_wls="$WS/hosttools/bin/wayland-scanner"; [ -x "$_wls" ] || _wls=$(command -v wayland-scanner)
do_fetch() { mkdir -p "$SRCROOT" && cp -a "$RECIPE_DIR/qnx-flutter-wayland/files/." "$SRCROOT/"; }
do_build() {
  local X="$STAGE$PREFIX/share/wayland-protocols/stable/xdg-shell/xdg-shell.xml" V="$S/virtual-keyboard-unstable-v1.xml"
  local L=(-L"$STAGE$PREFIX/lib" -Wl,-rpath-link,"$STAGE$PREFIX/lib" -Wl,--disable-new-dtags -Wl,-rpath,"$PREFIX/lib")
  mkdir -p "$B" && cd "$B" && \
  "$_wls" client-header "$X" xdg-shell-client-protocol.h && \
  "$_wls" private-code "$X" xdg-shell-protocol.c && \
  "$_wls" client-header "$V" virtual-keyboard-unstable-v1-client-protocol.h && \
  "$_wls" private-code "$V" virtual-keyboard-unstable-v1-protocol.c && \
  qcc -V"$QCC_TARGET" -D_QNX_SOURCE -O2 -Wall -I. -I"$S" -I"$STAGE$PREFIX/include" \
      -DICU_DATA_DEFAULT="\"$PREFIX/share/flutter/icudtl.dat\"" \
      -o qnx-flutter-wayland "$S/qnx_flutter_wayland.c" xdg-shell-protocol.c \
      "${L[@]}" -lwayland-client -lxkbcommon -lflutter_engine && \
  qcc -V"$QCC_TARGET" -D_QNX_SOURCE -O2 -Wall -I. -I"$STAGE$PREFIX/include" \
      -o wl-type "$S/qnx_wl_type.c" virtual-keyboard-unstable-v1-protocol.c \
      "${L[@]}" -lwayland-client -lxkbcommon
}
do_install() {
  install -Dm755 "$B/qnx-flutter-wayland" "$STAGE$PREFIX/bin/qnx-flutter-wayland" && \
  install -Dm755 "$B/wl-type" "$STAGE$PREFIX/libexec/qnx-flutter-wayland/wl-type"
}
