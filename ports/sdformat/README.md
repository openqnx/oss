# sdformat 16.1.0

> SDFormat: parser and object model of the Simulation Description Format (worlds, models, sensors), URDF import, gz-sdf tool

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/gazebosim/sdformat.git (tag `sdformat16_16.1.0`) |
| Build system | CMake |
| QNX patches | 0 |
| Build dependencies | [`gz-cmake`](../gz-cmake/) [`gz-utils`](../gz-utils/) [`gz-math`](../gz-math/) [`tinyxml2`](../tinyxml2/) [`urdfdom`](../urdfdom/) [`urdfdom_headers`](../urdfdom_headers/) |
| Run-time dependencies | [`gz-math`](../gz-math/) [`gz-utils`](../gz-utils/) [`tinyxml2`](../tinyxml2/) [`urdfdom`](../urdfdom/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_sdformat`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `sdformat` (programs, shared libraries, run-time data) and `sdformat-dev` (headers, pkg-config/CMake files, static libraries; needs `sdformat`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`sdformat`](https://openqnx.github.io/oss/package/x86_64/sdformat.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/sdformat.html)) · [`sdformat-dev`](https://openqnx.github.io/oss/package/x86_64/sdformat-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/sdformat-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add sdformat` (dependencies come along); one version: `apk add sdformat=<version>` | `apk del sdformat` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install sdformat` (dependencies first) | `oss-get remove sdformat` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`sdformat-dev` the same way, by its own name (`apk add sdformat-dev`, `oss-get install sdformat-dev`, by hand with its own file and list `sdformat-dev.list`); remove it before `sdformat`, which it needs.

```sh
# on the QNX target, as root
apk add sdformat sdformat-dev
apk add qnx-test-sdformat && /usr/local/bin/qnx-port-tests/test_sdformat    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del sdformat sdformat-dev qnx-test-sdformat
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/sdformat.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/sdformat.list
rm var/lib/manual/sdformat.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild sdformat` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (11 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild gz-cmake gz-utils gz-math tinyxml2 urdfdom urdfdom_headers
```

<details><summary>Full build chain (11)</summary>

[`cli11`](../cli11/) [`console_bridge`](../console_bridge/) [`eigen`](../eigen/) [`fmt`](../fmt/) [`gz-cmake`](../gz-cmake/) [`gz-math`](../gz-math/) [`gz-utils`](../gz-utils/) [`spdlog`](../spdlog/) [`tinyxml2`](../tinyxml2/) [`urdfdom`](../urdfdom/) [`urdfdom_headers`](../urdfdom_headers/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b sdformat16_16.1.0 --recurse-submodules --shallow-submodules \
    https://github.com/gazebosim/sdformat.git src/sdformat
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/sdformat -B build/$QNX_ARCH/sdformat -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DBUILD_DOCS=OFF \
      -DUSE_INTERNAL_URDF=OFF \
      -DSKIP_PYBIND11=ON \
      -DPython3_EXECUTABLE=/usr/bin/python3
cmake --build build/$QNX_ARCH/sdformat -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/sdformat
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- sdformat: libsdformat, the parser and object model of SDF (Simulation Description Format), the XML format Gazebo describes worlds, models, links, joints, sensors and plugins in; reads URDF too (through urdfdom), converts between SDF versions, and the gz-sdf command-line tool (check, describe, print).
- URDF through this tree's urdfdom (USE_INTERNAL_URDF off) rather than the copy sdformat carries. The SDF descriptions (sdf/<version>/*.sdf) are embedded into the library at build time by a Python script, which runs on the build machine's python3, named explicitly: FindPython3 otherwise takes the SDP's QNX python3 (the toolchain's prefix path holds the SDP's target usr/), which cannot run here. No Python bindings (pybind11).

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH sdformat`.

### 5. What it installs

1208 files under `/usr/local`: 3 shared-library entries, 73 headers.

```
/usr/local/lib/libsdformat.so
/usr/local/lib/libsdformat.so.16
/usr/local/lib/libsdformat.so.16.1.0
```

The complete list is `stage/<arch>/.manifest/sdformat` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa sdformat
ls dists/8.0/*/ | grep '^sdformat-'
```

This writes `sdformat-<ver>-r0.tar.gz` (run time) and `sdformat-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add sdformat
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/sdformat-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/sdformat-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_sdformat`](../../tests/src/) links sdformat the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-sdformat`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-sdformat
/usr/local/bin/qnx-port-tests/test_sdformat
```

```
== sdformat ==
  ok   ...
PASS sdformat
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_sdformat` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_sdformat`](../../tests/src/) -- a program linked against sdformat the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - spec version 1.12
   - Root::LoadSdfString (no errors)
   - Root Version / WorldCount
   - World Name / Gravity
   - World Physics max_step_size
   - World Light (directional, diffuse)
   - Model counts
   - Model::CanonicalLink (first link)
   - Link inertial (mass, moments)
   - Collision box geometry
   - Visual cylinder geometry
   - Sensor (imu, update rate)
   - Link gravity default (true)
   - Joint type / parent / child
   - JointAxis xyz / limits
   - SemanticPose::Resolve (chained relative_to)
   - Model SemanticPose::Resolve to world, link pose composed
   - Frame::ResolveAttachedToBody
   - Frame pose through its attached link
   - auto inertial (sphere, density 1000)
   - duplicate link names -> errors
   - joint child that does not exist -> errors
   - malformed XML -> errors
   - SDFormat 1.6 document loads (converted)
   - Element::OriginalVersion keeps 1.6
   - ... and 6 more

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sdformat 16.1.0-r0 | ✅ PASS | 2026-12-15 | [log](../../tests/logs/8.0.6/aarch64le/sdformat-16.1.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sdformat 16.1.0-r1 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/aarch64le/sdformat-16.1.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sdformat 16.1.0-r0 | ✅ PASS | 2026-12-15 | [log](../../tests/logs/8.0.6/x86_64/sdformat-16.1.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sdformat 16.1.0-r1 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/x86_64/sdformat-16.1.0-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **16.1.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add sdformat=<version>`), sources in `ported/sdformat/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates sdformat`; port one with `scripts/port-update sdformat`.

<details><summary>recipe.sh</summary>

```bash
# sdformat: libsdformat, the parser and object model of SDF (Simulation
# Description Format), the XML format Gazebo describes worlds, models,
# links, joints, sensors and plugins in; reads URDF too (through urdfdom),
# converts between SDF versions, and the gz-sdf command-line tool (check,
# describe, print).
VERSION=16.1.0; GIT=https://github.com/gazebosim/sdformat.git; REF=sdformat16_16.1.0
DEPS="gz-cmake gz-utils gz-math tinyxml2 urdfdom urdfdom_headers"
# URDF through this tree's urdfdom (USE_INTERNAL_URDF off) rather than the
# copy sdformat carries. The SDF descriptions (sdf/<version>/*.sdf) are
# embedded into the library at build time by a Python script, which runs on
# the build machine's python3, named explicitly: FindPython3 otherwise takes
# the SDP's QNX python3 (the toolchain's prefix path holds the SDP's target
# usr/), which cannot run here. No Python bindings (pybind11).
CMAKE_ARGS_EXTRA=( -DBUILD_DOCS=OFF -DUSE_INTERNAL_URDF=OFF -DSKIP_PYBIND11=ON -DPython3_EXECUTABLE=/usr/bin/python3 )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
