# libdvdread 7.1.2

> libdvdread: reading DVD-Video disc structures (IFO, VOB, UDF) from discs, images and directories

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://code.videolan.org/videolan/libdvdread.git (tag `7.1.2`) |
| Build system | Meson |
| QNX patches | 1 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_libdvdread`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `libdvdread` (programs, shared libraries, run-time data) and `libdvdread-dev` (headers, pkg-config/CMake files, static libraries; needs `libdvdread`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`libdvdread`](https://openqnx.github.io/oss/package/x86_64/libdvdread.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libdvdread.html)) · [`libdvdread-dev`](https://openqnx.github.io/oss/package/x86_64/libdvdread-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libdvdread-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add libdvdread` (dependencies come along); one version: `apk add libdvdread=<version>` | `apk del libdvdread` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install libdvdread` (dependencies first) | `oss-get remove libdvdread` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`libdvdread-dev` the same way, by its own name (`apk add libdvdread-dev`, `oss-get install libdvdread-dev`, by hand with its own file and list `libdvdread-dev.list`); remove it before `libdvdread`, which it needs.

```sh
# on the QNX target, as root
apk add libdvdread libdvdread-dev
apk add qnx-test-libdvdread && /usr/local/bin/qnx-port-tests/test_libdvdread    # its on-target test, from tests-8.0.6-<arch>-l
apk del libdvdread libdvdread-dev qnx-test-libdvdread
```

By hand (B-2), from the release `packages-8.0.6-<arch>-l`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-l/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/libdvdread.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/libdvdread.list
rm var/lib/manual/libdvdread.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild libdvdread` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

No other component has to be built first.

### 2. Get the upstream source

```bash
git clone --depth 1 -b 7.1.2 --recurse-submodules --shallow-submodules \
    https://code.videolan.org/videolan/libdvdread.git src/libdvdread
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/libdvdread < ports/libdvdread/patches/0001-qnx-readdir.patch
```

**[`0001-qnx-readdir.patch`](patches/0001-qnx-readdir.patch)** — Read directories with readdir() on QNX

> readdir_r() was given a struct dirent on the stack. QNX's struct dirent does
> not contain the name (d_name is a flexible array member), so every call wrote
> over the stack behind it. readdir() is what is used with glibc already.

Touches: `src/file/file_posix.c` · Upstream status: Pending

### 4. Configure, build and install into the staging tree

```bash
meson setup build/$QNX_ARCH/libdvdread src/libdvdread \
      --cross-file $QNX_MESON_DIR/meson-$QNX_ARCH.ini \
      --native-file $QNX_MESON_DIR/meson-native.ini \
      --prefix=/usr/local --buildtype=release --default-library=both \
      -Dlibdvdcss=disabled \
      -Denable_docs=false
ninja -C build/$QNX_ARCH/libdvdread
DESTDIR=$STAGE ninja -C build/$QNX_ARCH/libdvdread install
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- libdvdread: reads DVD-Video structures -- the UDF file system of a disc, an ISO image or a VIDEO_TS directory, the IFO tables (titles, chapters, audio and subtitle streams) and the VOB blocks. Under libdvdnav, mpv's dvd:// reader, GStreamer's dvdreadsrc and mkvmerge's DVD chapter import.
- libdvdcss=disabled: not linked (libdvdcss is not ported). As upstream builds it then, libdvdread looks for libdvdcss.so.2 with dlopen() at run time and reads unscrambled discs and images without it.
- With a .git directory meson.build makes a ChangeLog out of "git log", which fails on the shallow build checkout; a release has no use for it.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH libdvdread`.

### 5. What it installs

21 files under `/usr/local`: 3 shared-library entries, 12 headers.

```
/usr/local/lib/libdvdread.so
/usr/local/lib/libdvdread.so.8
/usr/local/lib/libdvdread.so.8.2.0
```

The complete list is `stage/<arch>/.manifest/libdvdread` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa libdvdread
ls dists/8.0/*/ | grep '^libdvdread-'
```

This writes `libdvdread-<ver>-r0.tar.gz` (run time) and `libdvdread-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add libdvdread
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/libdvdread-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/libdvdread-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_libdvdread`](../../tests/src/) links libdvdread the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-libdvdread`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-l`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-libdvdread
/usr/local/bin/qnx-port-tests/test_libdvdread
```

```
== libdvdread ==
  ok   ...
PASS libdvdread
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_libdvdread` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_libdvdread`](../../tests/src/) -- a program linked against libdvdread the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - version 7.1.2
   - the test's own MD5 gives the RFC 1321 value for \"abc\"
   - DVDOpen on a missing path fails
   - temporary directory
   - VIDEO_TS directory with VIDEO_TS.IFO, VIDEO_TS.BUP and VTS_01_0.IFO written
   - DVDOpen on the directory
   - VIDEO_TS.IFO opened (title 0, info file)
   - ifoOpen reads the video manager tables (VMGI_MAT, TT_SRPT, VTS_ATRT)
   - random bytes are not accepted as VTS_01_0.IFO (ifoOpen fails)

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libdvdread 7.1.1-r0 | ❌ FAIL | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/libdvdread-7.1.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libdvdread 7.1.1-r1 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/libdvdread-7.1.1-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libdvdread 7.1.1-r2 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/libdvdread-7.1.1-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libdvdread 7.1.2-r0 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/libdvdread-7.1.2-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libdvdread 7.1.1-r0 | ❌ FAIL | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/libdvdread-7.1.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libdvdread 7.1.1-r1 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/libdvdread-7.1.1-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libdvdread 7.1.1-r2 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/libdvdread-7.1.1-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libdvdread 7.1.2-r0 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/libdvdread-7.1.2-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **7.1.2**. Kept from earlier: `7.1.1` ([recipe and patches](versions/7.1.1/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add libdvdread=<version>`), sources in `ported/libdvdread/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates libdvdread`; port one with `scripts/port-update libdvdread`.

<details><summary>recipe.sh</summary>

```bash
# libdvdread: reads DVD-Video structures -- the UDF file system of a disc,
# an ISO image or a VIDEO_TS directory, the IFO tables (titles, chapters,
# audio and subtitle streams) and the VOB blocks. Under libdvdnav, mpv's
# dvd:// reader, GStreamer's dvdreadsrc and mkvmerge's DVD chapter import.
VERSION=7.1.2; GIT=https://code.videolan.org/videolan/libdvdread.git; REF=7.1.2
DEPS=""
BUILDSYS=meson
# libdvdcss=disabled: not linked (libdvdcss is not ported). As upstream
# builds it then, libdvdread looks for libdvdcss.so.2 with dlopen() at run
# time and reads unscrambled discs and images without it.
MESON_ARGS_EXTRA=( -Dlibdvdcss=disabled -Denable_docs=false )
# With a .git directory meson.build makes a ChangeLog out of "git log",
# which fails on the shallow build checkout; a release has no use for it.
do_patch() { rm -rf "$SRCROOT/.git"; }
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
