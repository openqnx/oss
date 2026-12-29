VERSION=3.0.24; GIT=https://code.videolan.org/videolan/vlc.git; REF=3.0.24
# VLC 3.0.24 with qnx-ports' QNX support (patches/: a Screen + EGL/GLES2 video
# output, QNX fixes in the core and modules, and QNX recipes in VLC's contrib
# system). Built the way the fork's qnx/ makefiles do it:
#   1. ./bootstrap; fetch every contrib tarball (VLC's contrib system checks
#      each one against its own SHA512 list);
#   2. build protoc natively from the contrib protobuf (the cross build of the
#      protobuf contrib needs a matching protoc);
#   3. build the contribs for the target, then VLC against them.
# Audio output: the ALSA module, on the SDP's libasound (an ALSA-compatible
# API, playing through io-snd); patches/0066 defines the IEC958 rate codes
# its headers lack. There is no alsa.pc and pkg-config is confined to the
# contrib tree, so configure gets ALSA_CFLAGS/ALSA_LIBS directly. Pulse,
# sndio and JACK do not exist on QNX.
# The Qt GUI is left out (it needs a Qt 5 contrib build): libvlc, the plugins
# and the command-line player (cvlc) are built.
# Beyond its contribs, VLC links these components' shared libraries (found on
# the toolchain's default library path), so its package depends on them.
# Two modules are built against ported components instead of contribs:
# - libbluray: the Blu-ray access module (bluray://; an image file or a
#   directory tree, unencrypted). The contrib copy is switched off for QNX
#   (patches/0014);
# - fluidsynth: the MIDI decoder (needs a SoundFont: --soundfont <file>).
# Like ALSA they are not in the contrib tree, so configure gets their
# CFLAGS/LIBS directly.
DEPS="bzip2 libiconv lz4 openssl xz zstd libbluray fluidsynth"
BUILDSYS=custom
_vlc_host() { echo "$QNX_TRIPLE"; }
do_patch() {
  cd "$SRCROOT" && ./bootstrap || return 1
  local h="$SRCROOT/qnx-host"; mkdir -p "$h/contrib"
  # VLC's contrib Makefile installs into $(PREFIX) when the environment sets
  # it ("PREFIX ?= ..."), and env.sh exports PREFIX=/usr/local for this tree's
  # own installs: the contribs then went to the build host's /usr/local
  # ("mkdir: cannot create directory /usr/local/share/aclocal"). Unset it.
  ( cd "$h/contrib" && "$SRCROOT/contrib/bootstrap" && env -u PREFIX make fetch-all ) || return 1
  # host protoc from the contrib protobuf (built with CMake since 3.0.22): the
  # contrib comments out libprotoc/protoc in cmake/CMakeLists.txt; put them
  # back and build only the protoc target for the build machine
  ( cd "$h/contrib" && env -u PREFIX make protobuf && cd protobuf && \
    sed -i -e 's,#include(libprotoc,include(libprotoc,' -e 's,#include(protoc,include(protoc,' cmake/CMakeLists.txt && \
    cmake -S cmake -B host-build -Dprotobuf_BUILD_TESTS=OFF -Dprotobuf_WITH_ZLIB=OFF \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DCMAKE_BUILD_TYPE=Release && \
    cmake --build host-build --target protoc -j"$(nproc)" && cp host-build/protoc "$h/protoc" ) || return 1
}
# The contribs find each other through the pkg-config paths VLC's contrib
# Makefile sets; env.sh's PKG_CONFIG_* (this tree's staging) must not apply --
# its sysroot was prefixed to the contribs' own paths ("libopenjp2 >= 2.1.0
# not found" for FFmpeg).
# SDL 1.2 and SDL_image are left out: they only serve the SDL image decoder
# module, and SDL_image's configure found no SDL.h for the contrib SDL 1.2.
# The contribs get -D_QNX_SOURCE through CFLAGS/CXXFLAGS (their Meson cross
# file and configure scripts take them from there): without it QNX's headers
# hide POSIX interfaces such as clock_gettime, and dav1d's configure stopped.
# The make that runs first in PATH may be the SDP's 4.4, which hands its
# children a "fifo:" jobserver; contribs built with CMake run gmake, which can
# be the build machine's 4.3 and stops on it ("invalid --jobserver-auth
# string"). The pipe style is understood by both.
_vlc_jobserver() { make --help 2>/dev/null | grep -q -- '--jobserver-style' && echo --jobserver-style=pipe; }
do_configure() {
  local h="$SRCROOT/qnx-host"
  mkdir -p "$B/contrib" && ( cd "$B/contrib" && \
    "$S/contrib/bootstrap" --host="$(_vlc_host)" --disable-qt --disable-qtsvg --disable-xcb --disable-sdl --disable-SDL_image && \
    env -u PREFIX -u PKG_CONFIG_SYSROOT_DIR -u PKG_CONFIG_LIBDIR -u PKG_CONFIG_PATH \
      PROTOC="$h/protoc" CC="qcc -V$QCC_TARGET" CXX="q++ -V${QCC_TARGET}_cxx" \
      CFLAGS="-O2 -D_QNX_SOURCE" CXXFLAGS="-O2 -D_QNX_SOURCE" make -j"$(nproc)" $(_vlc_jobserver) ) || return 1
  # VLC itself, like its contribs, takes its libraries from the contrib tree
  # (--with-contrib sets the pkg-config path); env.sh's PKG_CONFIG_* must not
  # apply here either, or the plugins lose their include paths (mpeg2.h) --
  # and pkg-config must still be confined to the contrib tree, or it answers
  # from the build machine (libpulse.pc, sndio).
  mkdir -p "$B/build" && cd "$B/build" && \
  env -u PKG_CONFIG_SYSROOT_DIR -u PKG_CONFIG_PATH PKG_CONFIG_LIBDIR="$B/$(_vlc_host)/lib/pkgconfig" \
  CFLAGS="-D_QNX_SOURCE -O2" CXXFLAGS="-D_QNX_SOURCE -O2" CC="qcc -V$QCC_TARGET" CXX="q++ -V${QCC_TARGET}_cxx" \
  EGL_CFLAGS="-DDUMMY_EGL_CFLAG" EGL_LIBS="-lEGL -lscreen" \
  GLES2_CFLAGS="-DDUMMY_GLES2_CFLAG" GLES2_LIBS="-lEGL -lGLESv2 -lscreen" PROTOC="$h/protoc" \
  ALSA_CFLAGS=" " ALSA_LIBS="-lasound" \
  BLURAY_CFLAGS="-I$STAGE$PREFIX/include" BLURAY_LIBS="-L$STAGE$PREFIX/lib -lbluray" \
  FLUIDSYNTH_CFLAGS="-I$STAGE$PREFIX/include" FLUIDSYNTH_LIBS="-L$STAGE$PREFIX/lib -lfluidsynth" \
  "$S/configure" --host="$(_vlc_host)" --build=x86_64-linux-gnu --prefix="$PREFIX" \
    --with-contrib="$B/contrib/../$(_vlc_host)" --disable-a52 --disable-xcb --disable-sdl-image --enable-gles2 \
    --disable-qt --disable-skins2 --disable-lua --disable-vdpau \
    --enable-alsa --disable-pulse --disable-sndio --disable-jack --enable-run-as-root \
    --enable-bluray --enable-fluidsynth
}
# --enable-run-as-root: QNX targets usually run everything as root, and vlc
# otherwise stops with "VLC is not supposed to be run as root".
# Video on QNX Screen: egl_qnx + gles2 draw into a window from qnx_window
# (patches/0061), the Screen window provider for the command-line player.
do_build() { env -u PKG_CONFIG_SYSROOT_DIR -u PKG_CONFIG_PATH PKG_CONFIG_LIBDIR="$B/$(_vlc_host)/lib/pkgconfig" make -C "$B/build" -j"$(nproc)" $(_vlc_jobserver); }
# vlc-plugin.pc carries -L for the contrib tree in the build directory (where
# libintl/libiconv were found): meaningless on any other machine, and
# scripts/check-artifacts rejects build paths in installed metadata.
# vlc.desktop starts "vlc", which looks for a graphical interface module; none
# is built (the Qt interface needs Qt 5, skins2 needs X11), so from a menu or
# a file manager it only printed "no suitable interface module" and exited.
# Start cvlc there instead: it plays the file in a Screen window.
do_install() { make -C "$B/build" DESTDIR="$STAGE" install && \
  sed -i "s|-L$B/$(_vlc_host)/lib *||g" "$STAGE$PREFIX/lib/pkgconfig/vlc-plugin.pc" && \
  sed -i -E 's#^(Exec|TryExec)=(.*/)?vlc( |$)#\1=\2cvlc\3#' "$STAGE$PREFIX/share/applications/vlc.desktop"; }
