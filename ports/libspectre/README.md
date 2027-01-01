# libspectre 0.2.12

> PostScript rendering library on top of Ghostscript (evince's PostScript backend)

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://libspectre.freedesktop.org/releases/libspectre-0.2.12.tar.gz |
| SHA-256 | `55a7517cd3572bd2565df0cf450944a04d5273b279ebb369a895391957f0f960` |
| Build system | GNU Autotools |
| QNX patches | 0 |
| Build dependencies | [`ghostscript`](../ghostscript/) |
| Run-time dependencies | [`ghostscript`](../ghostscript/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_libspectre`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `libspectre` (programs, shared libraries, run-time data) and `libspectre-dev` (headers, pkg-config/CMake files, static libraries; needs `libspectre`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`libspectre`](https://openqnx.github.io/oss/package/x86_64/libspectre.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libspectre.html)) · [`libspectre-dev`](https://openqnx.github.io/oss/package/x86_64/libspectre-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libspectre-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add libspectre` (dependencies come along); one version: `apk add libspectre=<version>` | `apk del libspectre` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install libspectre` (dependencies first) | `oss-get remove libspectre` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`libspectre-dev` the same way, by its own name (`apk add libspectre-dev`, `oss-get install libspectre-dev`, by hand with its own file and list `libspectre-dev.list`); remove it before `libspectre`, which it needs.

```sh
# on the QNX target, as root
apk add libspectre libspectre-dev
apk add qnx-test-libspectre && /usr/local/bin/qnx-port-tests/test_libspectre    # its on-target test, from tests-8.0.6-<arch>-l
apk del libspectre libspectre-dev qnx-test-libspectre
```

By hand (B-2), from the release `packages-8.0.6-<arch>-l`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-l/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/libspectre.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/libspectre.list
rm var/lib/manual/libspectre.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild libspectre` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (35 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild ghostscript
```

<details><summary>Full build chain (35)</summary>

[`avahi`](../avahi/) [`brotli`](../brotli/) [`bzip2`](../bzip2/) [`cups`](../cups/) [`dbus`](../dbus/) [`expat`](../expat/) [`fontconfig`](../fontconfig/) [`freetype`](../freetype/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`ghostscript`](../ghostscript/) [`giflib`](../giflib/) [`glib`](../glib/) [`gobject-introspection`](../gobject-introspection/) [`lcms2`](../lcms2/) [`libdaemon`](../libdaemon/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libjpeg-turbo`](../libjpeg-turbo/) [`libpaper`](../libpaper/) [`libpng`](../libpng/) [`libtiff`](../libtiff/) [`libunistring`](../libunistring/) [`libwebp`](../libwebp/) [`libxcrypt`](../libxcrypt/) [`ncurses`](../ncurses/) [`openjpeg`](../openjpeg/) [`openssl`](../openssl/) [`pcre2`](../pcre2/) [`python3`](../python3/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
URL=https://libspectre.freedesktop.org/releases/libspectre-0.2.12.tar.gz
mkdir -p dist src/libspectre
curl -fL -o dist/$(basename $URL) $URL
echo "55a7517cd3572bd2565df0cf450944a04d5273b279ebb369a895391957f0f960  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/libspectre --strip-components=1
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

```bash
mkdir -p build/$QNX_ARCH/libspectre && cd build/$QNX_ARCH/libspectre
CC="qcc -V$QCC_TARGET -D_QNX_SOURCE" CXX="q++ -V${QCC_TARGET}_cxx -D_QNX_SOURCE" \
CPP="$QNX_HOST/usr/bin/$QNX_TRIPLE-gcc -E" \
CPPFLAGS="-D_QNX_SOURCE -I$STAGE/usr/local/include -I$QNX_TARGET/usr/include" \
CFLAGS="$CPPFLAGS" CXXFLAGS="$CPPFLAGS" \
LDFLAGS="-L$STAGE/usr/local/lib -Wl,-rpath-link,$STAGE/usr/local/lib \
         -lsocket -lm -leventfd -lepoll -lsignalfd -ltimerfd -lfsnotify" \
$OLDPWD/src/libspectre/configure --host=$QNX_TRIPLE --prefix=/usr/local \
    --disable-static \
    --enable-shared \
    --disable-test
make -j$(nproc)
make DESTDIR=$STAGE install
cd -
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- libspectre: a small library for rendering PostScript documents through Ghostscript's libgs -- page count, sizes, orientation, document metadata (DSC comments) and pages rendered to RGB at any scale. Evince's PostScript backend (ports/evince) uses it.
- configure's libgs version check runs a program: in a cross build it assumes the version is good (ports/ghostscript is 10.x, it needs >= 9.53). No test programs, no API documentation (doxygen).
- The library's headers include <libspectre/spectre-macros.h>, found only through the source tree's top directory, which the build adds only when it builds inside the source tree: the build directory here is separate.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH libspectre`.

### 5. What it installs

11 files under `/usr/local`: 2 shared-library entries, 8 headers.

```
/usr/local/lib/libspectre.so
/usr/local/lib/libspectre.so.2
```

The complete list is `stage/<arch>/.manifest/libspectre` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa libspectre
ls dists/8.0/*/ | grep '^libspectre-'
```

This writes `libspectre-<ver>-r0.tar.gz` (run time) and `libspectre-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add libspectre
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/libspectre-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/libspectre-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_libspectre`](../../tests/src/) links libspectre the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-libspectre`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-l`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-libspectre
/usr/local/bin/qnx-port-tests/test_libspectre
```

```
== libspectre ==
  ok   ...
PASS libspectre
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_libspectre` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_libspectre`](../../tests/src/) -- a program linked against libspectre the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - temporary directory
   - page labels \"1\" and \"2\"
   - page 1 rendered
   - page 2 rendered
   - save_to_pdf: a PDF file

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libspectre 0.2.12-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/aarch64le/libspectre-0.2.12-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libspectre 0.2.12-r1 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/libspectre-0.2.12-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libspectre 0.2.12-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/x86_64/libspectre-0.2.12-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libspectre 0.2.12-r1 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/libspectre-0.2.12-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **0.2.12**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add libspectre=<version>`), sources in `ported/libspectre/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates libspectre`; port one with `scripts/port-update libspectre`.

<details><summary>recipe.sh</summary>

```bash
# libspectre: a small library for rendering PostScript documents through
# Ghostscript's libgs -- page count, sizes, orientation, document metadata
# (DSC comments) and pages rendered to RGB at any scale. Evince's PostScript
# backend (ports/evince) uses it.
VERSION=0.2.12
TARBALL=https://libspectre.freedesktop.org/releases/libspectre-0.2.12.tar.gz
SHA256=55a7517cd3572bd2565df0cf450944a04d5273b279ebb369a895391957f0f960
DEPS="ghostscript"
BUILDSYS=autotools
# configure's libgs version check runs a program: in a cross build it
# assumes the version is good (ports/ghostscript is 10.x, it needs >= 9.53).
# No test programs, no API documentation (doxygen).
CONF_ARGS_EXTRA=( --disable-static --enable-shared --disable-test )
# The library's headers include <libspectre/spectre-macros.h>, found only
# through the source tree's top directory, which the build adds only when
# it builds inside the source tree: the build directory here is separate.
CFLAGS_APPEND="-I$SRC_DIR/libspectre"
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
