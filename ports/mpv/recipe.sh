# mpv: a command-line media player (and libmpv, its client library) on
# FFmpeg, libass and libplacebo -- the usual formats, subtitles, Lua
# scripts and the on-screen controller, a JSON IPC socket.
# Video outputs built:
#   gpu, gpu-next  OpenGL ES through EGL on a Wayland surface (labwc): the
#                  SDP's libEGL with its Wayland platform, as GTK 4 and the
#                  compositor itself use it;
#   wlshm          software rendering into wl_shm buffers -- any Wayland
#                  compositor, no GL (patches/0003: QNX has no
#                  memfd_create(), the buffers come from shm_open(SHM_ANON));
#   sdl            SDL2, whose QNX driver draws on QNX Screen directly, with
#                  or without a compositor running (mpv picks it by itself
#                  when there is no Wayland display);
#   sixel          SIXEL graphics in a terminal (libsixel);
#   null, image, tct, kitty, libmpv (always built).
# Audio outputs: alsa, on the SDP's libasound (an ALSA-compatible API,
# playing through io-snd), plus null and pcm (a WAV file).
VERSION=0.42.0; GIT=https://github.com/mpv-player/mpv.git; REF=v0.42.0
DEPS="ffmpeg libass libplacebo lua5.2 zlib libiconv lcms2 zimg libjpeg-turbo curl
      wayland wayland-protocols libxkbcommon linux-headers-input-codes sdl2
      mujs uchardet rubberband libsixel libbluray libdvdnav libdvdread libcdio libcdio-paranoia"
