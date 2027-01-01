# openjdk25 25.0.2+10

> Headless OpenJDK 25 (javac, java, jar, jshell, keytool) with the QNX port from qnx-ports

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/openjdk/jdk25u/archive/refs/tags/jdk-25.0.2+10.tar.gz |
| SHA-256 | `9b3164cedf78d7a76a59499d7a6833145c7e0269ec7b664bfe5ee03ced2f449e` |
| Build system | custom (see recipe) |
| QNX patches | 5 |
| Build dependencies | [`zlib`](../zlib/) [`libjpeg-turbo`](../libjpeg-turbo/) [`giflib`](../giflib/) [`libpng`](../libpng/) [`lcms2`](../lcms2/) [`freetype`](../freetype/) [`fontconfig`](../fontconfig/) [`cups`](../cups/) [`java-common`](../java-common/) [`java-cacerts`](../java-cacerts/) |
| Run-time dependencies | [`freetype`](../freetype/) [`lcms2`](../lcms2/) [`libiconv`](../libiconv/) [`libjpeg-turbo`](../libjpeg-turbo/) [`zlib`](../zlib/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_openjdk25`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `openjdk25`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`openjdk25`](https://openqnx.github.io/oss/package/x86_64/openjdk25.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/openjdk25.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add openjdk25` (dependencies come along); one version: `apk add openjdk25=<version>` | `apk del openjdk25` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install openjdk25` (dependencies first) | `oss-get remove openjdk25` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-openjdk25 && /usr/local/bin/qnx-port-tests/test_openjdk25    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del openjdk25 qnx-test-openjdk25
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/openjdk25.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/openjdk25.list
rm var/lib/manual/openjdk25.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild openjdk25` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (33 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild zlib libjpeg-turbo giflib libpng lcms2 freetype fontconfig cups java-common java-cacerts
```

<details><summary>Full build chain (33)</summary>

[`avahi`](../avahi/) [`brotli`](../brotli/) [`bzip2`](../bzip2/) [`ca-certificates`](../ca-certificates/) [`cups`](../cups/) [`dbus`](../dbus/) [`expat`](../expat/) [`fontconfig`](../fontconfig/) [`freetype`](../freetype/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`giflib`](../giflib/) [`glib`](../glib/) [`gobject-introspection`](../gobject-introspection/) [`java-cacerts`](../java-cacerts/) [`java-common`](../java-common/) [`lcms2`](../lcms2/) [`libdaemon`](../libdaemon/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libjpeg-turbo`](../libjpeg-turbo/) [`libpng`](../libpng/) [`libunistring`](../libunistring/) [`libxcrypt`](../libxcrypt/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`pcre2`](../pcre2/) [`python3`](../python3/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
URL=https://github.com/openjdk/jdk25u/archive/refs/tags/jdk-25.0.2+10.tar.gz
mkdir -p dist src/openjdk25
curl -fL -o dist/$(basename $URL) $URL
echo "9b3164cedf78d7a76a59499d7a6833145c7e0269ec7b664bfe5ee03ced2f449e  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/openjdk25 --strip-components=1
```

### 3. Apply the QNX patches

5 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/openjdk25 < ports/openjdk25/patches/0001-qnx-initial-support.patch
patch -p1 -d src/openjdk25 < ports/openjdk25/patches/0002-qnx-commit-memory-mprotect.patch
patch -p1 -d src/openjdk25 < ports/openjdk25/patches/0003-headless-jawt.patch
patch -p1 -d src/openjdk25 < ports/openjdk25/patches/0004-qnx-pipe-available.patch
patch -p1 -d src/openjdk25 < ports/openjdk25/patches/0005-qnx-aarch64-cpu-features-from-syspage.patch
```

**[`0001-qnx-initial-support.patch`](patches/0001-qnx-initial-support.patch)** — QNX's own port of OpenJDK 25 (qnx-ports/jdk25u, tag qnx-jdk-25.0.2+10_p1, the openjdk25 package oss.qnx.com ships), its first commit on upstream jdk-25.0.2+10: QNX as a target operating system for the build (autoconf: the *-qnx/*-nto triples as OS 'qnx', gcc and clang as its tool chains, ALSA for sound, $ORIGIN rpaths without new dtags, the CPU macro given a value), HotSpot's os/qnx and os_cpu/qnx_x86 / qnx_aarch64 (memory reservation, threads, signals and stack guards, atomics and stubs, the process and system information QNX offers instead of Linux /proc and sysfs), and the class libraries' QNX sources and changes (java.base: process launching, NIO dispatchers and polling, network interfaces, time zone, file I/O; jdk.attach, jdk.net, jdk.management, java.desktop), with -lsocket, -lepoll and -leventfd where QNX keeps the socket and Linux-compatibility functions outside libc. Left out of the fork's commit: its build-*.sh helper scripts (this recipe configures the build itself), and its change to make/Main.gmk and make/PreInit.gmk, which stops the build from writing make-support/main-targets.gmk -- QNX's native build on QNX supplies that file pre-made because writing it there exceeds QNX's argument-length limit; a cross build on Linux writes it as upstream does.

> qnx: initial support
>
> ---

Touches: `make/autoconf/build-performance.m4`, `make/autoconf/flags-cflags.m4`, `make/autoconf/libraries.m4`, `make/autoconf/platform.m4`, `make/autoconf/toolchain.m4`, `make/common/modules/LauncherCommon.gmk` … · Upstream status: QNX-specific (from qnx-ports)

**[`0002-qnx-commit-memory-mprotect.patch`](patches/0002-qnx-commit-memory-mprotect.patch)** — QNX's own port of OpenJDK 25 (qnx-ports/jdk25u, tag qnx-jdk-25.0.2+10_p1), its second commit ("temp fix for weird bazel crash"): os::pd_commit_memory on QNX commits a reserved range by mprotect() alone, for data as for code, instead of mapping it again with mmap(MAP_FIXED). QNX's kernel backs the range already when HotSpot reserves it, so a second fixed mapping over it is not needed, and QNX found the JVM crashing under Bazel's heavy heap use with it; the change is kept as QNX ships it (the package the qnx-ports bazel6 runs on).

> qnx: temp fix for weird bazel crash
>
> ---

Touches: `src/hotspot/os/qnx/os_qnx.cpp` · Upstream status: QNX-specific (from qnx-ports)

**[`0003-headless-jawt.patch`](patches/0003-headless-jawt.patch)** — Build libjawt with HEADLESS on QNX too, as on Linux, in a headless JDK.

> OpenJDK builds libjawt in a headless JDK too, and defines HEADLESS for it so
> that jawt.c leaves out the AWT drawing-surface calls -- but only when the
> target is Linux. QNX's own port always builds the X11 JDK, so its patches
> never met this: a headless build for QNX compiled jawt.c with the AWT calls
> and the link failed (undefined awt_GetDrawingSurface, awt_Lock ...), since
> only libawt_headless is there to link with. QNX is headless here exactly as
> Linux is, so it gets the same definition.

Touches: `make/modules/java.desktop/lib/AwtLibraries.gmk` · Upstream status: QNX-specific

**[`0004-qnx-pipe-available.patch`](patches/0004-qnx-pipe-available.patch)** — qnx: available() on a pipe, and the output of an exited child process.

> A QNX pipe answers ioctl(FIONREAD) with ENOTTY and lseek() with ESPIPE,
> so FileInputStream.available() on a pipe threw IOException("Invalid seek").
> BufferedInputStream calls available() while reading, so the output of every
> child process (Process.getInputStream(), inputReader()) and a piped System.in
> could not be read: Bazel got empty output from every command it ran, a
> Scanner on piped input failed. The number of bytes that wait in a QNX pipe
> is not known, so handleAvailable() now answers 1 when poll() says the pipe is
> readable, else 0. "Readable" may be the end of the stream, so the loop that
> collects the remaining output of an exited process stops when read() says so.

Touches: `src/java.base/unix/classes/java/lang/ProcessImpl.java`, `src/java.base/unix/native/libjava/io_util_md.c` · Upstream status: Inappropriate [QNX-specific]

**[`0005-qnx-aarch64-cpu-features-from-syspage.patch`](patches/0005-qnx-aarch64-cpu-features-from-syspage.patch)** — QNX aarch64: take the CPU features from the system page, not as granted.

> get_os_cpu_info() came from the macOS port and set AES, PMULL, SHA1 and SHA2
> for every CPU. A Cortex-A72 without the crypto extension (Raspberry Pi 4)
> then died with SIGILL in StubRoutines::sha256_implCompress as soon as Java
> computed a SHA-256 (bazel build, jar signature checks, TLS). The startup code
> records the features in the cpuinfo flags of the system page (ID registers
> cannot be read from EL0 on QNX); the CPU identity comes from the MIDR there.

Touches: `src/hotspot/os_cpu/qnx_aarch64/vm_version_qnx_aarch64.cpp` · Upstream status: Pending

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/openjdk25; B=build/$QNX_ARCH/openjdk25; mkdir -p $B
```

```bash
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
```

```bash
do_build() { env -u MAKEFLAGS make -C "$B" images LOG=info; }
```

```bash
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
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- OpenJDK 25 (the JDK: java, javac, jar, jshell, keytool, jlink ...) on QNX, headless, in /usr/local/lib/jvm/java-25-openjdk (java-common links its programs into /usr/local/bin). Carries QNX's own port: qnx-ports/jdk25u, tag qnx-jdk-25.0.2+10_p1, the openjdk25 25.0.2_p10 package oss.qnx.com ships (qnx-ports/aports extra/openjdk25) -- its two commits on upstream jdk-25.0.2+10 are patches/0001 and 0002, without the parts only its native build on QNX needs; 0003 is added here for the headless build, which QNX's port never made (libjawt gets -DHEADLESS on QNX as on Linux). Options follow that APKBUILD (release HotSpot "server" VM, no debug symbols, no dtrace, no precompiled headers, warnings not errors). Built here as a cross build from Linux (QNX builds on QNX), as the fork's own build-cross.sh does it: SDP gcc for the target, the build machine's gcc for the build tools. OpenJDK is written in Java too: configure needs a boot JDK (24 or 25) for the build machine -- BOOT_JDK, or hosttools/boot-jdk -- and, in a cross build, a "build JDK" of exactly this version for the build machine, which runs jlink and jmod on the target's modules. That one has to come from this source with the QNX patches: jlink takes the target's OS from java.base's ModuleTarget ("qnx-amd64") and looks it up in its own OperatingSystem enum, which only the patched java.base has QNX in (a stock JDK 25 stops with "unknown target platform qnx-amd64"). And configure cannot make it itself the way it does for Linux-to-Linux cross builds: its OS flags are worked out once, for the target, so that build JDK's HotSpot compiled without -DLINUX. So, like the fork's build-host.sh, a native Linux JDK is built from this tree first (headless; the X11 and CUPS headers from staging, which the build machine lacks; a jlinked image, like upstream's), in $BUILD_DIR/host, once per version, and named with --with-build-jdk. Headless (--enable-headless-only): no AWT/X11 window system, so neither the X libraries nor QNX's libsysv-ipc shim (only X11's MIT-SHM uses it); what QNX's -jre package adds over -jre-headless is left out. Sound (javax.sound) uses the SDP's ALSA library; fonts (for headless imaging) freetype and fontconfig; printing the CUPS headers. zlib, the image codecs and colour management (libjpeg-turbo, giflib, libpng, lcms2) from staging, as QNX's package takes them from the system: OpenJDK's bundled copies cannot be used here, since the staging include directory comes first on every compile line and its jpeglib.h then replaced the bundled one in imageioJPEG.c (the bundled libjpeg exports short names, jCreaCompress, the staged header the long ones). QNX's loader resolves no $ORIGIN in an RPATH (QNX's package works around it with a shell wrapper around every program that sets LD_LIBRARY_PATH): here the libraries' and programs' RPATH also names the install directories lib/ and lib/server/ outright, so the programs run as they are. lib/security/cacerts links to java-cacerts' trust store, and jre -> . is the layout java-common expects, both as in QNX's package.
- --with-build-user: configure asks whoami, which has no answer when the build runs under a numeric user id (a container); the name is not used, the version options are all given.
- The trust store (lib/security/cacerts links to java-cacerts' keystore) and the java links in bin (java-common) are files, not libraries: no DT_NEEDED names them, so the package states them.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH openjdk25`.

### 5. What it installs

414 files under `/usr/local`.

The complete list is `stage/<arch>/.manifest/openjdk25` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa openjdk25
ls dists/8.0/*/ | grep '^openjdk25-'
```

This writes `openjdk25-<ver>-r0.tar.gz` (run time), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add openjdk25
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/openjdk25-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/openjdk25-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_openjdk25`](../../tests/src/) links openjdk25 the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-openjdk25`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-openjdk25
/usr/local/bin/qnx-port-tests/test_openjdk25
```

```
== openjdk25 ==
  ok   ...
PASS openjdk25
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_openjdk25` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_openjdk25`](../../tests/src/) -- a program linked against openjdk25 the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`.

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | openjdk25 25.0.2_git-r0 | ❌ FAIL | 2026-12-07 | [log](../../tests/logs/8.0.6/aarch64le/openjdk25-25.0.2_git-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | openjdk25 25.0.2_git-r1 | ✅ PASS | 2026-12-07 | [log](../../tests/logs/8.0.6/aarch64le/openjdk25-25.0.2_git-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | openjdk25 25.0.2_git-r2 | ✅ PASS | 2026-12-11 | [log](../../tests/logs/8.0.6/aarch64le/openjdk25-25.0.2_git-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | openjdk25 25.0.2_git-r3 | ✅ PASS | 2026-12-11 | [log](../../tests/logs/8.0.6/aarch64le/openjdk25-25.0.2_git-r3.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | openjdk25 25.0.2_git-r4 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/openjdk25-25.0.2_git-r4.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | openjdk25 25.0.2_git-r0 | ❌ FAIL | 2026-12-07 | [log](../../tests/logs/8.0.6/x86_64/openjdk25-25.0.2_git-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | openjdk25 25.0.2_git-r1 | ✅ PASS | 2026-12-07 | [log](../../tests/logs/8.0.6/x86_64/openjdk25-25.0.2_git-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | openjdk25 25.0.2_git-r2 | ✅ PASS | 2026-12-10 | [log](../../tests/logs/8.0.6/x86_64/openjdk25-25.0.2_git-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | openjdk25 25.0.2_git-r3 | ✅ PASS | 2026-12-11 | [log](../../tests/logs/8.0.6/x86_64/openjdk25-25.0.2_git-r3.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | openjdk25 25.0.2_git-r4 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/openjdk25-25.0.2_git-r4.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **25.0.2+10**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add openjdk25=<version>`), sources in `ported/openjdk25/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates openjdk25`; port one with `scripts/port-update openjdk25`.

<details><summary>recipe.sh</summary>

```bash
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
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
