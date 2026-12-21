# wavpack 5.9.0

> WavPack lossless/hybrid audio codec (libwavpack) and the wavpack/wvunpack/wvgain/wvtag tools

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/dbry/WavPack.git (tag `5.9.0`) |
| Build system | CMake |
| QNX patches | 1 |
| Build dependencies | none |
| Run-time dependencies | [`libiconv`](../libiconv/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_wavpack`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `wavpack` (programs, shared libraries, run-time data) and `wavpack-dev` (headers, pkg-config/CMake files, static libraries; needs `wavpack`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`wavpack`](https://openqnx.github.io/oss/package/x86_64/wavpack.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/wavpack.html)) · [`wavpack-dev`](https://openqnx.github.io/oss/package/x86_64/wavpack-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/wavpack-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add wavpack` (dependencies come along); one version: `apk add wavpack=<version>` | `apk del wavpack` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install wavpack` (dependencies first) | `oss-get remove wavpack` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`wavpack-dev` the same way, by its own name (`apk add wavpack-dev`, `oss-get install wavpack-dev`, by hand with its own file and list `wavpack-dev.list`); remove it before `wavpack`, which it needs.

```sh
# on the QNX target, as root
apk add wavpack wavpack-dev
apk add qnx-test-wavpack && /usr/local/bin/qnx-port-tests/test_wavpack    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del wavpack wavpack-dev qnx-test-wavpack
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/wavpack.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/wavpack.list
rm var/lib/manual/wavpack.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild wavpack` performs exactly the same steps (2–5) in one command.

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
git clone --depth 1 -b 5.9.0 --recurse-submodules --shallow-submodules \
    https://github.com/dbry/WavPack.git src/wavpack
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/wavpack < ports/wavpack/patches/0001-qnx-nprocs.patch
```

**[`0001-qnx-nprocs.patch`](patches/0001-qnx-nprocs.patch)** — Count the processors with sysconf() on QNX.

> QNX has no <sys/sysinfo.h> or get_nprocs() (glibc extensions), which the
> programs (cli/utils.c, get_default_worker_threads) use on every GCC system
> that is not a BSD or macOS: the build stops there. On QNX the number of
> online processors comes from sysconf(_SC_NPROCESSORS_ONLN), as POSIX
> systems offer; the rest of the function (at most four worker threads) is
> unchanged.

Touches: `cli/utils.c` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/wavpack -B build/$QNX_ARCH/wavpack -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DBUILD_SHARED_LIBS=ON \
      -DBUILD_TESTING=OFF \
      -DWAVPACK_BUILD_PROGRAMS=ON \
      -DWAVPACK_INSTALL_DOCS=OFF \
      -DWAVPACK_ENABLE_LIBICONV=OFF \
      -DWAVPACK_ENABLE_THREADS=ON \
      -DWAVPACK_ENABLE_DSD=ON
cmake --build build/$QNX_ARCH/wavpack -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/wavpack
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- WavPack: lossless (and hybrid lossy) audio compression -- libwavpack and the wavpack, wvunpack, wvgain and wvtag tools. Used by GStreamer (wavpackenc/ wavpackdec), SDL_mixer, FFmpeg-free players.
- Shared library, the four programs, wavpack.pc and the CMake package; no documentation (man pages need asciidoctor); DSD and threads on (pthreads), libiconv off: QNX's libc iconv converts the tag text (wvtag/wvunpack -x).

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH wavpack`.

### 5. What it installs

13 files under `/usr/local`: 3 shared-library entries, 4 programs, 1 headers.

```
/usr/local/lib/libwavpack.so
/usr/local/lib/libwavpack.so.1
/usr/local/lib/libwavpack.so.1.2.8
/usr/local/bin/wavpack
/usr/local/bin/wvgain
/usr/local/bin/wvtag
/usr/local/bin/wvunpack
```

The complete list is `stage/<arch>/.manifest/wavpack` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa wavpack
ls dists/8.0/*/ | grep '^wavpack-'
```

This writes `wavpack-<ver>-r0.tar.gz` (run time) and `wavpack-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add wavpack
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/wavpack-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/wavpack-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_wavpack`](../../tests/src/) links wavpack the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-wavpack`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-wavpack
/usr/local/bin/qnx-port-tests/test_wavpack
```

```
== wavpack ==
  ok   ...
PASS wavpack
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_wavpack` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_wavpack`](../../tests/src/) -- a program linked against wavpack the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - library version 5.9.0
   - the packed stream opens through a stream reader
   - lossless: every decoded sample equals the input
   - seek to sample 50000: the samples from there
   - 24-bit mono: bit for bit
   - 32-bit float mono: bit for bit
   - wavpack -hh then wvunpack: the WAV file comes back byte for byte
   - wvtag -w Album=QNX, then wvtag -l lists it

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | wavpack 5.9.0-r0 | ✅ PASS | 2026-12-22 | [log](../../tests/logs/8.0.6/aarch64le/wavpack-5.9.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | wavpack 5.9.0-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/x86_64/wavpack-5.9.0-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **5.9.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add wavpack=<version>`), sources in `ported/wavpack/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates wavpack`; port one with `scripts/port-update wavpack`.

<details><summary>recipe.sh</summary>

```bash
# WavPack: lossless (and hybrid lossy) audio compression -- libwavpack and the
# wavpack, wvunpack, wvgain and wvtag tools. Used by GStreamer (wavpackenc/
# wavpackdec), SDL_mixer, FFmpeg-free players.
VERSION=5.9.0; GIT=https://github.com/dbry/WavPack.git; REF=5.9.0
DEPS=""
BUILDSYS=cmake
# Shared library, the four programs, wavpack.pc and the CMake package; no
# documentation (man pages need asciidoctor); DSD and threads on (pthreads),
# libiconv off: QNX's libc iconv converts the tag text (wvtag/wvunpack -x).
CMAKE_ARGS_EXTRA=( -DBUILD_SHARED_LIBS=ON -DBUILD_TESTING=OFF -DWAVPACK_BUILD_PROGRAMS=ON
                   -DWAVPACK_INSTALL_DOCS=OFF -DWAVPACK_ENABLE_LIBICONV=OFF
                   -DWAVPACK_ENABLE_THREADS=ON -DWAVPACK_ENABLE_DSD=ON )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
