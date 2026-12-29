# MKVToolNix: the Matroska tools -- mkvmerge (multiplex video, audio and
# subtitle streams from most containers into MKV/WebM, split, append),
# mkvinfo (show a file's structure), mkvextract (tracks, attachments,
# chapters, tags, cue sheets, timestamps) and mkvpropedit (change
# properties, chapters, tags and attachments in place).
# The command-line tools only: the Qt GUI (mkvtoolnix-gui) is not built.
VERSION=104.0
TARBALL=https://mkvtoolnix.download/sources/mkvtoolnix-104.0.tar.xz
SHA256=8f07b39d6cea1aad029f253e0e6e6a54c0e0f3ba91bfc3b2157915630d48a62b
# libebml, libmatroska: the container; qt6: QtCore is required by the
# command-line tools too (MIME types, regular expressions, date/time);
# boost (headers, filesystem) with gmp (Boost.Multiprecision's backend for
# exact timestamp arithmetic); fmt, pugixml, nlohmann_json, utfcpp (taglib): the
# ported ones instead of the copies in lib/; libogg, libvorbis, flac:
# Ogg/Vorbis/FLAC readers; zlib: compressed tracks; libdvdread: chapters
# from DVDs; gettext: the translated messages (libintl).
DEPS="libebml libmatroska qt6 boost gmp fmt pugixml nlohmann_json taglib zlib libogg libvorbis flac libdvdread gettext"
BUILDSYS=custom
# configure + rake (Ruby), which build inside the source tree: done in a
# copy of it ($B/tree), one per architecture.
# - The compiler is the cross GCC driver rather than qcc/q++: configure
#   reads the compiler type and version from "$CXX --version", which q++
#   answers in its own format (hazard: the driver, not GCC).
# - Qt is found by running qmake6 on a dummy project and reading the
#   flags out of the Makefile it writes: the host Qt's qmake
#   (hosttools/qt6-<version>) with a qt.conf that names the ported Qt 6 for
#   the target, as ports/qdirstat does, wrapped in a script that
#   --with-qmake6 takes.
# - --disable-gui: only QtCore is asked for. --disable-update-check goes
#   with it (the online check is a GUI feature). No precompiled headers
#   (a build-time optimisation that the cross driver gains nothing from).
# - utfcpp (headers) comes with the taglib component, as
#   <utf8cpp/utf8.h>; MKVToolNix includes <utf8.h>.
# - Man pages are built from the DocBook sources with xsltproc (English;
#   the translated ones need po4a, which is not a build tool here).
QT_VER=$(sed -n 's/^VERSION=\([^;]*\).*/\1/p' "$WS/ports/qt6/recipe.sh")
do_configure() {
  local spec; case "$QNX_ARCH" in aarch64le) spec=qnx-aarch64le-qcc ;; x86_64) spec=qnx-x86-64-qcc ;; esac
  cat > "$B/qt.conf" <<Q
[Paths]
Prefix=$STAGE$PREFIX
HostPrefix=$WS/hosttools/qt6-$QT_VER
HostBinaries=bin
HostLibraries=lib
HostLibraryExecutables=libexec
HostData=$STAGE$PREFIX
TargetSpec=$spec
HostSpec=linux-g++
Q
  printf '#!/bin/sh\nexec "%s" -qtconf "%s" "$@"\n' "$WS/hosttools/qt6-$QT_VER/bin/qmake6" "$B/qt.conf" > "$B/qmake6-target" && \
  chmod +x "$B/qmake6-target" || return 1
  rm -rf "$B/tree" && cp -a "$S" "$B/tree" || return 1
  cd "$B/tree" && \
  CC="$QNX_HOST/usr/bin/$QNX_TRIPLE-gcc" CXX="$QNX_HOST/usr/bin/$QNX_TRIPLE-g++" \
  CPPFLAGS="-D_QNX_SOURCE -I$STAGE$PREFIX/include" \
  CFLAGS="-D_QNX_SOURCE ${QNX_PREFIX_MAP_FLAGS:-}" CXXFLAGS="-D_QNX_SOURCE ${QNX_PREFIX_MAP_FLAGS:-}" \
  LDFLAGS="-L$STAGE$PREFIX/lib -Wl,-rpath-link,$STAGE$PREFIX/lib -lsocket" \
  ./configure --host="$QNX_TRIPLE" --build=x86_64-linux-gnu --prefix="$PREFIX" \
    --disable-gui --disable-update-check --disable-precompiled-headers \
    --with-qmake6="$B/qmake6-target" \
    --with-boost="$STAGE$PREFIX" --with-boost-libdir="$STAGE$PREFIX/lib" \
    --with-extra-includes="$STAGE$PREFIX/include/utf8cpp" \
    --with-dvdread --with-gettext
}
# With googletest staged the default target also builds MKVToolNix's own
# unit test programs, and that list names a GUI test the --disable-gui
# build has no rule for ("Don't know how to build task
# 'tests/unit/gui/gui'"). They are not installed and cannot run in a cross
# build: GTEST_TYPE is cleared so that the default target is the programs.
# qmake's link flags (QT_LIBS) carry -Wl,-rpath,<stage>/lib, which would
# put the build directory into every program as DT_RPATH: removed
# (-rpath-link stays).
do_build() {
  cd "$B/tree" && sed -i -e 's/^GTEST_TYPE = .*/GTEST_TYPE =/' \
                         -e 's| -Wl,-rpath,[^ ]*||g; s|= -Wl,-rpath,[^ ]* |= |' build-config && \
  rake V=1 -j"$(nproc)"
}
do_install() { cd "$B/tree" && rake V=1 DESTDIR="$STAGE" install; }
