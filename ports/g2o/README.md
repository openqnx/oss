# g2o 20241228_git

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/RainerKuemmerle/g2o.git (tag `20241228_git`) |
| Build system | CMake |
| QNX patches | 2 |
| Build dependencies | [`eigen`](../eigen/) [`fmt`](../fmt/) [`spdlog`](../spdlog/) [`suitesparse`](../suitesparse/) [`openblas`](../openblas/) [`metis`](../metis/) |
| Run-time dependencies | [`fmt`](../fmt/) [`metis`](../metis/) [`openblas`](../openblas/) [`spdlog`](../spdlog/) [`suitesparse`](../suitesparse/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_g2o`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `g2o` (programs, shared libraries, run-time data) and `g2o-dev` (headers, pkg-config/CMake files, static libraries; needs `g2o`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`g2o`](https://openqnx.github.io/oss/package/x86_64/g2o.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/g2o.html)) · [`g2o-dev`](https://openqnx.github.io/oss/package/x86_64/g2o-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/g2o-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add g2o` (dependencies come along); one version: `apk add g2o=<version>` | `apk del g2o` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install g2o` (dependencies first) | `oss-get remove g2o` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`g2o-dev` the same way, by its own name (`apk add g2o-dev`, `oss-get install g2o-dev`, by hand with its own file and list `g2o-dev.list`); remove it before `g2o`, which it needs.

```sh
# on the QNX target, as root
apk add g2o g2o-dev
apk add qnx-test-g2o && /usr/local/bin/qnx-port-tests/test_g2o    # its on-target test, from tests-8.0.6-<arch>-g
apk del g2o g2o-dev qnx-test-g2o
```

By hand (B-2), from the release `packages-8.0.6-<arch>-g`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-g/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/g2o.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/g2o.list
rm var/lib/manual/g2o.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild g2o` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (7 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild eigen fmt spdlog suitesparse openblas metis
```

<details><summary>Full build chain (7)</summary>

[`eigen`](../eigen/) [`fmt`](../fmt/) [`gklib`](../gklib/) [`metis`](../metis/) [`openblas`](../openblas/) [`spdlog`](../spdlog/) [`suitesparse`](../suitesparse/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b 20241228_git --recurse-submodules --shallow-submodules \
    https://github.com/RainerKuemmerle/g2o.git src/g2o
```

### 3. Apply the QNX patches

2 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/g2o < ports/g2o/patches/0001-no-source-dir-in-config.patch
patch -p1 -d src/g2o < ports/g2o/patches/0002-eigen-5-find-without-version.patch
```

**[`0001-no-source-dir-in-config.patch`](patches/0001-no-source-dir-in-config.patch)** — G2O_SRC_DIR (the source directory, used only by the unit tests) was written into the installed g2o/config.h, which put a build-machine path into the package. Leave it undefined.

Touches: `CMakeLists.txt` · Upstream status: QNX-specific

**[`0002-eigen-5-find-without-version.patch`](patches/0002-eigen-5-find-without-version.patch)** — find_package(Eigen3 3.3) is answered by Eigen 5's version file as "3.3.x only", and the bundled FindEigen3.cmake reads the version from a header that no longer holds it. Use Eigen's own package file, without a version request, as upstream does now.

Touches: `CMakeLists.txt` · Upstream status: Backport (upstream now calls find_package(Eigen3 REQUIRED NO_MODULE))

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/g2o -B build/$QNX_ARCH/g2o -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DBUILD_TESTING=OFF \
      -DG2O_BUILD_UNITTESTS=OFF \
      -DDO_SSE_AUTODETECT=OFF
cmake --build build/$QNX_ARCH/g2o -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/g2o
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- g2o: general framework for graph optimization (SLAM, bundle adjustment). Ported by request; see ports/g2o/README.md. SSE autodetection is off: it probes the build machine's CPU, not the target's. Tests are not built (they need the source tree at run time).
- Eigen (headers) for all matrix work; SuiteSparse (CHOLMOD, CSparse) and OpenBLAS/METIS behind it for the sparse solvers; spdlog (with fmt) for logging.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH g2o`.

### 5. What it installs

347 files under `/usr/local`: 78 shared-library entries, 5 programs, 260 headers.

```
/usr/local/lib/libg2o_cli.so
/usr/local/lib/libg2o_cli.so.0.1
/usr/local/lib/libg2o_cli.so.0.1.0
/usr/local/lib/libg2o_core.so
/usr/local/lib/libg2o_core.so.0.1
/usr/local/lib/libg2o_core.so.0.1.0
/usr/local/lib/libg2o_csparse_extension.so
/usr/local/lib/libg2o_csparse_extension.so.0.1
/usr/local/lib/libg2o_csparse_extension.so.0.1.0
/usr/local/lib/libg2o_hierarchical.so
/usr/local/lib/libg2o_hierarchical.so.0.1
/usr/local/lib/libg2o_hierarchical.so.0.1.0
/usr/local/lib/libg2o_incremental.so
/usr/local/lib/libg2o_incremental.so.0.1
/usr/local/lib/libg2o_incremental.so.0.1.0
/usr/local/lib/libg2o_interactive.so
...
```

The complete list is `stage/<arch>/.manifest/g2o` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa g2o
ls dists/8.0/*/ | grep '^g2o-'
```

This writes `g2o-<ver>-r0.tar.gz` (run time) and `g2o-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add g2o
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/g2o-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/g2o-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_g2o`](../../tests/src/) links g2o the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-g2o`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-g`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-g2o
/usr/local/bin/qnx-port-tests/test_g2o
```

```
== g2o ==
  ok   ...
PASS g2o
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_g2o` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_g2o`](../../tests/src/) -- a program linked against g2o the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - pose graph solved (Eigen sparse Cholesky)
   - pose graph solved (CHOLMOD)
   - graph saved in g2o text format
   - factory knows EDGE_SE2

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | g2o 20241228_git-r0 | ✅ PASS | 2026-12-08 | [log](../../tests/logs/8.0.6/aarch64le/g2o-20241228_git-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | g2o 20241228_git-r1 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/g2o-20241228_git-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | g2o 20241228_git-r2 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/g2o-20241228_git-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | g2o 20241228_git-r3 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/g2o-20241228_git-r3.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | g2o 20241228_git-r0 | ✅ PASS | 2026-12-08 | [log](../../tests/logs/8.0.6/x86_64/g2o-20241228_git-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | g2o 20241228_git-r1 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/g2o-20241228_git-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | g2o 20241228_git-r2 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/x86_64/g2o-20241228_git-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | g2o 20241228_git-r3 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/g2o-20241228_git-r3.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **20241228_git**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add g2o=<version>`), sources in `ported/g2o/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates g2o`; port one with `scripts/port-update g2o`.

<details><summary>recipe.sh</summary>

```bash
# g2o: general framework for graph optimization (SLAM, bundle adjustment). Ported by request; see ports/g2o/README.md.
# SSE autodetection is off: it probes the build machine's CPU, not the target's.
# Tests are not built (they need the source tree at run time).
VERSION=20241228_git; GIT=https://github.com/RainerKuemmerle/g2o.git; REF=20241228_git
# Eigen (headers) for all matrix work; SuiteSparse (CHOLMOD, CSparse) and OpenBLAS/METIS behind
# it for the sparse solvers; spdlog (with fmt) for logging.
DEPS="eigen fmt spdlog suitesparse openblas metis"
BUILDSYS=cmake
CMAKE_ARGS_EXTRA=( -DBUILD_TESTING=OFF -DG2O_BUILD_UNITTESTS=OFF -DDO_SSE_AUTODETECT=OFF )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
