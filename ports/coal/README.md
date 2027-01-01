# coal 3.0.4

> Collision detection and distance computation library (successor of hpp-fcl)

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/coal-library/coal.git (tag `v3.0.4`) |
| Build system | CMake |
| QNX patches | 1 |
| Build dependencies | [`eigen`](../eigen/) [`boost`](../boost/) [`assimp`](../assimp/) [`octomap`](../octomap/) [`qhull`](../qhull/) [`zlib`](../zlib/) |
| Run-time dependencies | [`assimp`](../assimp/) [`boost`](../boost/) [`octomap`](../octomap/) [`qhull`](../qhull/) [`zlib`](../zlib/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_coal`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `coal` (programs, shared libraries, run-time data) and `coal-dev` (headers, pkg-config/CMake files, static libraries; needs `coal`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`coal`](https://openqnx.github.io/oss/package/x86_64/coal.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/coal.html)) · [`coal-dev`](https://openqnx.github.io/oss/package/x86_64/coal-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/coal-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add coal` (dependencies come along); one version: `apk add coal=<version>` | `apk del coal` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install coal` (dependencies first) | `oss-get remove coal` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`coal-dev` the same way, by its own name (`apk add coal-dev`, `oss-get install coal-dev`, by hand with its own file and list `coal-dev.list`); remove it before `coal`, which it needs.

```sh
# on the QNX target, as root
apk add coal coal-dev
apk add qnx-test-coal && /usr/local/bin/qnx-port-tests/test_coal    # its on-target test, from tests-8.0.6-<arch>
apk del coal coal-dev qnx-test-coal
```

By hand (B-2), from the release `packages-8.0.6-<arch>`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/coal.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/coal.list
rm var/lib/manual/coal.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild coal` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (12 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild eigen boost assimp octomap qhull zlib
```

<details><summary>Full build chain (12)</summary>

[`assimp`](../assimp/) [`boost`](../boost/) [`bzip2`](../bzip2/) [`eigen`](../eigen/) [`gettext`](../gettext/) [`libiconv`](../libiconv/) [`libunistring`](../libunistring/) [`ncurses`](../ncurses/) [`octomap`](../octomap/) [`qhull`](../qhull/) [`xz`](../xz/) [`zlib`](../zlib/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b v3.0.4 --recurse-submodules --shallow-submodules \
    https://github.com/coal-library/coal.git src/coal
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/coal < ports/coal/patches/0001-accept-octomap-2.patch
```

**[`0001-accept-octomap-2.patch`](patches/0001-accept-octomap-2.patch)** — coal: accept OctoMap 2

> The OctoMap dependency is asked for as version 1.8.0. OctoMap's package
> version file only accepts requests of its own major version, so OctoMap
> 2.0 is refused ("not compatible with requested version 1.8.0") and coal is
> built without octree support, silently. The version is no longer part of
> the request; the pkg-config requirement "octomap >= 1.8" stays, and the
> octree code already asks for the OctoMap version where it matters
> (OCTOMAP_VERSION_AT_LEAST).

Touches: `CMakeLists.txt` · Upstream status: Pending

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/coal -B build/$QNX_ARCH/coal -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DBUILD_SHARED_LIBS=ON \
      -DBUILD_PYTHON_INTERFACE=OFF \
      -DCOAL_HAS_QHULL=ON \
      -DCOAL_BACKWARD_COMPATIBILITY_WITH_HPP_FCL=OFF \
      -DCOAL_ENABLE_LOGGING=OFF \
      -DINSTALL_DOCUMENTATION=OFF \
      -DBUILD_DOCUMENTATION=OFF
cmake --build build/$QNX_ARCH/coal -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/coal
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- Coal (the successor of hpp-fcl, itself a fork of FCL): collision detection and distance computation between geometric shapes -- boxes, spheres, capsules, cylinders, cones, ellipsoids, convex polytopes, half spaces, planes, triangle meshes in bounding volume hierarchies, height fields and octrees -- with GJK/EPA, contact patches, broad-phase managers and serialization. Pinocchio's collision support and motion planners build on it. Built: libcoal with the headers, the CMake package and coal.pc. With: OctoMap octrees (found when ports/octomap is staged), Qhull convex hulls (ConvexBase::convexHull; libqhull_r, with Qhull's C++ classes linked in statically), mesh loading through Assimp. Left out: the Python bindings (need eigenpy and a target Python build of Boost.Python), the hpp-fcl compatibility headers (COAL_BACKWARD_COMPATIBILITY_WITH_HPP_FCL), logging through Boost.Log, the documentation and the tests. The jrl-cmakemodules build scripts are the "cmake" git submodule, cloned with the source.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH coal`.

### 5. What it installs

135 files under `/usr/local`: 2 shared-library entries, 124 headers.

```
/usr/local/lib/libcoal.so
/usr/local/lib/libcoal.so.3.0.4
```

The complete list is `stage/<arch>/.manifest/coal` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa coal
ls dists/8.0/*/ | grep '^coal-'
```

This writes `coal-<ver>-r0.tar.gz` (run time) and `coal-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add coal
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/coal-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/coal-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_coal`](../../tests/src/) links coal the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-coal`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-coal
/usr/local/bin/qnx-port-tests/test_coal
```

