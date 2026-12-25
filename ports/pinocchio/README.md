# pinocchio 4.2.0

> Rigid body dynamics library (kinematics, RNEA, CRBA, ABA, URDF models) on Eigen

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/stack-of-tasks/pinocchio.git (tag `v4.2.0`) |
| Build system | CMake |
| QNX patches | 0 |
| Build dependencies | [`eigen`](../eigen/) [`boost`](../boost/) [`urdfdom`](../urdfdom/) [`urdfdom_headers`](../urdfdom_headers/) [`console_bridge`](../console_bridge/) [`tinyxml2`](../tinyxml2/) |
| Run-time dependencies | [`boost`](../boost/) [`urdfdom`](../urdfdom/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_pinocchio`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `pinocchio` (programs, shared libraries, run-time data) and `pinocchio-dev` (headers, pkg-config/CMake files, static libraries; needs `pinocchio`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`pinocchio`](https://openqnx.github.io/oss/package/x86_64/pinocchio.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/pinocchio.html)) · [`pinocchio-dev`](https://openqnx.github.io/oss/package/x86_64/pinocchio-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/pinocchio-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add pinocchio` (dependencies come along); one version: `apk add pinocchio=<version>` | `apk del pinocchio` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install pinocchio` (dependencies first) | `oss-get remove pinocchio` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`pinocchio-dev` the same way, by its own name (`apk add pinocchio-dev`, `oss-get install pinocchio-dev`, by hand with its own file and list `pinocchio-dev.list`); remove it before `pinocchio`, which it needs.

```sh
# on the QNX target, as root
apk add pinocchio pinocchio-dev
apk add qnx-test-pinocchio && /usr/local/bin/qnx-port-tests/test_pinocchio    # its on-target test, from tests-8.0.6-<arch>-p
apk del pinocchio pinocchio-dev qnx-test-pinocchio
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/pinocchio.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/pinocchio.list
rm var/lib/manual/pinocchio.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild pinocchio` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (13 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild eigen boost urdfdom urdfdom_headers console_bridge tinyxml2
```

<details><summary>Full build chain (13)</summary>

[`boost`](../boost/) [`bzip2`](../bzip2/) [`console_bridge`](../console_bridge/) [`eigen`](../eigen/) [`gettext`](../gettext/) [`libiconv`](../libiconv/) [`libunistring`](../libunistring/) [`ncurses`](../ncurses/) [`tinyxml2`](../tinyxml2/) [`urdfdom`](../urdfdom/) [`urdfdom_headers`](../urdfdom_headers/) [`xz`](../xz/) [`zlib`](../zlib/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b v4.2.0 --recurse-submodules --shallow-submodules \
    https://github.com/stack-of-tasks/pinocchio.git src/pinocchio
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_build`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/pinocchio; B=build/$QNX_ARCH/pinocchio; mkdir -p $B
```

```bash
do_build() { cmake --build "$B" -j2; }
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- pinocchio: rigid body dynamics for poly-articulated systems (forward kinematics, Jacobians, RNEA, CRBA, ABA and their analytical derivatives) on Eigen, with a URDF parser built on urdfdom. Built: the C++ libraries (pinocchio_default, pinocchio_parsers and the pinocchio umbrella target) and the headers. Left out: the Python bindings (need eigenpy and a target Python build of Boost.Python), collision support (BUILD_WITH_COLLISION_SUPPORT needs coal/hpp-fcl, which is not ported here and would be a port of its own), SDF, CasADi/CppAD/autodiff, OpenMP, examples, utils, tests and benchmarks.
- The explicit template instantiations of the main library need 2-3 GB of memory per compiler process: two jobs, not one per core.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH pinocchio`.

### 5. What it installs

702 files under `/usr/local`: 6 shared-library entries, 688 headers.

```
/usr/local/lib/libpinocchio_default.so
/usr/local/lib/libpinocchio_default.so.4.2.0
/usr/local/lib/libpinocchio_parsers.so
/usr/local/lib/libpinocchio_parsers.so.4.2.0
/usr/local/lib/libpinocchio_visualizers.so
/usr/local/lib/libpinocchio_visualizers.so.4.2.0
```

The complete list is `stage/<arch>/.manifest/pinocchio` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa pinocchio
ls dists/8.0/*/ | grep '^pinocchio-'
```

This writes `pinocchio-<ver>-r0.tar.gz` (run time) and `pinocchio-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add pinocchio
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/pinocchio-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/pinocchio-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_pinocchio`](../../tests/src/) links pinocchio the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-pinocchio`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-p`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-pinocchio
/usr/local/bin/qnx-port-tests/test_pinocchio
```

```
== pinocchio ==
  ok   ...
PASS pinocchio
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_pinocchio` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_pinocchio`](../../tests/src/) -- a program linked against pinocchio the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - pinocchio 4.2.0
   - model dimensions
   - joint lookup by name
   - kinematic tree
   - total mass
   - tip frame exists
   - FK: shoulder at the origin
   - FK: elbow position
   - FK: tip position
   - FK: tip orientation
   - FK: q = 0 hangs straight down
   - FK: q1 = pi/2 is horizontal
   - tip Jacobian (LOCAL_WORLD_ALIGNED)
   - frame velocity = J * v
   - centre of mass
   - potential energy
   - RNEA: no torque hanging at rest
   - RNEA: static torque held horizontal
   - free flyer: nq = 7, nv = 6
   - free flyer: neutral configuration
   - free flyer: integrate a translation
   - free flyer: integrate a quarter turn about Z
   - free flyer: difference inverts integrate
   - URDF: string parsed
   - URDF: robot name
   - ... and 8 more

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | pinocchio 3.9.0-r0 | ✅ PASS | 2026-11-13 | [log](../../tests/logs/aarch64le/pinocchio-3.9.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | pinocchio 3.9.0-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/pinocchio-3.9.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | pinocchio 3.9.0-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/aarch64le/pinocchio-3.9.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | pinocchio 3.9.0-r2 | ✅ PASS | 2026-12-08 | [log](../../tests/logs/8.0.6/aarch64le/pinocchio-3.9.0-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | pinocchio 4.1.0-r0 | ✅ PASS | 2026-12-22 | [log](../../tests/logs/8.0.6/aarch64le/pinocchio-4.1.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | pinocchio 4.1.0-r1 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/aarch64le/pinocchio-4.1.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | pinocchio 4.2.0-r0 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/aarch64le/pinocchio-4.2.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | pinocchio 4.2.0-r1 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/aarch64le/pinocchio-4.2.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | pinocchio 3.9.0-r0 | ✅ PASS | 2026-11-13 | [log](../../tests/logs/x86_64/pinocchio-3.9.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | pinocchio 3.9.0-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/pinocchio-3.9.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | pinocchio 3.9.0-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/pinocchio-3.9.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | pinocchio 3.9.0-r2 | ✅ PASS | 2026-12-08 | [log](../../tests/logs/8.0.6/x86_64/pinocchio-3.9.0-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | pinocchio 4.1.0-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/x86_64/pinocchio-4.1.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | pinocchio 4.1.0-r1 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/x86_64/pinocchio-4.1.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | pinocchio 4.2.0-r0 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/x86_64/pinocchio-4.2.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | pinocchio 4.2.0-r1 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/x86_64/pinocchio-4.2.0-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **4.2.0**. Kept from earlier: `3.9.0` ([recipe and patches](versions/3.9.0/)), `4.1.0` ([recipe and patches](versions/4.1.0/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add pinocchio=<version>`), sources in `ported/pinocchio/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates pinocchio`; port one with `scripts/port-update pinocchio`.

<details><summary>recipe.sh</summary>

```bash
# pinocchio: rigid body dynamics for poly-articulated systems (forward
# kinematics, Jacobians, RNEA, CRBA, ABA and their analytical derivatives) on
# Eigen, with a URDF parser built on urdfdom.
#
# Built: the C++ libraries (pinocchio_default, pinocchio_parsers and the
# pinocchio umbrella target) and the headers.
# Left out: the Python bindings (need eigenpy and a target Python build of
# Boost.Python), collision support (BUILD_WITH_COLLISION_SUPPORT needs
# coal/hpp-fcl, which is not ported here and would be a port of its own),
# SDF, CasADi/CppAD/autodiff, OpenMP, examples, utils, tests and benchmarks.
VERSION=4.2.0; GIT=https://github.com/stack-of-tasks/pinocchio.git; REF=v4.2.0
DEPS="eigen boost urdfdom urdfdom_headers console_bridge tinyxml2"
BUILDSYS=cmake
CMAKE_ARGS_EXTRA=( -DBUILD_SHARED_LIBS=ON -DBUILD_TESTING=OFF
                   -DBUILD_PYTHON_INTERFACE=OFF -DBUILD_WITH_LIBPYTHON=OFF
                   -DBUILD_EXAMPLES=OFF -DBUILD_UTILS=OFF -DBUILD_BENCHMARK=OFF
                   -DBUILD_WITH_URDF_SUPPORT=ON -DBUILD_WITH_SDF_SUPPORT=OFF
                   -DBUILD_WITH_COLLISION_SUPPORT=OFF
                   -DBUILD_WITH_OPENMP_SUPPORT=OFF
                   -DINSTALL_DOCUMENTATION=OFF -DBUILD_DOCUMENTATION=OFF )
# The explicit template instantiations of the main library need 2-3 GB of
# memory per compiler process: two jobs, not one per core.
do_build() { cmake --build "$B" -j2; }
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
