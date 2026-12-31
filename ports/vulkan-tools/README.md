# vulkan-tools 1.4.370.0

> Vulkan utilities: vulkaninfo, the vkcube demos and a mock driver

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://github.com/KhronosGroup/Vulkan-Tools.git (tag `vulkan-sdk-1.4.370.0`) |
| Build system | CMake |
| QNX patches | 3 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_vulkan_tools`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `vulkan-tools`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`vulkan-tools`](https://openqnx.github.io/oss/package/x86_64/vulkan-tools.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/vulkan-tools.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add vulkan-tools` (dependencies come along); one version: `apk add vulkan-tools=<version>` | `apk del vulkan-tools` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install vulkan-tools` (dependencies first) | `oss-get remove vulkan-tools` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-vulkan-tools && /usr/local/bin/qnx-port-tests/test_vulkan_tools    # its on-target test, from tests-8.0.6-<arch>-s-z
apk del vulkan-tools qnx-test-vulkan-tools
```

By hand (B-2), from the release `packages-8.0.6-<arch>-s-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-s-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/vulkan-tools.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/vulkan-tools.list
rm var/lib/manual/vulkan-tools.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild vulkan-tools` performs exactly the same steps (2–5) in one command.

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
git clone --depth 1 -b vulkan-sdk-1.4.370.0 --recurse-submodules --shallow-submodules \
    https://github.com/KhronosGroup/Vulkan-Tools.git src/vulkan-tools
```

### 3. Apply the QNX patches

3 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/vulkan-tools < ports/vulkan-tools/patches/0001-vulkaninfo-qnx-screen-surface.patch
patch -p1 -d src/vulkan-tools < ports/vulkan-tools/patches/0002-vkcube-qnx-screen-platform.patch
patch -p1 -d src/vulkan-tools < ports/vulkan-tools/patches/0003-mock-icd-qnx-platform.patch
```

**[`0001-vulkaninfo-qnx-screen-surface.patch`](patches/0001-vulkaninfo-qnx-screen-surface.patch)** — vulkaninfo: build the QNX Screen surface code on QNX

> vulkaninfo has the code for QNX Screen surfaces (VK_QNX_screen_surface:
> AppCreateScreenWindow, AppCreateScreenSurface in vulkaninfo.h), but the
> CMake build never defines VK_USE_PLATFORM_SCREEN_QNX, so on QNX the
> surface sections (formats, present modes, capabilities) would be left out.
> Define it for QNX and link libscreen, which that code calls. The Vulkan
> loader itself is still opened at run time, as on every other system.

Touches: `vulkaninfo/CMakeLists.txt` · Upstream status: Pending

**[`0002-vkcube-qnx-screen-platform.patch`](patches/0002-vkcube-qnx-screen-platform.patch)** — vkcube: QNX as a platform (QNX Screen window system)

> cube/CMakeLists.txt stops with "Unsupported Platform!" for every system
> that is not Windows, Android, Apple, Linux or a BSD, although cube.c and
> cube.cpp carry a QNX Screen window and event loop (--wsi qnx). Add QNX:
> define VK_USE_PLATFORM_SCREEN_QNX, link libscreen and libm, and build
> vkcube from the same sources as on Linux. vkcubepp already takes the
> generic branch. VK_KHR_display (--wsi display) stays on as upstream's
> default; the desktop entry and icon are not installed (upstream installs
> them on Linux and the BSDs only).

Touches: `cube/CMakeLists.txt` · Upstream status: Pending

**[`0003-mock-icd-qnx-platform.patch`](patches/0003-mock-icd-qnx-platform.patch)** — mock ICD: build on QNX, with the QNX Screen extensions

> icd/CMakeLists.txt also ends in "Unsupported Platform!" on QNX. Build the
> mock driver there with VK_USE_PLATFORM_SCREEN_QNX, so that it offers
> VK_QNX_screen_surface and VK_QNX_external_memory_screen_buffer (the
> generated code has both behind that macro) like a QNX driver does.