# The on-screen display, the controller and subtitles without embedded
# fonts are drawn by libass with a font fontconfig finds.
RUNTIME_DEPS="font-dejavu"
BUILDSYS=meson
# What is on, beyond the outputs above:
# - lua=lua5.2: the scripts that come with mpv (on-screen controller, stats,
#   console, auto profiles, ytdl hook) and the user's. mpv takes Lua 5.1,
#   5.2 or LuaJIT; named, so that "auto" cannot pick another one staged.
# - libcurl: mpv's own http/https stream reader. FFmpeg is built here
#   without a TLS library, so this is what plays https:// URLs.
# - iconv (subtitle character sets), zlib, lcms2 (ICC profiles), zimg (the
#   high quality software scaler), jpeg (screenshots), libavdevice (the
#   av:// input, lavfi sources).
# - cplugins (C plugins loaded with dlopen()) stays on "auto": built when
#   the linker takes -rdynamic.
# - javascript: user scripts in JavaScript (*.js) through MuJS, next to Lua.
# - uchardet: the character set of subtitle files without a declared
#   encoding is detected (needs iconv, which is on).
# - rubberband: the "rubberband" audio filter (pitch-correct speed change
#   and pitch shifting of higher quality than the built-in scaletempo2).
# - sixel: the "sixel" video output draws in a terminal that understands
#   SIXEL graphics (next to tct and kitty).
# - libbluray (bd://, bluray://), dvdnav (dvd://, menus through
#   libdvdnav) and dvda (DVD-Audio through libdvdread): discs are read from
#   an image file or a directory tree given with --bluray-device /
#   --dvd-device; encrypted discs are not handled (no libaacs, no
#   libdvdcss).
# - cdda (cdda://): audio CD extraction through libcdio-paranoia. libcdio
#   has no QNX drive driver, so the source is an image (--cdda-device with a
#   CUE/BIN, NRG or TOC file), not a drive.
# What is off, and why:
# - Linux kernel interfaces QNX does not have: drm/gbm/egl-drm (KMS),
#   vaapi, vdpau, dmabuf-wayland (dma-buf hardware frames), dvbin (DVB
#   tuners), oss-audio.
# - sound servers that are not on QNX: pipewire, pulse, jack, sndio;
#   openal and sdl2-audio are left out because alsa already reaches io-snd.
# - x11 and everything on it (xv, gl-x11, egl-x11, the X11 clipboard): the
#   desktop is Wayland; X clients would go through Xwayland for no gain.
# - vulkan: libplacebo is built with its OpenGL renderer only.
#   shaderc/spirv-cross belong to the Direct3D 11 output.
# - libarchive: stream/stream_libarchive.c needs locale_t, newlocale() and
#   uselocale(), which QNX's C library does not have (its <locale.h> has no
#   locale_t; only the C++ library carries one internally).
# - not ported here: vapoursynth, subrandr. libcaca is ported but stays
#   off (tct, kitty and sixel already draw in a terminal).
# - no man page (rst2man is not a build tool here; "mpv --help",
#   "--list-options" and "--h=<pattern>" are the built-in reference), no
#   HTML/PDF manual.
# - build-date=false: no time stamp in the binary (reproducible packages).
# b_asneeded=false: mpv is C and has no need of libgcc_s itself, so with --as-needed the linker
# drops it (the cross file's -shared-libgcc) and then takes the long double helpers that a shared
# library of the link wants (__mulxc3 / __multf3) from libgcc.a, where they are hidden:
# "hidden symbol ... is referenced by DSO".
MESON_ARGS_EXTRA=( -Db_asneeded=false -Dcplayer=true -Dlibmpv=true -Dbuild-date=false -Dtests=false
  -Dlua=lua5.2 -Dlibcurl=enabled -Diconv=enabled -Dzlib=enabled -Dlcms2=enabled
  -Dzimg=enabled -Djpeg=enabled -Dlibavdevice=enabled
  -Dwayland=enabled -Degl=enabled -Degl-wayland=enabled -Dgl=enabled -Dplain-gl=enabled
  -Dsdl2-video=enabled -Dsdl2-audio=disabled -Dsdl2-gamepad=disabled
  -Dalsa=enabled
  -Ddrm=disabled -Dgbm=disabled -Degl-drm=disabled -Ddmabuf-wayland=disabled
  -Dvaapi=disabled -Dvdpau=disabled -Dcuda-hwaccel=disabled -Dcuda-interop=disabled
  -Ddvbin=disabled -Doss-audio=disabled
  -Dpipewire=disabled -Dpulse=disabled -Djack=disabled -Dsndio=disabled -Dopenal=disabled
  -Dx11=disabled -Dxv=disabled -Dgl-x11=disabled -Degl-x11=disabled -Dx11-clipboard=disabled
  -Dvulkan=disabled -Dshaderc=disabled -Dspirv-cross=disabled
  -Djavascript=enabled -Duchardet=enabled -Drubberband=enabled -Dsixel=enabled
  -Dlibbluray=enabled -Ddvdnav=enabled -Ddvda=enabled -Dcdda=enabled
  -Dlibarchive=disabled -Dvapoursynth=disabled -Dsubrandr=disabled -Dcaca=disabled
  -Dmanpage-build=disabled -Dhtml-build=disabled -Dpdf-build=disabled )
# The version string comes from "git describe --dirty", which says
# "v0.42.0-dirty" for a checkout with the QNX patches applied; without a
# .git directory common/meson.build falls back to the release number.
do_patch() { rm -rf "$SRCROOT/.git"; }
# EGL and libasound are SDP libraries without pkg-config files, and mpv asks
# for "egl" and "alsa" by pkg-config: egl.pc from scripts/lib/sdp-pc.sh, and
# an alsa.pc next to it (sdl2.pc also names alsa in Requires.private). The
# version is the one the SDP's <alsa/version.h> states.
source "$WS/scripts/lib/sdp-pc.sh"
do_configure() {
  qnx_sdp_pc || return 1
  local v
  v=$(sed -n 's/^#define[ \t]*SND_LIB_VERSION_STR[ \t]*"\(.*\)".*/\1/p' "${QNX_TARGET_SDP:-$QNX_TARGET}/usr/include/alsa/version.h")
  [ -n "$v" ] || { echo "no SND_LIB_VERSION_STR in the SDP's <alsa/version.h>"; return 1; }
  printf 'Name: alsa\nDescription: QNX SDP libasound (ALSA-compatible API, io-snd)\nVersion: %s\nLibs: -lasound\n' "$v" > "$QNX_SDP_PC_DIR/alsa.pc"
  qnx_meson_setup
}
