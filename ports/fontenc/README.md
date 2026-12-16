# fontenc 1.1.8

> X.Org font encoding library

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://gitlab.freedesktop.org/xorg/lib/libfontenc.git (tag `libfontenc-1.1.8`) |
| Build system | GNU Autotools |
| QNX patches | 1 |
| Build dependencies | [`xorgproto`](../xorgproto/) [`zlib`](../zlib/) |
| Run-time dependencies | [`zlib`](../zlib/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_fontenc`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `fontenc` (programs, shared libraries, run-time data) and `fontenc-dev` (headers, pkg-config/CMake files, static libraries; needs `fontenc`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`fontenc`](https://openqnx.github.io/oss/package/x86_64/fontenc.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/fontenc.html)) · [`fontenc-dev`](https://openqnx.github.io/oss/package/x86_64/fontenc-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/fontenc-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add fontenc` (dependencies come along); one version: `apk add fontenc=<version>` | `apk del fontenc` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install fontenc` (dependencies first) | `oss-get remove fontenc` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`fontenc-dev` the same way, by its own name (`apk add fontenc-dev`, `oss-get install fontenc-dev`, by hand with its own file and list `fontenc-dev.list`); remove it before `fontenc`, which it needs.

```sh
# on the QNX target, as root
apk add fontenc fontenc-dev
apk add qnx-test-fontenc && /usr/local/bin/qnx-port-tests/test_fontenc    # its on-target test, from tests-8.0.6-<arch>
apk del fontenc fontenc-dev qnx-test-fontenc
```

By hand (B-2), from the release `packages-8.0.6-<arch>`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/fontenc.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/fontenc.list
rm var/lib/manual/fontenc.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild fontenc` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (2 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild xorgproto zlib
```

### 2. Get the upstream source

```bash
git clone --depth 1 -b libfontenc-1.1.8 --recurse-submodules --shallow-submodules \
    https://gitlab.freedesktop.org/xorg/lib/libfontenc.git src/fontenc
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/fontenc < ports/fontenc/patches/0001-fix-FontMapReverseFree.patch
```

**[`0001-fix-FontMapReverseFree.patch`](patches/0001-fix-FontMapReverseFree.patch)** — Fix FontMapReverseFree(): free the reverse map, not the record as a map.

> FontMapReverse() returns a malloc'd FontMapReverseRec whose ->data is the
> segment table. FontMapReverseFree() cast the record itself to the segment
> table, so it called free() on the record's function pointer and on
> whatever followed it: every caller crashed (QNX's allocator aborts). Free
> the segments and the table through ->data, then the record.

Touches: `src/fontenc.c` · Upstream status: Pending

### 4. Configure, build and install into the staging tree

```bash
# A git checkout has no ./configure yet
( cd src/fontenc && if [ -f autogen.sh ]; then NOCONFIGURE=1 ./autogen.sh; else autoreconf -fi; fi )
mkdir -p build/$QNX_ARCH/fontenc && cd build/$QNX_ARCH/fontenc
CC="qcc -V$QCC_TARGET -D_QNX_SOURCE" CXX="q++ -V${QCC_TARGET}_cxx -D_QNX_SOURCE" \
CPP="$QNX_HOST/usr/bin/$QNX_TRIPLE-gcc -E" \
CPPFLAGS="-D_QNX_SOURCE -I$STAGE/usr/local/include -I$QNX_TARGET/usr/include" \
CFLAGS="$CPPFLAGS" CXXFLAGS="$CPPFLAGS" \
LDFLAGS="-L$STAGE/usr/local/lib -Wl,-rpath-link,$STAGE/usr/local/lib \
         -lsocket -lm -leventfd -lepoll -lsignalfd -ltimerfd -lfsnotify" \
$OLDPWD/src/fontenc/configure --host=$QNX_TRIPLE --prefix=/usr/local \
    --enable-shared \
    --disable-static \
    --with-fontrootdir="$PREFIX/share/fonts/X11"
make -j$(nproc)
make DESTDIR=$STAGE install
cd -
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- XORG_FONTROOTDIR asks pkg-config for fontutil's fontrootdir, and the cross pkg-config prefixes variables with the sysroot: the build machine's stage/<arch>/... path was compiled in as the encodings directory, so FontEncFind() found nothing on a target. Give the target path.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH fontenc`.

### 5. What it installs

4 files under `/usr/local`: 2 shared-library entries, 1 headers.

```
/usr/local/lib/libfontenc.so
/usr/local/lib/libfontenc.so.1
```

The complete list is `stage/<arch>/.manifest/fontenc` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa fontenc
ls dists/8.0/*/ | grep '^fontenc-'
```

This writes `fontenc-<ver>-r0.tar.gz` (run time) and `fontenc-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add fontenc
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/fontenc-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/fontenc-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_fontenc`](../../tests/src/) links fontenc the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-fontenc`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-fontenc
/usr/local/bin/qnx-port-tests/test_fontenc
```

```
== fontenc ==
  ok   ...
PASS fontenc
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_fontenc` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_fontenc`](../../tests/src/) -- a program linked against fontenc the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - encoding name from an XLFD
   - FONT_ENCODINGS_DIRECTORY honoured
   - built-in iso8859-2 Unicode map
   - iso8859-2: 0x41 -> U+0041
   - iso8859-2: 0xA1 -> U+0104, 0xB9 -> U+0161
   - reverse map: U+0158 -> 0xD8
   - koi8-r: 0xC1 -> U+0430, 0xFF -> U+042A
   - iso8859-15: 0xA4 -> euro sign
   - FontEncFind: iso8859-5 is a 256-entry single-byte encoding
   - FontEncIdentify reads name and alias from an encoding file
   - own encoding loaded via encodings.dir and recodes

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | fontenc 1.1.8-r0 | ✅ PASS | 2026-10-31 | [log](../../tests/logs/aarch64le/fontenc-1.1.8-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | fontenc 1.1.8-r2 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/fontenc-1.1.8-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | fontenc 1.1.8-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/aarch64le/fontenc-1.1.8-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | fontenc 1.1.8-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/aarch64le/fontenc-1.1.8-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | fontenc 1.1.8-r2 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/fontenc-1.1.8-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | fontenc 1.1.8-r0 | ✅ PASS | 2026-10-31 | [log](../../tests/logs/x86_64/fontenc-1.1.8-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | fontenc 1.1.8-r2 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/fontenc-1.1.8-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | fontenc 1.1.8-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/fontenc-1.1.8-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | fontenc 1.1.8-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/fontenc-1.1.8-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | fontenc 1.1.8-r2 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/fontenc-1.1.8-r2.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.1.8**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add fontenc=<version>`), sources in `ported/fontenc/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates fontenc`; port one with `scripts/port-update fontenc`.

<details><summary>recipe.sh</summary>

```bash
VERSION=1.1.8; GIT=https://gitlab.freedesktop.org/xorg/lib/libfontenc.git; REF=libfontenc-1.1.8
DEPS="xorgproto zlib"
BUILDSYS=autotools
# XORG_FONTROOTDIR asks pkg-config for fontutil's fontrootdir, and the
# cross pkg-config prefixes variables with the sysroot: the build machine's
# stage/<arch>/... path was compiled in as the encodings directory, so
# FontEncFind() found nothing on a target. Give the target path.
CONF_ARGS_EXTRA=( --enable-shared --disable-static --with-fontrootdir="$PREFIX/share/fonts/X11" )
do_patch() { cd "$SRCROOT" && autoreconf -fi; }
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
