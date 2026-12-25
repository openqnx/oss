# osqp 1.0.0

> OSQP: operator splitting solver for convex quadratic programs (with QDLDL)

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://github.com/osqp/osqp.git (tag `v1.0.0`) |
| Build system | CMake |
| QNX patches | 1 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_osqp`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `osqp` (programs, shared libraries, run-time data) and `osqp-dev` (headers, pkg-config/CMake files, static libraries; needs `osqp`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`osqp`](https://openqnx.github.io/oss/package/x86_64/osqp.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/osqp.html)) · [`osqp-dev`](https://openqnx.github.io/oss/package/x86_64/osqp-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/osqp-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add osqp` (dependencies come along); one version: `apk add osqp=<version>` | `apk del osqp` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install osqp` (dependencies first) | `oss-get remove osqp` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`osqp-dev` the same way, by its own name (`apk add osqp-dev`, `oss-get install osqp-dev`, by hand with its own file and list `osqp-dev.list`); remove it before `osqp`, which it needs.

```sh
# on the QNX target, as root
apk add osqp osqp-dev
apk add qnx-test-osqp && /usr/local/bin/qnx-port-tests/test_osqp    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del osqp osqp-dev qnx-test-osqp
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/osqp.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/osqp.list
rm var/lib/manual/osqp.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild osqp` performs exactly the same steps (2–5) in one command.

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
git clone --depth 1 -b v1.0.0 --recurse-submodules --shallow-submodules \
    https://github.com/osqp/osqp.git src/osqp
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/osqp < ports/osqp/patches/0001-qnx-interrupt-unix.patch
```

**[`0001-qnx-interrupt-unix.patch`](patches/0001-qnx-interrupt-unix.patch)** — Build the Ctrl-C handler (interrupt_unix.c) on QNX.

