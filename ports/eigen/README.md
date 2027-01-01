# eigen 5.0.1

> Header-only C++ template library for linear algebra

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://gitlab.com/libeigen/eigen.git (tag `5.0.1`) |
| Build system | CMake |
| QNX patches | 0 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_eigen`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `eigen` (programs, shared libraries, run-time data) and `eigen-dev` (headers, pkg-config/CMake files, static libraries; needs `eigen`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`eigen`](https://openqnx.github.io/oss/package/x86_64/eigen.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/eigen.html)) · [`eigen-dev`](https://openqnx.github.io/oss/package/x86_64/eigen-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/eigen-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add eigen` (dependencies come along); one version: `apk add eigen=<version>` | `apk del eigen` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install eigen` (dependencies first) | `oss-get remove eigen` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`eigen-dev` the same way, by its own name (`apk add eigen-dev`, `oss-get install eigen-dev`, by hand with its own file and list `eigen-dev.list`); remove it before `eigen`, which it needs.

```sh
# on the QNX target, as root
apk add eigen eigen-dev
apk add qnx-test-eigen && /usr/local/bin/qnx-port-tests/test_eigen    # its on-target test, from tests-8.0.6-<arch>
apk del eigen eigen-dev qnx-test-eigen
```

By hand (B-2), from the release `packages-8.0.6-<arch>`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/eigen.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/eigen.list
rm var/lib/manual/eigen.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild eigen` performs exactly the same steps (2–5) in one command.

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
git clone --depth 1 -b 5.0.1 --recurse-submodules --shallow-submodules \
    https://gitlab.com/libeigen/eigen.git src/eigen
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/eigen -B build/$QNX_ARCH/eigen -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DEIGEN_BUILD_DOC=OFF \
      -DEIGEN_BUILD_TESTING=OFF \
      -DEIGEN_BUILD_BLAS=OFF \
      -DEIGEN_BUILD_LAPACK=OFF \
      -DEIGEN_BUILD_DEMOS=OFF \
      -DEIGEN_BUILD_PKGCONFIG=ON \
      -DEIGEN_BUILD_CMAKE_PACKAGE=ON
cmake --build build/$QNX_ARCH/eigen -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/eigen
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- Header-only install, as before. Built on its own, Eigen 5 also turns on its BLAS/LAPACK libraries and the demos; those are not part of this component. With nothing left to compile, configure no longer probes the C++ standard or the math library (the reason 3.4.0 needed EIGEN_TEST_CXX11). Two things a project that uses Eigen has to know about 5.x: - find_package(Eigen3 <version>) accepts only what the request names: "3.3" matches 3.3.x and "3" matches 3.x, so neither finds 5.0.1. A range (3.3...5) or no version at all does. - Eigen3Config.cmake defines only the Eigen3::Eigen target. The EIGEN3_INCLUDE_DIR(S) / EIGEN3_FOUND variables of 3.x are gone.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH eigen`.

### 5. What it installs

604 files under `/usr/local`, 600 headers.

The complete list is `stage/<arch>/.manifest/eigen` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa eigen
ls dists/8.0/*/ | grep '^eigen-'
```

This writes `eigen-<ver>-r0.tar.gz` (run time) and `eigen-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add eigen
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/eigen-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/eigen-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_eigen`](../../tests/src/) links eigen the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-eigen`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-eigen
/usr/local/bin/qnx-port-tests/test_eigen
```

```
== eigen ==
  ok   ...
PASS eigen
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_eigen` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_eigen`](../../tests/src/) -- a program linked against eigen the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - identity * B == B
   - vector norm
   - matrix inverse
   - quaternion rotation 90deg about Z

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64 virt (mkqnximage image + SDP runtime libraries) | bundle | – | ✅ PASS | 2026-10-30 | – |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | eigen 3.4.0-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/eigen-3.4.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | eigen 3.4.0-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/aarch64le/eigen-3.4.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | eigen 3.4.0-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/aarch64le/eigen-3.4.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | eigen 5.0.1-r0 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/eigen-5.0.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | eigen 5.0.1-r1 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/eigen-5.0.1-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | eigen 5.0.1-r2 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/eigen-5.0.1-r2.log) |
| x86_64 | QEMU x86_64 (mkqnximage image + SDP runtime libraries) | bundle | – | ✅ PASS | 2026-10-30 | – |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | eigen 3.4.0-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/eigen-3.4.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | eigen 3.4.0-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/eigen-3.4.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | eigen 3.4.0-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/eigen-3.4.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | eigen 5.0.1-r0 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/x86_64/eigen-5.0.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | eigen 5.0.1-r1 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/eigen-5.0.1-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | eigen 5.0.1-r2 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/eigen-5.0.1-r2.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **5.0.1**. Kept from earlier: `3.4.0` ([recipe and patches](versions/3.4.0/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add eigen=<version>`), sources in `ported/eigen/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates eigen`; port one with `scripts/port-update eigen`.

<details><summary>recipe.sh</summary>

```bash
VERSION=5.0.1; GIT=https://gitlab.com/libeigen/eigen.git; REF=5.0.1
# Header-only install, as before. Built on its own, Eigen 5 also turns on its
# BLAS/LAPACK libraries and the demos; those are not part of this component.
# With nothing left to compile, configure no longer probes the C++ standard or
# the math library (the reason 3.4.0 needed EIGEN_TEST_CXX11).
#
# Two things a project that uses Eigen has to know about 5.x:
#  - find_package(Eigen3 <version>) accepts only what the request names:
#    "3.3" matches 3.3.x and "3" matches 3.x, so neither finds 5.0.1. A range
#    (3.3...5) or no version at all does.
#  - Eigen3Config.cmake defines only the Eigen3::Eigen target. The
#    EIGEN3_INCLUDE_DIR(S) / EIGEN3_FOUND variables of 3.x are gone.
CMAKE_ARGS_EXTRA=( -DEIGEN_BUILD_DOC=OFF -DEIGEN_BUILD_TESTING=OFF
                   -DEIGEN_BUILD_BLAS=OFF -DEIGEN_BUILD_LAPACK=OFF
                   -DEIGEN_BUILD_DEMOS=OFF
                   -DEIGEN_BUILD_PKGCONFIG=ON -DEIGEN_BUILD_CMAKE_PACKAGE=ON )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
