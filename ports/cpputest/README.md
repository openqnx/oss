# cpputest 4.0

> C/C++ unit testing and mocking framework with memory leak detection (CppUTest)

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://github.com/cpputest/cpputest.git (tag `v4.0`) |
| Build system | CMake |
| QNX patches | 0 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_cpputest`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `cpputest-dev` -- header-only: there is no run-time package, the -dev package is the whole component (headers, pkg-config/CMake files).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`cpputest-dev`](https://openqnx.github.io/oss/package/x86_64/cpputest-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/cpputest-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add cpputest-dev` (dependencies come along); one version: `apk add cpputest-dev=<version>` | `apk del cpputest-dev` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install cpputest-dev` (dependencies first) | `oss-get remove cpputest-dev` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-cpputest && /usr/local/bin/qnx-port-tests/test_cpputest    # its on-target test, from tests-8.0.6-<arch>
apk del cpputest-dev qnx-test-cpputest
```

By hand (B-2), from the release `packages-8.0.6-<arch>`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/cpputest-dev.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/cpputest-dev.list
rm var/lib/manual/cpputest-dev.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild cpputest` performs exactly the same steps (2–5) in one command.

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
git clone --depth 1 -b v4.0 --recurse-submodules --shallow-submodules \
    https://github.com/cpputest/cpputest.git src/cpputest
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/cpputest -B build/$QNX_ARCH/cpputest -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DTESTS=OFF \
      -DEXAMPLES=OFF \
      -DLONGLONG=ON \
      -DWERROR=OFF \
      -DCMAKE_POSITION_INDEPENDENT_CODE=ON
cmake --build build/$QNX_ARCH/cpputest -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/cpputest
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- CppUTest: unit tests for C and C++, widely used for embedded firmware, with memory leak detection and a mocking library (CppUTestExt). Static libraries, as upstream builds them. 4.0 is the last numbered release; "latest-passing-build" on the release page is a moving snapshot of master.
- LONGLONG: the comparison macros for long long. The setting is written to the installed CppUTestGeneratedConfig.h, so tests see the same as the library.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH cpputest`.

### 5. What it installs

57 files under `/usr/local`, 48 headers.

The complete list is `stage/<arch>/.manifest/cpputest` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa cpputest
ls dists/8.0/*/ | grep '^cpputest-'
```

This writes `cpputest-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add cpputest
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/cpputest-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/cpputest-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_cpputest`](../../tests/src/) links cpputest the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-cpputest`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-cpputest
/usr/local/bin/qnx-port-tests/test_cpputest
```

```
== cpputest ==
  ok   ...
PASS cpputest
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_cpputest` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_cpputest`](../../tests/src/) -- a program linked against cpputest the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - group Good: no failures
   - setup() and teardown() ran for both cases
   - group Bad: the two wrong checks above are counted

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | cpputest 4.0-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/aarch64le/cpputest-4.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | cpputest 4.0-r0 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/cpputest-4.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | cpputest 4.0-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/cpputest-4.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | cpputest 4.0-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/cpputest-4.0-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **4.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add cpputest=<version>`), sources in `ported/cpputest/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates cpputest`; port one with `scripts/port-update cpputest`.

<details><summary>recipe.sh</summary>

```bash
# CppUTest: unit tests for C and C++, widely used for embedded firmware, with
# memory leak detection and a mocking library (CppUTestExt). Static libraries,
# as upstream builds them. 4.0 is the last numbered release;
# "latest-passing-build" on the release page is a moving snapshot of master.
VERSION=4.0; GIT=https://github.com/cpputest/cpputest.git; REF=v4.0
BUILDSYS=cmake
# LONGLONG: the comparison macros for long long. The setting is written to the
# installed CppUTestGeneratedConfig.h, so tests see the same as the library.
CMAKE_ARGS_EXTRA=( -DTESTS=OFF -DEXAMPLES=OFF -DLONGLONG=ON -DWERROR=OFF
                   -DCMAKE_POSITION_INDEPENDENT_CODE=ON )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