Touches: `icd/CMakeLists.txt` · Upstream status: Pending

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/vulkan-tools; B=build/$QNX_ARCH/vulkan-tools; mkdir -p $B
```

```bash
do_patch() {
  git clone -q --depth 1 --branch "$VULKAN_HEADERS_REF" "$VULKAN_HEADERS_GIT" "$SRCROOT/external/Vulkan-Headers"
}
```

```bash
do_configure() {
  # Vulkan-Headers: header-only, installed inside the build directory.
  local vh="$B/vulkan-headers"
  cmake -S "$SRCROOT/external/Vulkan-Headers" -B "$vh/build" -G Ninja \
    -DCMAKE_TOOLCHAIN_FILE="$TOOLCHAIN_DIR/qnx-$arch.cmake" \
    -DCMAKE_INSTALL_PREFIX="$vh/install" \
    -DVULKAN_HEADERS_ENABLE_INSTALL=ON -DVULKAN_HEADERS_ENABLE_TESTS=OFF \
    -DVULKAN_HEADERS_ENABLE_MODULE=OFF || return 1
  cmake --install "$vh/build" || return 1
  # -I for those headers: the toolchain file puts the SDP's include directory
  # (with its older vulkan/) on every compile line as -isystem, ahead of the
  # include directory of the Vulkan::Headers target; -I is searched first.
  # CMAKE_C_FLAGS / CMAKE_CXX_FLAGS replace the toolchain's defaults, so those
  # are repeated here.
  # The two extra -ffile-prefix-map: vulkaninfo prints __FILE__ in its error
  # messages; the source and build directories become plain relative names.
  local map="$QNX_PREFIX_MAP_FLAGS -ffile-prefix-map=$S=vulkan-tools -ffile-prefix-map=$B=vulkan-tools-build"
  # The mock driver is built but not installed by upstream's rule
  # (INSTALL_ICD puts its manifest into share/vulkan/icd.d, where a loader
  # that scans that directory would offer it as a real driver): do_install
  # puts it in a directory of its own. No tests (they need GoogleTest and a
  # loader built with its test hooks), no -Werror, no regeneration of the
  # generated sources.
  cmake -S "$S" -B "$B" -G Ninja \
    -DCMAKE_TOOLCHAIN_FILE="$TOOLCHAIN_DIR/qnx-$arch.cmake" \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_PREFIX="$PREFIX" \
    -DVulkanHeaders_DIR="$vh/install/share/cmake/VulkanHeaders" \
    -DCMAKE_C_FLAGS="-I$vh/install/include -isystem $STAGE$PREFIX/include $map" \
    -DCMAKE_CXX_FLAGS="-std=gnu++17 -I$vh/install/include -isystem $STAGE$PREFIX/include $map" \
    -DBUILD_VULKANINFO=ON -DBUILD_CUBE=ON -DBUILD_ICD=ON -DINSTALL_ICD=OFF \
    -DBUILD_TESTS=OFF -DBUILD_WERROR=OFF -DTOOLS_CODEGEN=OFF
}
```

```bash
do_install() {
  DESTDIR="$STAGE" cmake --install "$B"
  # The mock driver and its manifest (library_path "./libVkICD_mock_icd.so",
  # relative to the manifest) side by side, in a directory of their own.
  local d="$STAGE$PREFIX/lib/vulkan-tools/mock_icd"
  mkdir -p "$d"
  cp "$B/icd/libVkICD_mock_icd.so" "$B/icd/VkICD_mock_icd.json" "$d/"
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- vulkan-tools: the Khronos Vulkan utilities -- vulkaninfo (what the Vulkan loader and the drivers behind it report: instance version, layers, extensions, every physical device with its limits, features, formats and surface capabilities; text, HTML or Vulkan Profiles JSON), the vkcube and vkcubepp demos (a spinning textured cube, the usual "does Vulkan draw" check), and the mock driver (libVkICD_mock_icd.so: a Vulkan driver that answers every call and renders nothing). The tag is the Vulkan SDK release the shader toolchain here (spirv-headers, spirv-tools, glslang) is pinned to. The SDP ships its own vulkaninfo, vkcube and vkcubepp in /usr/bin; this port installs the upstream release named below in the port prefix, next to them and under the same names: give the full path, or mind the order of PATH, to pick one. Nothing links libvulkan: all three programs open libvulkan.so.1 at run time (dlopen), which on QNX is the loader of the SDP's Vulkan package (/usr/lib/libvulkan.so.1). Vulkan needs a running Screen whose graphics configuration names a Vulkan driver. Window system: QNX Screen (VK_QNX_screen_surface, patches 0001-0003; upstream's sources have the code, its CMake files do not know QNX) and VK_KHR_display.
- The Vulkan headers of the same SDK release, for this build only (nothing of them is installed): vulkaninfo's and the mock driver's generated code must be compiled against the headers they were generated from, and the build asks for exactly that version (find_package(VulkanHeaders 1.4.370 CONFIG)). The SDP's own Vulkan headers are an older release and have no CMake package.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH vulkan-tools`.

