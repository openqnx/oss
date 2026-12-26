# gz-cmake 5.2.0

> CMake modules and macros shared by the Gazebo (gz-*) libraries

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://github.com/gazebosim/gz-cmake.git (tag `gz-cmake5_5.2.0`) |
| Build system | CMake |
| QNX patches | 0 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_gz_cmake`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `gz-cmake` (programs, shared libraries, run-time data) and `gz-cmake-dev` (headers, pkg-config/CMake files, static libraries; needs `gz-cmake`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`gz-cmake`](https://openqnx.github.io/oss/package/x86_64/gz-cmake.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/gz-cmake.html)) · [`gz-cmake-dev`](https://openqnx.github.io/oss/package/x86_64/gz-cmake-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/gz-cmake-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add gz-cmake` (dependencies come along); one version: `apk add gz-cmake=<version>` | `apk del gz-cmake` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install gz-cmake` (dependencies first) | `oss-get remove gz-cmake` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`gz-cmake-dev` the same way, by its own name (`apk add gz-cmake-dev`, `oss-get install gz-cmake-dev`, by hand with its own file and list `gz-cmake-dev.list`); remove it before `gz-cmake`, which it needs.

```sh
# on the QNX target, as root
apk add gz-cmake gz-cmake-dev
apk add qnx-test-gz-cmake && /usr/local/bin/qnx-port-tests/test_gz_cmake    # its on-target test, from tests-8.0.6-<arch>-g
apk del gz-cmake gz-cmake-dev qnx-test-gz-cmake
```

By hand (B-2), from the release `packages-8.0.6-<arch>-g`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-g/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/gz-cmake.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/gz-cmake.list
rm var/lib/manual/gz-cmake.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild gz-cmake` performs exactly the same steps (2–5) in one command.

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
git clone --depth 1 -b gz-cmake5_5.2.0 --recurse-submodules --shallow-submodules \
    https://github.com/gazebosim/gz-cmake.git src/gz-cmake
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/gz-cmake -B build/$QNX_ARCH/gz-cmake -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DBUILD_DOCS=OFF
cmake --build build/$QNX_ARCH/gz-cmake -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/gz-cmake
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- gz-cmake: the CMake modules every Gazebo library is built with (find modules, gz_configure_project, gz_create_packages, ...). Gazebo Jetty (gz-sim 10): gz-cmake 5. Nothing is compiled; it installs CMake files only. Jetty, not Harmonic (the ROS 2 Jazzy pairing): Harmonic's gz-gui 8 and gz-sim 8 require Qt 5, and this tree has Qt 6 only; Jetty's gz-gui 10 and gz-sim 10 are on Qt 6.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH gz-cmake`.

### 5. What it installs

87 files under `/usr/local`.

The complete list is `stage/<arch>/.manifest/gz-cmake` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa gz-cmake
ls dists/8.0/*/ | grep '^gz-cmake-'
```

This writes `gz-cmake-<ver>-r0.tar.gz` (run time) and `gz-cmake-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add gz-cmake
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/gz-cmake-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/gz-cmake-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_gz_cmake`](../../tests/src/) links gz-cmake the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-gz-cmake`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-g`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-gz-cmake
/usr/local/bin/qnx-port-tests/test_gz_cmake
```

```
== gz-cmake ==
  ok   ...
PASS gz-cmake
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_gz_cmake` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_gz_cmake`](../../tests/src/) -- a program linked against gz-cmake the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - gz-utils config.hh: MAJOR.MINOR == GZ_UTILS_VERSION
   - gz-utils config.hh: VERSION_FULL == MAJOR.MINOR.PATCH
   - gz-utils config.hh: VERSION_FULL starts with VERSION
   - gz-math config.hh: version macros (9.x)
   - config.hh: GZ_MATH_VERSION_NAMESPACE is v<major>
   - inline namespace gz::math::v9 == gz::math
   - GZ_MATH_VISIBLE function resolves from libgz-math
   - GZ_UTILS_VISIBLE function resolves from libgz-utils

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gz-cmake 5.2.0-r0 | ✅ PASS | 2026-12-15 | [log](../../tests/logs/8.0.6/aarch64le/gz-cmake-5.2.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gz-cmake 5.2.0-r0 | ✅ PASS | 2026-12-15 | [log](../../tests/logs/8.0.6/x86_64/gz-cmake-5.2.0-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **5.2.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add gz-cmake=<version>`), sources in `ported/gz-cmake/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates gz-cmake`; port one with `scripts/port-update gz-cmake`.

<details><summary>recipe.sh</summary>

```bash
# gz-cmake: the CMake modules every Gazebo library is built with (find
# modules, gz_configure_project, gz_create_packages, ...). Gazebo Jetty
# (gz-sim 10): gz-cmake 5. Nothing is compiled; it installs CMake files only.
#
# Jetty, not Harmonic (the ROS 2 Jazzy pairing): Harmonic's gz-gui 8 and
# gz-sim 8 require Qt 5, and this tree has Qt 6 only; Jetty's gz-gui 10 and
# gz-sim 10 are on Qt 6.
VERSION=5.2.0; GIT=https://github.com/gazebosim/gz-cmake.git; REF=gz-cmake5_5.2.0
CMAKE_ARGS_EXTRA=( -DBUILD_DOCS=OFF )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
