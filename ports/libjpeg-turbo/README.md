# libjpeg-turbo 3.2.2

> SIMD-accelerated JPEG codec library and tools (libjpeg, TurboJPEG APIs)

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://github.com/libjpeg-turbo/libjpeg-turbo.git (tag `3.2.2`) |
| Build system | CMake |
| QNX patches | 0 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_libjpeg_turbo`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `libjpeg-turbo` (programs, shared libraries, run-time data) and `libjpeg-turbo-dev` (headers, pkg-config/CMake files, static libraries; needs `libjpeg-turbo`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`libjpeg-turbo`](https://openqnx.github.io/oss/package/x86_64/libjpeg-turbo.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libjpeg-turbo.html)) · [`libjpeg-turbo-dev`](https://openqnx.github.io/oss/package/x86_64/libjpeg-turbo-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libjpeg-turbo-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add libjpeg-turbo` (dependencies come along); one version: `apk add libjpeg-turbo=<version>` | `apk del libjpeg-turbo` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install libjpeg-turbo` (dependencies first) | `oss-get remove libjpeg-turbo` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`libjpeg-turbo-dev` the same way, by its own name (`apk add libjpeg-turbo-dev`, `oss-get install libjpeg-turbo-dev`, by hand with its own file and list `libjpeg-turbo-dev.list`); remove it before `libjpeg-turbo`, which it needs.

```sh
# on the QNX target, as root
apk add libjpeg-turbo libjpeg-turbo-dev
apk add qnx-test-libjpeg-turbo && /usr/local/bin/qnx-port-tests/test_libjpeg_turbo    # its on-target test, from tests-8.0.6-<arch>-l
apk del libjpeg-turbo libjpeg-turbo-dev qnx-test-libjpeg-turbo
```

By hand (B-2), from the release `packages-8.0.6-<arch>-l`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-l/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/libjpeg-turbo.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/libjpeg-turbo.list
rm var/lib/manual/libjpeg-turbo.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild libjpeg-turbo` performs exactly the same steps (2–5) in one command.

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
git clone --depth 1 -b 3.2.2 --recurse-submodules --shallow-submodules \
    https://github.com/libjpeg-turbo/libjpeg-turbo.git src/libjpeg-turbo
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/libjpeg-turbo -B build/$QNX_ARCH/libjpeg-turbo -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DENABLE_SHARED=ON \
      -DENABLE_STATIC=ON \
      -DWITH_TURBOJPEG=ON \
      -DWITH_JAVA=OFF \
      -DCMAKE_POSITION_INDEPENDENT_CODE=ON
cmake --build build/$QNX_ARCH/libjpeg-turbo -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/libjpeg-turbo
```

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH libjpeg-turbo`.

### 5. What it installs

41 files under `/usr/local`: 6 shared-library entries, 6 programs, 5 headers.

```
/usr/local/lib/libjpeg.so
/usr/local/lib/libjpeg.so.62
/usr/local/lib/libjpeg.so.62.4.0
/usr/local/lib/libturbojpeg.so
/usr/local/lib/libturbojpeg.so.0
/usr/local/lib/libturbojpeg.so.0.5.0
/usr/local/bin/cjpeg
/usr/local/bin/djpeg
/usr/local/bin/jpegtran
/usr/local/bin/rdjpgcom
/usr/local/bin/tjbench
/usr/local/bin/wrjpgcom
```

The complete list is `stage/<arch>/.manifest/libjpeg-turbo` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa libjpeg-turbo
ls dists/8.0/*/ | grep '^libjpeg-turbo-'
```

This writes `libjpeg-turbo-<ver>-r0.tar.gz` (run time) and `libjpeg-turbo-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add libjpeg-turbo
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/libjpeg-turbo-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/libjpeg-turbo-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_libjpeg_turbo`](../../tests/src/) links libjpeg-turbo the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-libjpeg-turbo`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-l`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-libjpeg-turbo
/usr/local/bin/qnx-port-tests/test_libjpeg_turbo
```

```
== libjpeg-turbo ==
  ok   ...
PASS libjpeg-turbo
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_libjpeg_turbo` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_libjpeg_turbo`](../../tests/src/) -- a program linked against libjpeg-turbo the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - scratch directory
   - tj3Init(COMPRESS)
   - tj3Compress8
   - SOI/EOI markers
   - tj3DecompressHeader
   - header says 64x48
   - header says 4:4:4
   - tj3Decompress8
   - decoded pixels match the original (mean error < 2)
   - jpeg_read_header
   - libjpeg: 64x48x3
   - libjpeg and TurboJPEG decode alike
   - cjpeg PPM -> JPEG
   - cjpeg wrote a JPEG
   - cjpeg output is 64x48 (read with TurboJPEG)
   - djpeg JPEG -> PPM
   - djpeg output is a 64x48 PPM
   - cjpeg/djpeg round trip preserves the picture
   - jpegtran -rotate 90
   - rotated JPEG is 48x64
   - wrjpgcom
   - rdjpgcom
   - rdjpgcom reads back the comment

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | libjpeg-turbo 3.0.4-r0 | ✅ PASS | 2026-10-31 | [log](../../tests/logs/aarch64le/libjpeg-turbo-3.0.4-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | libjpeg-turbo 3.0.4-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/libjpeg-turbo-3.0.4-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libjpeg-turbo 3.0.4-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/aarch64le/libjpeg-turbo-3.0.4-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libjpeg-turbo 3.2.1-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/aarch64le/libjpeg-turbo-3.2.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libjpeg-turbo 3.2.1-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/aarch64le/libjpeg-turbo-3.2.1-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libjpeg-turbo 3.2.2-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/aarch64le/libjpeg-turbo-3.2.2-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | libjpeg-turbo 3.0.4-r0 | ✅ PASS | 2026-10-31 | [log](../../tests/logs/x86_64/libjpeg-turbo-3.0.4-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | libjpeg-turbo 3.0.4-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/libjpeg-turbo-3.0.4-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libjpeg-turbo 3.0.4-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/x86_64/libjpeg-turbo-3.0.4-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libjpeg-turbo 3.2.1-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/libjpeg-turbo-3.2.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libjpeg-turbo 3.2.1-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/libjpeg-turbo-3.2.1-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libjpeg-turbo 3.2.2-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/x86_64/libjpeg-turbo-3.2.2-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **3.2.2**. Kept from earlier: `3.0.4` ([recipe and patches](versions/3.0.4/)), `3.2.1` ([recipe and patches](versions/3.2.1/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add libjpeg-turbo=<version>`), sources in `ported/libjpeg-turbo/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates libjpeg-turbo`; port one with `scripts/port-update libjpeg-turbo`.

<details><summary>recipe.sh</summary>

```bash
VERSION=3.2.2; GIT=https://github.com/libjpeg-turbo/libjpeg-turbo.git; REF=3.2.2
CMAKE_ARGS_EXTRA=( -DENABLE_SHARED=ON -DENABLE_STATIC=ON -DWITH_TURBOJPEG=ON
                   -DWITH_JAVA=OFF -DCMAKE_POSITION_INDEPENDENT_CODE=ON )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