### 5. What it installs

5 files under `/usr/local`, 3 programs.

```
/usr/local/bin/vkcube
/usr/local/bin/vkcubepp
/usr/local/bin/vulkaninfo
```

The complete list is `stage/<arch>/.manifest/vulkan-tools` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa vulkan-tools
ls dists/8.0/*/ | grep '^vulkan-tools-'
```

This writes `vulkan-tools-<ver>-r0.tar.gz` (run time), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add vulkan-tools
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/vulkan-tools-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/vulkan-tools-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_vulkan_tools`](../../tests/src/) links vulkan-tools the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-vulkan-tools`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-s-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-vulkan-tools
/usr/local/bin/qnx-port-tests/test_vulkan_tools
```

```
== vulkan-tools ==
  ok   ...
PASS vulkan-tools
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_vulkan_tools` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_vulkan_tools`](../../tests/src/) -- a program linked against vulkan-tools the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - mock driver: the manifest VkICD_mock_icd.json is installed
   - manifest: library_path is ./libVkICD_mock_icd.so (next to the manifest)
   - manifest: api_version 1.4.370
   - manifest: file_format_version 1.0.1
   - mock driver: libVkICD_mock_icd.so loads
   - the three ICD entry points are exported
   - an unknown function name gives NULL
   - vkCreateInstance is found by name
   - vkCreateInstance before the negotiation: VK_ERROR_INCOMPATIBLE_DRIVER
   - negotiation: a loader offering 99 is answered with interface version 5
   - vkEnumerateInstanceVersion: 1.4.370
   - instance extensions: a count of 10 or more
   - ... VK_KHR_surface and VK_KHR_display
   - ... VK_QNX_screen_surface (built for QNX Screen)
   - ... and no X11 or Wayland surface extension
   - instance extensions: the list
   - vkCreateInstance after the negotiation
   - exactly one physical device
   - room for 0 devices: VK_INCOMPLETE
   - the device handle
   - vkGetPhysicalDeviceProperties is found
   - device name \"Vulkan Mock Device\"
   - vendor 0xba5eba11, device 0xf005ba11
   - device type: virtual GPU
   - API version 1.4.370, driver version 1
   - ... and 41 more

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | vulkan-tools 1.4.370.0-r0 | ✅ PASS | 2026-12-30 | [log](../../tests/logs/8.0.6/aarch64le/vulkan-tools-1.4.370.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | vulkan-tools 1.4.370.0-r0 | ✅ PASS | 2026-12-30 | [log](../../tests/logs/8.0.6/x86_64/vulkan-tools-1.4.370.0-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.4.370.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add vulkan-tools=<version>`), sources in `ported/vulkan-tools/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates vulkan-tools`; port one with `scripts/port-update vulkan-tools`.

<details><summary>recipe.sh</summary>

```bash
# vulkan-tools: the Khronos Vulkan utilities -- vulkaninfo (what the Vulkan
# loader and the drivers behind it report: instance version, layers,
# extensions, every physical device with its limits, features, formats and
# surface capabilities; text, HTML or Vulkan Profiles JSON), the vkcube and
# vkcubepp demos (a spinning textured cube, the usual "does Vulkan draw"
# check), and the mock driver (libVkICD_mock_icd.so: a Vulkan driver that
# answers every call and renders nothing).
# The tag is the Vulkan SDK release the shader toolchain here (spirv-headers,
# spirv-tools, glslang) is pinned to.
# The SDP ships its own vulkaninfo, vkcube and vkcubepp in /usr/bin; this
# port installs the upstream release named below in the port prefix, next to
# them and under the same names: give the full path, or mind the order of
# PATH, to pick one.
# Nothing links libvulkan: all three programs open libvulkan.so.1 at run time
# (dlopen), which on QNX is the loader of the SDP's Vulkan package
# (/usr/lib/libvulkan.so.1). Vulkan needs a running Screen whose graphics
# configuration names a Vulkan driver. Window system: QNX Screen
# (VK_QNX_screen_surface, patches 0001-0003; upstream's sources have the
# code, its CMake files do not know QNX) and VK_KHR_display.
VERSION=1.4.370.0; GIT=https://github.com/KhronosGroup/Vulkan-Tools.git; REF=vulkan-sdk-1.4.370.0
DEPS=""
BUILDSYS=cmake
# The Vulkan headers of the same SDK release, for this build only (nothing of
# them is installed): vulkaninfo's and the mock driver's generated code must
# be compiled against the headers they were generated from, and the build
# asks for exactly that version (find_package(VulkanHeaders 1.4.370 CONFIG)).
# The SDP's own Vulkan headers are an older release and have no CMake package.
VULKAN_HEADERS_GIT=https://github.com/KhronosGroup/Vulkan-Headers.git; VULKAN_HEADERS_REF=vulkan-sdk-1.4.370.0
do_patch() {
  git clone -q --depth 1 --branch "$VULKAN_HEADERS_REF" "$VULKAN_HEADERS_GIT" "$SRCROOT/external/Vulkan-Headers"
}
do_configure() {
  # Vulkan-Headers: header-only, installed inside the build directory.
  local vh="$B/vulkan-headers"
  cmake -S "$SRCROOT/external/Vulkan-Headers" -B "$vh/build" -G Ninja \
    -DCMAKE_TOOLCHAIN_FILE="$TOOLCHAIN_DIR/qnx-$arch.cmake" \
    -DCMAKE_INSTALL_PREFIX="$vh/install" \
    -DVULKAN_HEADERS_ENABLE_INSTALL=ON -DVULKAN_HEADERS_ENABLE_TESTS=OFF \
    -DVULKAN_HEADERS_ENABLE_MODULE=OFF || return 1
  cmake --install "$vh/build" || return 1
  # -I for those headers: the toolchain file puts the SDP's include directory
  # (with its older vulkan/) on every compile line as -isystem, ahead of the
  # include directory of the Vulkan::Headers target; -I is searched first.
  # CMAKE_C_FLAGS / CMAKE_CXX_FLAGS replace the toolchain's defaults, so those
  # are repeated here.
  # The two extra -ffile-prefix-map: vulkaninfo prints __FILE__ in its error
  # messages; the source and build directories become plain relative names.
  local map="$QNX_PREFIX_MAP_FLAGS -ffile-prefix-map=$S=vulkan-tools -ffile-prefix-map=$B=vulkan-tools-build"
  # The mock driver is built but not installed by upstream's rule
  # (INSTALL_ICD puts its manifest into share/vulkan/icd.d, where a loader
  # that scans that directory would offer it as a real driver): do_install
  # puts it in a directory of its own. No tests (they need GoogleTest and a
  # loader built with its test hooks), no -Werror, no regeneration of the
  # generated sources.
  cmake -S "$S" -B "$B" -G Ninja \
    -DCMAKE_TOOLCHAIN_FILE="$TOOLCHAIN_DIR/qnx-$arch.cmake" \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_PREFIX="$PREFIX" \
    -DVulkanHeaders_DIR="$vh/install/share/cmake/VulkanHeaders" \
    -DCMAKE_C_FLAGS="-I$vh/install/include -isystem $STAGE$PREFIX/include $map" \
    -DCMAKE_CXX_FLAGS="-std=gnu++17 -I$vh/install/include -isystem $STAGE$PREFIX/include $map" \
    -DBUILD_VULKANINFO=ON -DBUILD_CUBE=ON -DBUILD_ICD=ON -DINSTALL_ICD=OFF \
    -DBUILD_TESTS=OFF -DBUILD_WERROR=OFF -DTOOLS_CODEGEN=OFF
}
do_install() {
  DESTDIR="$STAGE" cmake --install "$B"
  # The mock driver and its manifest (library_path "./libVkICD_mock_icd.so",
  # relative to the manifest) side by side, in a directory of their own.
  local d="$STAGE$PREFIX/lib/vulkan-tools/mock_icd"
  mkdir -p "$d"
  cp "$B/icd/libVkICD_mock_icd.so" "$B/icd/VkICD_mock_icd.json" "$d/"
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