```
== coal ==
  ok   ...
PASS coal
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_coal` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_coal`](../../tests/src/) -- a program linked against coal the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - version 3.0.4
   - volumes: box 8, sphere 4pi/3, cylinder 2pi, cone pi, ellipsoid 8pi, capsule pi/2 + pi/6
   - local bounding boxes: box and sphere +-1, capsule up to (0.5, 0.5, 1.5)
   - node types
   - box inertia for unit density: 16/3 on the diagonal
   - two unit spheres 5 apart: distance 3, witness points (1,0,0) and (4,0,0), normal +x
   - two boxes of side 2, 3.5 apart in y: distance 1.5, normal +y
   - sphere to a box edge: distance sqrt(13) - 1, witness on the edge x=2, y=3
   - capsules (radius 0.5, length 2): side by side 3 apart = 2, end to end 4.5 apart = 1.5
   - sphere and box above the half space z<=0: 2 and 3; sphere below the plane z=0: 2
   - overlapping spheres: signed distance -0.5
   - spheres 1.5 apart collide: depth -0.5, normal +x, contact position (0.75,0,0)
   - spheres 2.5 apart do not collide
   - with a security margin of 0.6 they do, with 0.4 they do not
   - boxes 1.8 apart in x collide: depth -0.2, normal +x
   - boxes 2.2 apart do not
   - a box turned 45 degrees reaches sqrt 2 along x: touches a small sphere at 1.3, distance to one at 2 is 2 - sqrt 2 - 0.1
   - ComputeCollision and ComputeDistance functors: box-sphere collide at 1.5, distance 2 at 4
   - a cube mesh: 8 vertices, 12 triangles, a hierarchy of bounding volumes
   - its volume is 8 and its centre of mass the origin
   - mesh to sphere: distance 2 at 4; collide at 1.9, not at 2.1
   - mesh to mesh: distance 3 at 5; collide when shifted (1.5,1.5,1.5), not at 2.5
   - the convex hull of the cube's corners and three inner points has 8 vertices
   - the hull behaves as the cube: distance 2 to a sphere at y=4, collision at 1.9, distance 3 to a box at z=-5
   - MeshLoader reads an OBJ file of the cube (assimp): 12 triangles
   - ... and 7 more

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | coal 3.0.4-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/coal-3.0.4-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | coal 3.0.4-r1 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/coal-3.0.4-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | coal 3.0.4-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/coal-3.0.4-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | coal 3.0.4-r1 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/coal-3.0.4-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **3.0.4**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add coal=<version>`), sources in `ported/coal/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates coal`; port one with `scripts/port-update coal`.

<details><summary>recipe.sh</summary>

```bash
# Coal (the successor of hpp-fcl, itself a fork of FCL): collision detection
# and distance computation between geometric shapes -- boxes, spheres,
# capsules, cylinders, cones, ellipsoids, convex polytopes, half spaces,
# planes, triangle meshes in bounding volume hierarchies, height fields and
# octrees -- with GJK/EPA, contact patches, broad-phase managers and
# serialization. Pinocchio's collision support and motion planners build on
# it.
#
# Built: libcoal with the headers, the CMake package and coal.pc.
# With: OctoMap octrees (found when ports/octomap is staged), Qhull convex
# hulls (ConvexBase::convexHull; libqhull_r, with Qhull's C++ classes linked
# in statically), mesh loading through Assimp.
# Left out: the Python bindings (need eigenpy and a target Python build of
# Boost.Python), the hpp-fcl compatibility headers
# (COAL_BACKWARD_COMPATIBILITY_WITH_HPP_FCL), logging through Boost.Log,
# the documentation and the tests.
# The jrl-cmakemodules build scripts are the "cmake" git submodule, cloned
# with the source.
VERSION=3.0.4; GIT=https://github.com/coal-library/coal.git; REF=v3.0.4
DEPS="eigen boost assimp octomap qhull zlib"
BUILDSYS=cmake
CMAKE_ARGS_EXTRA=( -DBUILD_SHARED_LIBS=ON -DBUILD_PYTHON_INTERFACE=OFF
                   -DCOAL_HAS_QHULL=ON
                   -DCOAL_BACKWARD_COMPATIBILITY_WITH_HPP_FCL=OFF
                   -DCOAL_ENABLE_LOGGING=OFF
                   -DINSTALL_DOCUMENTATION=OFF -DBUILD_DOCUMENTATION=OFF )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
