# OpenJDK 25 (the JDK: java, javac, jar, jshell, keytool, jlink ...) on QNX,
# headless, in /usr/local/lib/jvm/java-25-openjdk (java-common links its
# programs into /usr/local/bin). Carries QNX's own port: qnx-ports/jdk25u, tag
# qnx-jdk-25.0.2+10_p1, the openjdk25 25.0.2_p10 package oss.qnx.com ships
# (qnx-ports/aports extra/openjdk25) -- its two commits on upstream
# jdk-25.0.2+10 are patches/0001 and 0002, without the parts only its native
# build on QNX needs; 0003 is added here for the headless build, which QNX's
# port never made (libjawt gets -DHEADLESS on QNX as on Linux). Options follow that APKBUILD (release HotSpot "server"
# VM, no debug symbols, no dtrace, no precompiled headers, warnings not errors).
#
# Built here as a cross build from Linux (QNX builds on QNX), as the fork's own
# build-cross.sh does it: SDP gcc for the target, the build machine's gcc for
# the build tools. OpenJDK is written in Java too: configure needs a boot JDK
# (24 or 25) for the build machine -- BOOT_JDK, or hosttools/boot-jdk -- and,
# in a cross build, a "build JDK" of exactly this version for the build
# machine, which runs jlink and jmod on the target's modules. That one has to
# come from this source with the QNX patches: jlink takes the target's OS from
# java.base's ModuleTarget ("qnx-amd64") and looks it up in its own
# OperatingSystem enum, which only the patched java.base has QNX in (a stock
# JDK 25 stops with "unknown target platform qnx-amd64"). And configure cannot
# make it itself the way it does for Linux-to-Linux cross builds: its OS flags
# are worked out once, for the target, so that build JDK's HotSpot compiled
# without -DLINUX. So, like the fork's build-host.sh, a native Linux JDK is
# built from this tree first (headless; the X11 and CUPS headers from staging,
# which the build machine lacks; a jlinked image, like upstream's), in
# $BUILD_DIR/host, once per version, and named with --with-build-jdk.
#
# Headless (--enable-headless-only): no AWT/X11 window system, so neither the
# X libraries nor QNX's libsysv-ipc shim (only X11's MIT-SHM uses it); what
# QNX's -jre package adds over -jre-headless is left out. Sound (javax.sound)
# uses the SDP's ALSA library; fonts (for headless imaging) freetype and
# fontconfig; printing the CUPS headers. zlib, the image codecs and colour
# management (libjpeg-turbo, giflib, libpng, lcms2) from staging, as QNX's
# package takes them from the system: OpenJDK's bundled copies cannot be used
# here, since the staging include directory comes first on every compile line
# and its jpeglib.h then replaced the bundled one in imageioJPEG.c (the bundled
# libjpeg exports short names, jCreaCompress, the staged header the long ones).
#
# QNX's loader resolves no $ORIGIN in an RPATH (QNX's package works around it
# with a shell wrapper around every program that sets LD_LIBRARY_PATH): here
# the libraries' and programs' RPATH also names the install directories
# lib/ and lib/server/ outright, so the programs run as they are.
# lib/security/cacerts links to java-cacerts' trust store, and jre -> . is the
# layout java-common expects, both as in QNX's package.
VERSION=25.0.2+10
# --with-build-user: configure asks whoami, which has no answer when the build runs under a
# numeric user id (a container); the name is not used, the version options are all given.
TARBALL=https://github.com/openjdk/jdk25u/archive/refs/tags/jdk-25.0.2+10.tar.gz
SHA256=9b3164cedf78d7a76a59499d7a6833145c7e0269ec7b664bfe5ee03ced2f449e
DEPS="zlib libjpeg-turbo giflib libpng lcms2 freetype fontconfig cups java-common java-cacerts"
# The trust store (lib/security/cacerts links to java-cacerts' keystore) and
# the java links in bin (java-common) are files, not libraries: no DT_NEEDED
# names them, so the package states them.
RUNTIME_DEPS="java-common java-cacerts"
BUILDSYS=custom
JH=$PREFIX/lib/jvm/java-25-openjdk
do_configure() {
  local boot="${BOOT_JDK:-$WS/hosttools/boot-jdk}"
  [ -x "$boot/bin/javac" ] || { echo "no boot JDK (24 or 25) for the build machine in $boot: see the recipe header"; return 1; }
  local triple=$([ "$QNX_CPU" = aarch64 ] && echo aarch64-unknown-qnx || echo x86_64-pc-qnx)
  local inc="$STAGE_SYSROOT$PREFIX/include" lib="$STAGE_SYSROOT$PREFIX/lib"
  local H="$BUILD_DIR/host/openjdk25-$VERSION"
  if [ ! -x "$H/images/jdk/bin/jlink" ]; then
    # Without the target's environment: configure takes SYSROOT (env.sh: the
    # SDP) as its sysroot. The X11 headers (OpenJDK wants them even headless,
    # for libawt) and the CUPS headers, which the build machine lacks, from
    # staging: both are the same for every architecture. Only those two, not
    # all of staging's include. A tree configured before is built on.
    if [ ! -f "$H/spec.gmk" ]; then
      rm -rf "$H" && mkdir -p "$H/inc" && ln -s "$inc/X11" "$inc/cups" "$H/inc/" && (cd "$H" && \
        env -u CC -u CXX -u CPP -u AR -u CFLAGS -u CXXFLAGS -u LDFLAGS -u CPPFLAGS \
        -u PKG_CONFIG -u PKG_CONFIG_LIBDIR -u PKG_CONFIG_SYSROOT_DIR -u PKG_CONFIG_PATH -u SYSROOT \
        bash "$S/configure" --with-boot-jdk="$boot" --enable-headless-only --with-cups-include="$H/inc" --x-includes="$H/inc" \
          --with-jvm-variants=server --with-debug-level=release --with-native-debug-symbols=none \
          --disable-warnings-as-errors --disable-precompiled-headers --enable-dtrace=no \
          --with-jtreg=no --with-gtest=no --with-build-user=openqnx --with-version-pre= --with-version-opt= --with-version-build=10 \
          --with-jobs="${JOBS:-4}") || { rm -f "$H/spec.gmk"; return 1; }   # a failed configure is not built on
    fi
    # A jlinked image, as upstream's own build JDK: the cross build runs it with
    # CDS to make the class list, which an exploded JDK cannot do.
    # Without MAKEFLAGS: when the SDP environment sets it (-I<SDP include>), OpenJDK's
    # top Makefile takes it for a recursive call and does nothing ("Nothing to be done").
    # CONF_CHECK=auto: a tree configured before a fresh checkout of the source is older than
    # the source ("The configuration is not up to date"); make then runs configure again itself.
    env -u SYSROOT -u MAKEFLAGS make -C "$H" jdk-image LOG=info CONF_CHECK=auto || return 1
  fi
  mkdir -p "$B" && cd "$B" || return 1
  # configure takes the target compilers from CC/CXX and the build machine's
  # from BUILD_CC/BUILD_CXX; target flags only through --with-extra-*.
  env -u CFLAGS -u CXXFLAGS -u LDFLAGS -u CPPFLAGS \
    CC="$QNX_HOST/usr/bin/nto$QNX_CPU-gcc" CXX="$QNX_HOST/usr/bin/nto$QNX_CPU-g++" \
    CPP="$QNX_HOST/usr/bin/nto$QNX_CPU-cpp" \
    AR="$QNX_HOST/usr/bin/nto$QNX_CPU-ar" NM="$QNX_HOST/usr/bin/nto$QNX_CPU-nm" \
    OBJCOPY="$QNX_HOST/usr/bin/nto$QNX_CPU-objcopy" STRIP="$QNX_HOST/usr/bin/nto$QNX_CPU-strip" \
    BUILD_CC=gcc BUILD_CXX=g++ BUILD_AR=ar BUILD_NM=nm BUILD_OBJCOPY=objcopy BUILD_STRIP=strip \
    bash "$S/configure" \
      --openjdk-target="$triple" \
      --with-boot-jdk="$boot" --with-build-jdk="$H/images/jdk" \
      --with-sysroot="$QNX_TARGET" \
      --with-toolchain-type=gcc \
      --with-extra-cflags="-D_QNX_SOURCE -D_LARGEFILE64_SOURCE -I$inc" \
      --with-extra-cxxflags="-D_QNX_SOURCE -D_LARGEFILE64_SOURCE -I$inc" \
      --with-extra-ldflags="-L$lib -Wl,-rpath-link,$lib -Wl,-rpath,$JH/lib:$JH/lib/server -lsocket" \
      --enable-headless-only \
      --with-zlib=system \
      --with-libjpeg=system --with-giflib=system --with-libpng=system --with-lcms=system \
      --with-freetype=system --with-freetype-include="$inc/freetype2" --with-freetype-lib="$lib" \
      --with-fontconfig-include="$inc" \
      --with-cups-include="$inc" \
      --with-alsa-include="$QNX_TARGET/usr/include" --with-alsa-lib="$QNX_TARGET/$QNX_CPU/lib" \
      --with-jvm-variants=server \
      --with-debug-level=release \
      --with-native-debug-symbols=none \
      --disable-warnings-as-errors \
      --disable-precompiled-headers \
      --enable-dtrace=no \
      --with-jtreg=no --with-gtest=no \
      --with-build-user=openqnx --with-version-pre= --with-version-opt= --with-version-build=10 \
      --with-jobs="${JOBS:-4}"
}
do_build() { env -u MAKEFLAGS make -C "$B" images LOG=info; }
do_install() {
  local img; img=$(ls -d "$B"/images/jdk 2>/dev/null) || { echo "no images/jdk in $B"; return 1; }
  install -d "$STAGE$JH" && cp -a "$img"/. "$STAGE$JH"/ || return 1
  # The demos are not installed: the pictures of SwingSet2 say "Unauthorized
  # reproduction is prohibited".
  rm -rf "$STAGE$JH/demo" || return 1
  rm -f "$STAGE$JH/lib/security/cacerts" && \
  ln -sfn "$PREFIX/etc/ssl/certs/java/cacerts" "$STAGE$JH/lib/security/cacerts" && \
  ln -sfn . "$STAGE$JH/jre"
}
