# googletest 1.18.0

> Google's C++ testing and mocking framework (GoogleTest, GoogleMock)

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://github.com/google/googletest.git (tag `v1.18.0`) |
| Build system | CMake |
| QNX patches | 0 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_googletest`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `googletest` (programs, shared libraries, run-time data) and `googletest-dev` (headers, pkg-config/CMake files, static libraries; needs `googletest`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`googletest`](https://openqnx.github.io/oss/package/x86_64/googletest.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/googletest.html)) · [`googletest-dev`](https://openqnx.github.io/oss/package/x86_64/googletest-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/googletest-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add googletest` (dependencies come along); one version: `apk add googletest=<version>` | `apk del googletest` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install googletest` (dependencies first) | `oss-get remove googletest` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`googletest-dev` the same way, by its own name (`apk add googletest-dev`, `oss-get install googletest-dev`, by hand with its own file and list `googletest-dev.list`); remove it before `googletest`, which it needs.

```sh
# on the QNX target, as root
apk add googletest googletest-dev
apk add qnx-test-googletest && /usr/local/bin/qnx-port-tests/test_googletest    # its on-target test, from tests-8.0.6-<arch>-g
apk del googletest googletest-dev qnx-test-googletest
```

By hand (B-2), from the release `packages-8.0.6-<arch>-g`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-g/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/googletest.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/googletest.list
rm var/lib/manual/googletest.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild googletest` performs exactly the same steps (2–5) in one command.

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
git clone --depth 1 -b v1.18.0 --recurse-submodules --shallow-submodules \
    https://github.com/google/googletest.git src/googletest
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/googletest -B build/$QNX_ARCH/googletest -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -Dgtest_force_shared_crt=ON \
      -DBUILD_SHARED_LIBS=ON \
      -DCMAKE_POSITION_INDEPENDENT_CODE=ON \
      -DCMAKE_C_FLAGS= \
      -DCMAKE_CXX_FLAGS=-std=gnu++17
cmake --build build/$QNX_ARCH/googletest -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/googletest
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- googletest needs no other component, so no staged header either. The toolchain file puts the staging tree's include directory on every compile with -isystem, ahead of googletest's own include directories, which its CMakeLists also marks SYSTEM (so a -I for them is merged into the same list and does not help). On an update the installed headers of the version before then win: 1.18's gmock-actions.h met 1.17's gtest-port.h, which has no GTEST_INTERNAL_DEPRECATE_AND_INLINE ("expected constructor, destructor, or type conversion before '('"). Flags without the staging tree instead.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH googletest`.

### 5. What it installs

56 files under `/usr/local`: 8 shared-library entries, 40 headers.

```
/usr/local/lib/libgmock.so
/usr/local/lib/libgmock.so.1.18.0
/usr/local/lib/libgmock_main.so
/usr/local/lib/libgmock_main.so.1.18.0
/usr/local/lib/libgtest.so
/usr/local/lib/libgtest.so.1.18.0
/usr/local/lib/libgtest_main.so
/usr/local/lib/libgtest_main.so.1.18.0
```

The complete list is `stage/<arch>/.manifest/googletest` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa googletest
ls dists/8.0/*/ | grep '^googletest-'
```

This writes `googletest-<ver>-r0.tar.gz` (run time) and `googletest-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add googletest
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/googletest-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/googletest-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_googletest`](../../tests/src/) links googletest the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-googletest`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-g`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-googletest
/usr/local/bin/qnx-port-tests/test_googletest
```

```
== googletest ==
  ok   ...
PASS googletest
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_googletest` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_googletest`](../../tests/src/) -- a program linked against googletest the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`.

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64 virt (mkqnximage image + SDP runtime libraries) | bundle | – | ✅ PASS | 2026-10-30 | – |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | googletest 1.17.0-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/googletest-1.17.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | googletest 1.17.0-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/aarch64le/googletest-1.17.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | googletest 1.18.0-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/aarch64le/googletest-1.18.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | googletest 1.18.0-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/aarch64le/googletest-1.18.0-r1.log) |
| x86_64 | QEMU x86_64 (mkqnximage image + SDP runtime libraries) | bundle | – | ✅ PASS | 2026-10-30 | – |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | googletest 1.17.0-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/googletest-1.17.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | googletest 1.17.0-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/x86_64/googletest-1.17.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | googletest 1.18.0-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/googletest-1.18.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | googletest 1.18.0-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/googletest-1.18.0-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.18.0**. Kept from earlier: `1.17.0` ([recipe and patches](versions/1.17.0/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add googletest=<version>`), sources in `ported/googletest/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates googletest`; port one with `scripts/port-update googletest`.

<details><summary>recipe.sh</summary>

```bash
VERSION=1.18.0; GIT=https://github.com/google/googletest.git; REF=v1.18.0
# googletest needs no other component, so no staged header either. The
# toolchain file puts the staging tree's include directory on every compile
# with -isystem, ahead of googletest's own include directories, which its
# CMakeLists also marks SYSTEM (so a -I for them is merged into the same
# list and does not help). On an update the installed headers of the version
# before then win: 1.18's gmock-actions.h met 1.17's gtest-port.h, which has
# no GTEST_INTERNAL_DEPRECATE_AND_INLINE ("expected constructor, destructor,
# or type conversion before '('"). Flags without the staging tree instead.
CMAKE_ARGS_EXTRA=( -Dgtest_force_shared_crt=ON -DBUILD_SHARED_LIBS=ON
                   -DCMAKE_POSITION_INDEPENDENT_CODE=ON
                   -DCMAKE_C_FLAGS= -DCMAKE_CXX_FLAGS=-std=gnu++17 )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
