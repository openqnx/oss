# vulkanscenegraph 1.1.18

> Vulkan scene graph library for real-time 3D graphics, in C++

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/vsg-dev/VulkanSceneGraph.git (tag `v1.1.18`) |
| Build system | CMake |
| QNX patches | 1 |
| Build dependencies | [`glslang`](../glslang/) [`spirv-tools`](../spirv-tools/) |
| Run-time dependencies | [`glslang`](../glslang/) [`spirv-tools`](../spirv-tools/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_vulkanscenegraph`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `vulkanscenegraph` (programs, shared libraries, run-time data) and `vulkanscenegraph-dev` (headers, pkg-config/CMake files, static libraries; needs `vulkanscenegraph`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`vulkanscenegraph`](https://openqnx.github.io/oss/package/x86_64/vulkanscenegraph.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/vulkanscenegraph.html)) · [`vulkanscenegraph-dev`](https://openqnx.github.io/oss/package/x86_64/vulkanscenegraph-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/vulkanscenegraph-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add vulkanscenegraph` (dependencies come along); one version: `apk add vulkanscenegraph=<version>` | `apk del vulkanscenegraph` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install vulkanscenegraph` (dependencies first) | `oss-get remove vulkanscenegraph` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`vulkanscenegraph-dev` the same way, by its own name (`apk add vulkanscenegraph-dev`, `oss-get install vulkanscenegraph-dev`, by hand with its own file and list `vulkanscenegraph-dev.list`); remove it before `vulkanscenegraph`, which it needs.

```sh
# on the QNX target, as root
apk add vulkanscenegraph vulkanscenegraph-dev
apk add qnx-test-vulkanscenegraph && /usr/local/bin/qnx-port-tests/test_vulkanscenegraph    # its on-target test, from tests-8.0.6-<arch>-s-z
apk del vulkanscenegraph vulkanscenegraph-dev qnx-test-vulkanscenegraph
```

By hand (B-2), from the release `packages-8.0.6-<arch>-s-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-s-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/vulkanscenegraph.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/vulkanscenegraph.list
rm var/lib/manual/vulkanscenegraph.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild vulkanscenegraph` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (3 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild glslang spirv-tools
```

<details><summary>Full build chain (3)</summary>

[`glslang`](../glslang/) [`spirv-headers`](../spirv-headers/) [`spirv-tools`](../spirv-tools/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b v1.1.18 --recurse-submodules --shallow-submodules \
    https://github.com/vsg-dev/VulkanSceneGraph.git src/vulkanscenegraph
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/vulkanscenegraph < ports/vulkanscenegraph/patches/0001-qnx-screen-windows.patch
```

**[`0001-qnx-screen-windows.patch`](patches/0001-qnx-screen-windows.patch)** — QNX support: windows on QNX Screen

> qnx-v1.1.16, commits 4bb1954 "QNX: Port with screen windowing" and c97bf61
> "Invert vertical mouse wheel" by Ethan Leir, BlackBerry Limited; MIT), applied
> to 1.1.18 unchanged:
> - vsg::Window::create() makes a QNX Screen window with a Vulkan surface
>   (VK_QNX_screen_surface) and turns Screen's keyboard, pointer and touch events
>   into vsg events.
> - vsg::setAffinity() does nothing, as on Android: threads run on all processors.

Touches: `CMakeLists.txt`, `include/vsg/platform/qnx/QNX_Window.h`, `src/vsg/CMakeLists.txt`, `src/vsg/platform/qnx/QNX_Window.cpp`, `src/vsg/threading/Affinity.cpp` · Upstream status: QNX-specific (carried in the qnx-ports fork)

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/vulkanscenegraph -B build/$QNX_ARCH/vulkanscenegraph -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DBUILD_SHARED_LIBS=ON \
      -DVSG_SUPPORTS_ShaderCompiler=ON \
      -DVSG_SUPPORTS_ShaderOptimizer=ON \
      -DVSG_SUPPORTS_Windowing=ON
cmake --build build/$QNX_ARCH/vulkanscenegraph -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/vulkanscenegraph
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- VulkanSceneGraph: a scene graph on Vulkan (the successor of OpenSceneGraph's design), with windows on QNX Screen. It needs a Vulkan driver on the target; there is no software fallback. The scene graph itself, the maths, reading and writing .vsgt/.vsgb files and the GLSL compiler work without a device.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH vulkanscenegraph`.

### 5. What it installs

319 files under `/usr/local`: 3 shared-library entries, 309 headers.

```
/usr/local/lib/libvsg.so
/usr/local/lib/libvsg.so.1.1.18
/usr/local/lib/libvsg.so.18
```

The complete list is `stage/<arch>/.manifest/vulkanscenegraph` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa vulkanscenegraph
ls dists/8.0/*/ | grep '^vulkanscenegraph-'
```

This writes `vulkanscenegraph-<ver>-r0.tar.gz` (run time) and `vulkanscenegraph-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add vulkanscenegraph
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/vulkanscenegraph-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/vulkanscenegraph-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_vulkanscenegraph`](../../tests/src/) links vulkanscenegraph the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-vulkanscenegraph`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-s-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-vulkanscenegraph
/usr/local/bin/qnx-port-tests/test_vulkanscenegraph
```

```
== vulkanscenegraph ==
  ok   ...
PASS vulkanscenegraph
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_vulkanscenegraph` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_vulkanscenegraph`](../../tests/src/) -- a program linked against vulkanscenegraph the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - translate * rotate: (1,0,0) -> (1,3,3)
   - inverse matrix
   - quaternion rotation
   - visitor: 1 group, 3 transforms
   - bounds (-1,-1,0) to (21,1,0)
   - shader compiler is built in
   - GLSL compute shader compiled to SPIR-V
   - a wrong shader is refused
   - 50 operations on 3 threads

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | vulkanscenegraph 1.1.18-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/aarch64le/vulkanscenegraph-1.1.18-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | vulkanscenegraph 1.1.18-r0 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/vulkanscenegraph-1.1.18-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | vulkanscenegraph 1.1.18-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/vulkanscenegraph-1.1.18-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | vulkanscenegraph 1.1.18-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/vulkanscenegraph-1.1.18-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.1.18**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add vulkanscenegraph=<version>`), sources in `ported/vulkanscenegraph/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates vulkanscenegraph`; port one with `scripts/port-update vulkanscenegraph`.

<details><summary>recipe.sh</summary>

```bash
# VulkanSceneGraph: a scene graph on Vulkan (the successor of OpenSceneGraph's
# design), with windows on QNX Screen. It needs a Vulkan driver on the target;
# there is no software fallback. The scene graph itself, the maths, reading and
# writing .vsgt/.vsgb files and the GLSL compiler work without a device.
VERSION=1.1.18; GIT=https://github.com/vsg-dev/VulkanSceneGraph.git; REF=v1.1.18
DEPS="glslang spirv-tools"
BUILDSYS=cmake
CMAKE_ARGS_EXTRA=( -DBUILD_SHARED_LIBS=ON -DVSG_SUPPORTS_ShaderCompiler=ON
                   -DVSG_SUPPORTS_ShaderOptimizer=ON -DVSG_SUPPORTS_Windowing=ON )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