> With OSQP_ENABLE_INTERRUPT (the default) the solver calls
> osqp_start_interrupt_listener(), osqp_is_interrupted() and
> osqp_end_interrupt_listener(); src/CMakeLists.txt adds the file that
> defines them only for Windows, macOS and Linux (IS_WINDOWS / IS_MAC /
> IS_LINUX, from CMAKE_SYSTEM_NAME). For QNX none is added: libosqp.so links
> with the three symbols undefined and every program using it fails to link
> ("undefined reference to `osqp_is_interrupted'"). interrupt_unix.c is plain
> POSIX sigaction(SIGINT), which QNX has; use it there too. (0.6.3 chose the
> handler with #ifdef in ctrlc.c, whose fallback was the Unix one.)

Touches: `src/CMakeLists.txt` · Upstream status: Pending

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/osqp -B build/$QNX_ARCH/osqp -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DOSQP_VERSION=$VERSION \
      -DOSQP_ALGEBRA_BACKEND=builtin \
      -DOSQP_BUILD_SHARED_LIB=ON \
      -DOSQP_BUILD_STATIC_LIB=ON \
      -DOSQP_BUILD_DEMO_EXE=OFF \
      -DOSQP_BUILD_UNITTESTS=OFF \
      -DFETCHCONTENT_SOURCE_DIR_QDLDL="$QDLDL_DIR" \
      -DFETCHCONTENT_FULLY_DISCONNECTED=ON
cmake --build build/$QNX_ARCH/osqp -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/osqp
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- OSQP 1.0: the Operator Splitting QP solver -- convex quadratic programs (min 1/2 x'Px + q'x subject to l <= Ax <= u) with sparse matrices, by ADMM, with the built-in algebra and the QDLDL direct linear solver. The 1.0 API: osqp_setup(&solver, P, q, A, l, u, m, n, settings) on an OSQPSolver, with OSQPInt/OSQPFloat/OSQPCscMatrix in place of 0.6's c_int/c_float/csc and OSQPData; code written for 0.6 (osqp-eigen < 0.9, ROS Jazzy's MoveIt) does not compile against it unchanged -- 0.6.3 is in versions/. The C library, shared (libosqp.so) and static (libosqpstatic.a; 0.6 named it libosqp.a); its demo program and unit tests (Catch2, fetched at configure time) are not built, nor the MKL and CUDA algebra backends.
- QDLDL: 0.6 had it as a git submodule; 1.0 has CMake's FetchContent clone https://github.com/osqp/qdldl.git at tag v0.1.8 while configuring. Fetch that tag's commit here instead (checked archive, once, with the source) and hand its directory to FetchContent, so that configuring needs no network. Its objects go into libosqp itself: no separate libqdldl is built (0.6 installed libqdldl.so/.a and a qdldl CMake package; nothing here used them).
- OSQP_VERSION: the CMake files take the version from this variable (the release workflow passes it); left out, the package version file says 0.0.0. Indices stay 64-bit (OSQP_USE_LONG, the default on 64-bit targets, as 0.6's DLONG) and values double.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH osqp`.

### 5. What it installs

57 files under `/usr/local`: 1 shared-library entries, 9 headers.

```
/usr/local/lib/libosqp.so
```

The complete list is `stage/<arch>/.manifest/osqp` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa osqp
ls dists/8.0/*/ | grep '^osqp-'
```

This writes `osqp-<ver>-r0.tar.gz` (run time) and `osqp-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add osqp
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/osqp-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/osqp-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_osqp`](../../tests/src/) links osqp the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-osqp`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-osqp
/usr/local/bin/qnx-port-tests/test_osqp
```

```
== osqp ==
  ok   ...
PASS osqp
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_osqp` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_osqp`](../../tests/src/) -- a program linked against osqp the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - osqp_setup of the demo problem
   - status: solved
   - osqp_setup of the infeasible variant

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | osqp 0.6.3-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/aarch64le/osqp-0.6.3-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | osqp 0.6.3-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/aarch64le/osqp-0.6.3-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | osqp 0.6.3-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/aarch64le/osqp-0.6.3-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | osqp 1.0.0-r0 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/aarch64le/osqp-1.0.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | osqp 0.6.3-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/x86_64/osqp-0.6.3-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | osqp 0.6.3-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/osqp-0.6.3-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | osqp 0.6.3-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/osqp-0.6.3-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | osqp 1.0.0-r0 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/x86_64/osqp-1.0.0-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.0.0**. Kept from earlier: `0.6.3` ([recipe and patches](versions/0.6.3/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add osqp=<version>`), sources in `ported/osqp/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates osqp`; port one with `scripts/port-update osqp`.

<details><summary>recipe.sh</summary>

```bash
# OSQP 1.0: the Operator Splitting QP solver -- convex quadratic programs
# (min 1/2 x'Px + q'x subject to l <= Ax <= u) with sparse matrices, by ADMM,
# with the built-in algebra and the QDLDL direct linear solver. The 1.0 API:
# osqp_setup(&solver, P, q, A, l, u, m, n, settings) on an OSQPSolver, with
# OSQPInt/OSQPFloat/OSQPCscMatrix in place of 0.6's c_int/c_float/csc and
# OSQPData; code written for 0.6 (osqp-eigen < 0.9, ROS Jazzy's MoveIt)
# does not compile against it unchanged -- 0.6.3 is in versions/.
# The C library, shared (libosqp.so) and static (libosqpstatic.a; 0.6 named
# it libosqp.a); its demo program and unit tests (Catch2, fetched at
# configure time) are not built, nor the MKL and CUDA algebra backends.
VERSION=1.0.0; GIT=https://github.com/osqp/osqp.git; REF=v1.0.0
DEPS=""
BUILDSYS=cmake
# QDLDL: 0.6 had it as a git submodule; 1.0 has CMake's FetchContent clone
# https://github.com/osqp/qdldl.git at tag v0.1.8 while configuring. Fetch
# that tag's commit here instead (checked archive, once, with the source) and
# hand its directory to FetchContent, so that configuring needs no network.
# Its objects go into libosqp itself: no separate libqdldl is built (0.6
# installed libqdldl.so/.a and a qdldl CMake package; nothing here used them).
QDLDL_VERSION=0.1.8
QDLDL_COMMIT=138fdac58b9cd1c4137ff1b99152c8108a6cff5b
QDLDL_SHA256=a91dda060d9a777898c047a2898f56a76314fa0fd273f3decac7b5389414df14
QDLDL_DIR="$SRC_DIR/osqp/qdldl-$QDLDL_VERSION"
do_patch() {
  local tb="$DIST_DIR/qdldl-$QDLDL_COMMIT.tar.gz"
  [ -f "$tb" ] || curl -fsSL --retry 3 -o "$tb" "https://github.com/osqp/qdldl/archive/$QDLDL_COMMIT.tar.gz" || return 1
  echo "$QDLDL_SHA256  $tb" | sha256sum -c - || return 1
  rm -rf "$QDLDL_DIR"; mkdir -p "$QDLDL_DIR" && tar xf "$tb" -C "$QDLDL_DIR" --strip-components=1
}
# OSQP_VERSION: the CMake files take the version from this variable (the
# release workflow passes it); left out, the package version file says 0.0.0.
# Indices stay 64-bit (OSQP_USE_LONG, the default on 64-bit targets, as
# 0.6's DLONG) and values double.
CMAKE_ARGS_EXTRA=( -DOSQP_VERSION=$VERSION -DOSQP_ALGEBRA_BACKEND=builtin
                   -DOSQP_BUILD_SHARED_LIB=ON -DOSQP_BUILD_STATIC_LIB=ON
                   -DOSQP_BUILD_DEMO_EXE=OFF -DOSQP_BUILD_UNITTESTS=OFF
                   -DFETCHCONTENT_SOURCE_DIR_QDLDL="$QDLDL_DIR" -DFETCHCONTENT_FULLY_DISCONNECTED=ON )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
