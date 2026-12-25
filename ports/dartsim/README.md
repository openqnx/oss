# dartsim 6.20.6

> DART (Dynamic Animation and Robotics Toolkit): rigid-body dynamics for robotics (skeletons, constraint solver, collision through FCL/Bullet/ODE)

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/dartsim/dart.git (tag `v6.20.6`) |
| Build system | CMake |
| QNX patches | 4 |
| Build dependencies | [`eigen`](../eigen/) [`fmt`](../fmt/) [`spdlog`](../spdlog/) [`libccd`](../libccd/) [`fcl`](../fcl/) [`octomap`](../octomap/) [`assimp`](../assimp/) [`ode`](../ode/) [`bullet3`](../bullet3/) [`tinyxml2`](../tinyxml2/) [`urdfdom`](../urdfdom/) [`urdfdom_headers`](../urdfdom_headers/) [`console_bridge`](../console_bridge/) |
| Run-time dependencies | [`assimp`](../assimp/) [`bullet3`](../bullet3/) [`fcl`](../fcl/) [`fmt`](../fmt/) [`libccd`](../libccd/) [`octomap`](../octomap/) [`ode`](../ode/) [`tinyxml2`](../tinyxml2/) [`urdfdom`](../urdfdom/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_dartsim`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `dartsim` (programs, shared libraries, run-time data) and `dartsim-dev` (headers, pkg-config/CMake files, static libraries; needs `dartsim`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`dartsim`](https://openqnx.github.io/oss/package/x86_64/dartsim.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/dartsim.html)) · [`dartsim-dev`](https://openqnx.github.io/oss/package/x86_64/dartsim-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/dartsim-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add dartsim` (dependencies come along); one version: `apk add dartsim=<version>` | `apk del dartsim` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install dartsim` (dependencies first) | `oss-get remove dartsim` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`dartsim-dev` the same way, by its own name (`apk add dartsim-dev`, `oss-get install dartsim-dev`, by hand with its own file and list `dartsim-dev.list`); remove it before `dartsim`, which it needs.

```sh
# on the QNX target, as root
apk add dartsim dartsim-dev
apk add qnx-test-dartsim && /usr/local/bin/qnx-port-tests/test_dartsim    # its on-target test, from tests-8.0.6-<arch>
apk del dartsim dartsim-dev qnx-test-dartsim
```

By hand (B-2), from the release `packages-8.0.6-<arch>`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/dartsim.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/dartsim.list
rm var/lib/manual/dartsim.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild dartsim` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (14 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild eigen fmt spdlog libccd fcl octomap assimp ode bullet3 tinyxml2 urdfdom urdfdom_headers console_bridge
```

<details><summary>Full build chain (14)</summary>

[`assimp`](../assimp/) [`bullet3`](../bullet3/) [`console_bridge`](../console_bridge/) [`eigen`](../eigen/) [`fcl`](../fcl/) [`fmt`](../fmt/) [`libccd`](../libccd/) [`octomap`](../octomap/) [`ode`](../ode/) [`spdlog`](../spdlog/) [`tinyxml2`](../tinyxml2/) [`urdfdom`](../urdfdom/) [`urdfdom_headers`](../urdfdom_headers/) [`zlib`](../zlib/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b v6.20.6 --recurse-submodules --shallow-submodules \
    https://github.com/dartsim/dart.git src/dartsim
```

### 3. Apply the QNX patches

4 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/dartsim < ports/dartsim/patches/0001-qnx-platform.patch
patch -p1 -d src/dartsim < ports/dartsim/patches/0002-installed-data-paths.patch
patch -p1 -d src/dartsim < ports/dartsim/patches/0003-qnx-qcc-is-gcc.patch
patch -p1 -d src/dartsim < ports/dartsim/patches/0004-octomap-2-version-check.patch
```

**[`0001-qnx-platform.patch`](patches/0001-qnx-platform.patch)** — Treat QNX like Linux in the platform macros and the shared-library loader.

> DART stops with '#error Unsupported platform.' on QNX: dart/common/Platform.hpp knows Linux, FreeBSD, macOS and Windows only, and dart/common/SharedLibrary.{hpp,cpp} (the run-time loader behind DART's plugin support) have branches for Linux, macOS and Windows only, so on any other system the library handle type, the file name prefix and suffix and the dlopen()/dlsym()/dlerror() calls are left undefined. QNX is a POSIX system with the same <dlfcn.h> API and ELF "lib<name>.so" shared objects as Linux, so it gets the Linux branches. The same change is in qnx-ports/dart (branch qnx-v6.20.2, "QNX: Port"); its other parts there (OpenGL, ImGui, OSG GUI) are not needed because this port builds without the GUI.

Touches: `dart/common/Platform.hpp`, `dart/common/SharedLibrary.cpp`, `dart/common/SharedLibrary.hpp` · Upstream status: QNX-specific

**[`0002-installed-data-paths.patch`](patches/0002-installed-data-paths.patch)** — Point the data-path macros of the installed config header at the installed sample data.

> dart/config.hpp.in defines DART_ROOT_PATH, DART_DATA_PATH and DART_DATA_LOCAL_PATH as the source directory of the build ("@DART_SOURCE_DIR@/data/"). config.hpp is installed, and libdart-utils compiles DART_DATA_LOCAL_PATH into DartResourceRetriever, so the shipped header and library carry the path of the build machine's source tree, which never exists on a target. They now name the installed copy of the same data (<prefix>/share/doc/dart/data/, installed by the top-level CMakeLists.txt), which DART_DATA_GLOBAL_PATH already names. "dart://sample/..." URIs resolve the same way (local, then global, then $DART_DATA_PATH); only the build-tree lookup that the in-tree unit tests and examples use is gone, and this port builds neither. Not QNX-specific: any packaged DART has the same build path inside.

Touches: `dart/config.hpp.in` · Upstream status: Pending

**[`0003-qnx-qcc-is-gcc.patch`](patches/0003-qnx-qcc-is-gcc.patch)** — Give QNX's qcc (compiler ID QCC) the GCC compiler-flags branch.

> QNX's compiler driver qcc/q++ runs GCC (12.2 in SDP 8.0), but CMake identifies it as CMAKE_CXX_COMPILER_ID "QCC", so CMAKE_COMPILER_IS_GNUCXX is false and the top-level CMakeLists.txt falls through to message(SEND_ERROR "Compiler[QCC] not supported."), which stops the configure. The GCC branch is what this compiler needs: GCC's warning options (with the GCC >= 12.1 workarounds), -fPIC, and the -O3 -DNDEBUG release flags DART is built with on Linux. The only other GCC-only branch (dart/CMakeLists.txt, -march=native) belongs to DART_ENABLE_SIMD, which stays off in a cross build.

Touches: `CMakeLists.txt` · Upstream status: QNX-specific

**[`0004-octomap-2-version-check.patch`](patches/0004-octomap-2-version-check.patch)** — Find octomap 2.0: check the version after find_package, not in it.

> DARTFindoctomap.cmake asks for find_package(octomap 1.9.7 QUIET CONFIG).
> octomap 2.0's package version file is SameMinorVersion: it only accepts a
> request for 2.0.x, so the (QUIET) lookup failed and DART was configured
> without octomap -- no VoxelGridShape, silently. Look for any version and
> compare it afterwards. The file is installed with DART and runs again in
> the projects that use it.

Touches: `cmake/DARTFindoctomap.cmake` · Upstream status: Pending

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/dartsim; B=build/$QNX_ARCH/dartsim; mkdir -p $B
```

```bash
do_install() {
  DESTDIR="$STAGE" cmake --install "$B" || return 1
  local pc="$STAGE$PREFIX/lib/pkgconfig/dart.pc"
  [ -f "$pc" ] && sed -i 's|^Cflags:.*|Cflags: -I${prefix}/include|' "$pc"
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- dartsim: DART (Dynamic Animation and Robotics Toolkit), a rigid-body dynamics library for robotics -- skeletons of bodies and joints in generalized coordinates, forward/inverse dynamics, a constraint solver (contacts, joint limits, friction), collision detection through FCL (the default), Bullet, ODE or DART's own detector, and URDF/SDF/SKEL/MJCF parsers. Gazebo's default physics engine (gz-physics' dartsim plugin) is built on it. 6.20.4: gz-physics 9.6.1 (Gazebo Jetty) asks for DART >= 6.10 with the collision-bullet, collision-ode, utils and utils-urdf components, and its dartsim plugin carries code for the 6.20 series (CustomMeshShape builds a TriMesh from 6.20.0 on); 6.20.4 is the newest release of that series (bug fixes only after 6.20.2: small Bullet shapes, OctoMap ray length).
- Required: eigen, fmt, fcl (with libccd, double precision as DART requires, and octomap), assimp. The components gz-physics needs: tinyxml2 (utils), urdfdom (utils-urdf), bullet3 (collision-bullet), ode (collision-ode). spdlog is DART's logging back end when it is found, octomap gives VoxelGridShape.
- dart.pc's Cflags is the configure-time CMAKE_CXX_FLAGS, which here holds the cross toolchain's -isystem <staging>/include and the prefix-map flags with the build machine's paths. A consumer needs only the include directory.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH dartsim`.

### 5. What it installs

963 files under `/usr/local`: 15 shared-library entries, 431 headers.

```
/usr/local/lib/libdart-collision-bullet.so
/usr/local/lib/libdart-collision-bullet.so.6.20
/usr/local/lib/libdart-collision-bullet.so.6.20.6
/usr/local/lib/libdart-collision-ode.so
/usr/local/lib/libdart-collision-ode.so.6.20
/usr/local/lib/libdart-collision-ode.so.6.20.6
/usr/local/lib/libdart-utils-urdf.so
/usr/local/lib/libdart-utils-urdf.so.6.20
/usr/local/lib/libdart-utils-urdf.so.6.20.6
/usr/local/lib/libdart-utils.so
/usr/local/lib/libdart-utils.so.6.20
/usr/local/lib/libdart-utils.so.6.20.6
/usr/local/lib/libdart.so
/usr/local/lib/libdart.so.6.20
/usr/local/lib/libdart.so.6.20.6
```

The complete list is `stage/<arch>/.manifest/dartsim` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa dartsim
ls dists/8.0/*/ | grep '^dartsim-'
```

This writes `dartsim-<ver>-r0.tar.gz` (run time) and `dartsim-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add dartsim
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/dartsim-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/dartsim-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_dartsim`](../../tests/src/) links dartsim the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-dartsim`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-dartsim
/usr/local/bin/qnx-port-tests/test_dartsim
```

```
== dartsim ==
  ok   ...
PASS dartsim
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_dartsim` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_dartsim`](../../tests/src/) -- a program linked against dartsim the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - DART 6.20 headers (gz-physics 9 needs >= 6.10)
   - Skeleton with one FreeJoint body: 6 DOFs
   - BodyNode mass 2
   - SphereShape::computeInertia = 2 m r^2 / 5
   - FreeJoint::convertToPositions places the body at z = 1
   - BoxShape::computeInertia 1x2x3, m 12 = diag(13, 10, 5)
   - BoxShape volume 6
   - ShapeNode with collision and dynamics aspects holds the sphere
   - World::addSkeleton
   - 1000 steps of 1 ms: t = 1 s
   - free fall z(1 s) = 10 - 9.81e-6 * 1000 * 1001 / 2 = 5.090095
   - free fall v(1 s) = -9.81
   - no sideways drift
   - inverse dynamics: holding torque m g l sin(q)
   - forward dynamics: q'' = -m g l sin(q) / (I + m l^2)
   - mass matrix = I + m l^2
   - DartLoader::parseSkeletonString
   - URDF robot 'arm' with 2 links
   - floating root (6) + revolute (1) = 7 DOFs
   - joint 'hinge' is a RevoluteJoint
   - hinge axis x
   - hinge limits -1.5 .. 1.5
   - hinge damping 1.2, friction 2.3
   - hinge origin 0 0 1
   - tip: mass 2, COM 0 0 -0.5
   - ... and 1 more

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | dartsim 6.20.4-r0 | ✅ PASS | 2026-12-15 | [log](../../tests/logs/8.0.6/aarch64le/dartsim-6.20.4-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | dartsim 6.20.4-r1 | ✅ PASS | 2026-12-16 | [log](../../tests/logs/8.0.6/aarch64le/dartsim-6.20.4-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | dartsim 6.20.6-r0 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/dartsim-6.20.6-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | dartsim 6.20.6-r1 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/dartsim-6.20.6-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | dartsim 6.20.6-r2 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/aarch64le/dartsim-6.20.6-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | dartsim 6.20.6-r3 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/aarch64le/dartsim-6.20.6-r3.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | dartsim 6.20.4-r0 | ✅ PASS | 2026-12-15 | [log](../../tests/logs/8.0.6/x86_64/dartsim-6.20.4-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | dartsim 6.20.4-r1 | ✅ PASS | 2026-12-16 | [log](../../tests/logs/8.0.6/x86_64/dartsim-6.20.4-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | dartsim 6.20.6-r0 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/x86_64/dartsim-6.20.6-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | dartsim 6.20.6-r1 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/x86_64/dartsim-6.20.6-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | dartsim 6.20.6-r2 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/x86_64/dartsim-6.20.6-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | dartsim 6.20.6-r3 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/x86_64/dartsim-6.20.6-r3.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **6.20.6**. Kept from earlier: `6.20.4` ([recipe and patches](versions/6.20.4/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add dartsim=<version>`), sources in `ported/dartsim/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates dartsim`; port one with `scripts/port-update dartsim`.

<details><summary>recipe.sh</summary>

```bash
# dartsim: DART (Dynamic Animation and Robotics Toolkit), a rigid-body
# dynamics library for robotics -- skeletons of bodies and joints in
# generalized coordinates, forward/inverse dynamics, a constraint solver
# (contacts, joint limits, friction), collision detection through FCL (the
# default), Bullet, ODE or DART's own detector, and URDF/SDF/SKEL/MJCF
# parsers. Gazebo's default physics engine (gz-physics' dartsim plugin)
# is built on it.
# 6.20.4: gz-physics 9.6.1 (Gazebo Jetty) asks for DART >= 6.10 with the
# collision-bullet, collision-ode, utils and utils-urdf components, and its
# dartsim plugin carries code for the 6.20 series (CustomMeshShape builds a
# TriMesh from 6.20.0 on); 6.20.4 is the newest release of that series
# (bug fixes only after 6.20.2: small Bullet shapes, OctoMap ray length).
VERSION=6.20.6; GIT=https://github.com/dartsim/dart.git; REF=v6.20.6
# Required: eigen, fmt, fcl (with libccd, double precision as DART requires,
# and octomap), assimp. The components gz-physics needs: tinyxml2 (utils),
# urdfdom (utils-urdf), bullet3 (collision-bullet), ode (collision-ode).
# spdlog is DART's logging back end when it is found, octomap gives
# VoxelGridShape.
DEPS="eigen fmt spdlog libccd fcl octomap assimp ode bullet3 tinyxml2 urdfdom urdfdom_headers console_bridge"
CMAKE_ARGS_EXTRA=(
  # The libraries and their CMake/pkg-config files only. Upstream's unit
  # tests, examples and tutorials are programs for the build machine's
  # test runner or need the OSG GUI; tests/src/test_dartsim.cpp tests the
  # library on the target instead.
  -DBUILD_TESTING=OFF -DDART_BUILD_EXAMPLES=OFF -DDART_BUILD_TUTORIALS=OFF
  # No GUI: dart-gui-osg needs OpenSceneGraph (not ported) and a display,
  # and the bundled ImGui it uses would be downloaded during configure
  # (DART_SKIP_OPENGL skips the dart-external-imgui component, which only
  # the GUI uses). Simulation, collision and parsing need no GUI.
  -DDART_BUILD_GUI_OSG=OFF -DDART_SKIP_OPENGL=ON
  # No dartpy (the Python bindings): a separate python3 extension module
  # built with pybind11; nothing here asks for it yet.
  # Python3 is only looked for to build dartpy, and FindPython3 would pick
  # up the SDP's QNX python3 (see gz-msgs). (Doxygen is left alone: the API
  # docs are a separate "docs" target, never built by default, and DART's
  # check macro fails when Doxygen's find_package is switched off.)
  -DDART_BUILD_DARTPY=OFF -DCMAKE_DISABLE_FIND_PACKAGE_Python3=ON
  # The tree's own ODE, Bullet and fmt instead of the copies DART would
  # download and build (DART's defaults already, stated here because a
  # download during the build is never wanted).
  -DDART_USE_SYSTEM_ODE=ON -DDART_USE_SYSTEM_BULLET=ON -DDART_USE_SYSTEM_FMT=ON
  # Release builds turn every warning into an error; GCC 12 (qcc) warns
  # where upstream's CI compilers do not.
  -DDART_TREAT_WARNINGS_AS_ERRORS=OFF
  # No -march=native: the build machine is not the target.
  -DDART_ENABLE_SIMD=OFF
  # Never unload the DART libraries (DF_1_NODELETE). DART keeps scratch
  # buffers in thread_local objects with destructors (constraint solver,
  # FCL/ODE detectors, profiler). A program that dlopen()s DART through a
  # plugin (gz-physics' dartsim engine, loaded by gz-plugin) and dlclose()s it
  # again before it exits died with SIGSEGV at exit on QNX 8.0.6: the
  # thread's TLS destructors still point into the unmapped libraries. glibc
  # keeps a library loaded while destructors of its thread_local objects are
  # pending; QNX's loader does not, so DART stays loaded once it is loaded.
  # A release-configuration flag, added to the toolchain's own linker flags.
  -DCMAKE_SHARED_LINKER_FLAGS_RELEASE=-Wl,-z,nodelete
)
# dart.pc's Cflags is the configure-time CMAKE_CXX_FLAGS, which here holds the
# cross toolchain's -isystem <staging>/include and the prefix-map flags with
# the build machine's paths. A consumer needs only the include directory.
do_install() {
  DESTDIR="$STAGE" cmake --install "$B" || return 1
  local pc="$STAGE$PREFIX/lib/pkgconfig/dart.pc"
  [ -f "$pc" ] && sed -i 's|^Cflags:.*|Cflags: -I${prefix}/include|' "$pc"
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
