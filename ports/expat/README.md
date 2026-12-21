# expat 2.11.0

> Stream-oriented XML parser library in C

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://github.com/libexpat/libexpat.git (tag `R_2_11_0`) |
| Build system | CMake |
| QNX patches | 0 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_expat`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `expat` (programs, shared libraries, run-time data) and `expat-dev` (headers, pkg-config/CMake files, static libraries; needs `expat`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`expat`](https://openqnx.github.io/oss/package/x86_64/expat.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/expat.html)) · [`expat-dev`](https://openqnx.github.io/oss/package/x86_64/expat-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/expat-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add expat` (dependencies come along); one version: `apk add expat=<version>` | `apk del expat` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install expat` (dependencies first) | `oss-get remove expat` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`expat-dev` the same way, by its own name (`apk add expat-dev`, `oss-get install expat-dev`, by hand with its own file and list `expat-dev.list`); remove it before `expat`, which it needs.

```sh
# on the QNX target, as root
apk add expat expat-dev
apk add qnx-test-expat && /usr/local/bin/qnx-port-tests/test_expat    # its on-target test, from tests-8.0.6-<arch>
apk del expat expat-dev qnx-test-expat
```

By hand (B-2), from the release `packages-8.0.6-<arch>`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/expat.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/expat.list
rm var/lib/manual/expat.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild expat` performs exactly the same steps (2–5) in one command.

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
git clone --depth 1 -b R_2_11_0 --recurse-submodules --shallow-submodules \
    https://github.com/libexpat/libexpat.git src/expat
```

The project lives in the `expat/` subdirectory of the repository.

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/expat/expat -B build/$QNX_ARCH/expat -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DEXPAT_BUILD_TESTS=OFF \
      -DEXPAT_BUILD_EXAMPLES=OFF \
      -DEXPAT_BUILD_TOOLS=OFF \
      -DEXPAT_SHARED_LIBS=ON \
      -DCMAKE_POSITION_INDEPENDENT_CODE=ON \
      -DEXPAT_DEV_URANDOM=ON
cmake --build build/$QNX_ARCH/expat -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/expat
```

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH expat`.

### 5. What it installs

13 files under `/usr/local`: 3 shared-library entries, 3 headers.

```
/usr/local/lib/libexpat.so
/usr/local/lib/libexpat.so.1
/usr/local/lib/libexpat.so.1.14.0
```

The complete list is `stage/<arch>/.manifest/expat` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa expat
ls dists/8.0/*/ | grep '^expat-'
```

This writes `expat-<ver>-r0.tar.gz` (run time) and `expat-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add expat
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/expat-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/expat-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_expat`](../../tests/src/) links expat the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-expat`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-expat
/usr/local/bin/qnx-port-tests/test_expat
```

```
== expat ==
  ok   ...
PASS expat
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_expat` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_expat`](../../tests/src/) -- a program linked against expat the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - XML_ParserCreate
   - XML_Parse
   - three elements opened and closed
   - character data collected
   - mismatched tags are rejected
   - error code is TAG_MISMATCH

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64 virt (mkqnximage image + SDP runtime libraries) | bundle | – | ✅ PASS | 2026-10-30 | – |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | expat 2.6.4-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/expat-2.6.4-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | expat 2.6.4-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/aarch64le/expat-2.6.4-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | expat 2.6.4-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/aarch64le/expat-2.6.4-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | expat 2.7.5-r0 | ✅ PASS | 2026-12-08 | [log](../../tests/logs/8.0.6/aarch64le/expat-2.7.5-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | expat 2.11.0-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/aarch64le/expat-2.11.0-r0.log) |
| x86_64 | QEMU x86_64 (mkqnximage image + SDP runtime libraries) | bundle | – | ✅ PASS | 2026-10-30 | – |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | expat 2.6.4-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/expat-2.6.4-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | expat 2.6.4-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/expat-2.6.4-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | expat 2.6.4-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/expat-2.6.4-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | expat 2.7.5-r0 | ✅ PASS | 2026-12-08 | [log](../../tests/logs/8.0.6/x86_64/expat-2.7.5-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | expat 2.11.0-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/x86_64/expat-2.11.0-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **2.11.0**. Kept from earlier: `2.6.4` ([recipe and patches](versions/2.6.4/)), `2.7.5` ([recipe and patches](versions/2.7.5/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add expat=<version>`), sources in `ported/expat/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates expat`; port one with `scripts/port-update expat`.

<details><summary>recipe.sh</summary>

```bash
VERSION=2.11.0; GIT=https://github.com/libexpat/libexpat.git; REF=R_2_11_0
SUBDIR=expat
CMAKE_ARGS_EXTRA=( -DEXPAT_BUILD_TESTS=OFF -DEXPAT_BUILD_EXAMPLES=OFF
                   -DEXPAT_BUILD_TOOLS=OFF -DEXPAT_SHARED_LIBS=ON
                   -DCMAKE_POSITION_INDEPENDENT_CODE=ON
                   # Hash salt entropy: QNX's libc has no getrandom, getentropy or
                   # arc4random, but has /dev/urandom (the random service). Expat
                   # 2.10 stopped reading /dev/urandom by default and then refuses
                   # to build ("no sources of high quality entropy"): turn it on,
                   # as it was by default up to 2.7.x.
                   -DEXPAT_DEV_URANDOM=ON )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
