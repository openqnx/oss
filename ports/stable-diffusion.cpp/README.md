# stable-diffusion.cpp 0_git20261227

> Stable Diffusion and FLUX image generation inference in C/C++

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/leejet/stable-diffusion.cpp.git |
| Build system | CMake |
| QNX patches | 6 |
| Build dependencies | [`openssl`](../openssl/) |
| Run-time dependencies | [`openssl`](../openssl/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_sdcpp`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `stable-diffusion.cpp` (programs, shared libraries, run-time data) and `stable-diffusion.cpp-dev` (headers, pkg-config/CMake files, static libraries; needs `stable-diffusion.cpp`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`stable-diffusion.cpp`](https://openqnx.github.io/oss/package/x86_64/stable-diffusion.cpp.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/stable-diffusion.cpp.html)) · [`stable-diffusion.cpp-dev`](https://openqnx.github.io/oss/package/x86_64/stable-diffusion.cpp-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/stable-diffusion.cpp-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add stable-diffusion.cpp` (dependencies come along); one version: `apk add stable-diffusion.cpp=<version>` | `apk del stable-diffusion.cpp` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install stable-diffusion.cpp` (dependencies first) | `oss-get remove stable-diffusion.cpp` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`stable-diffusion.cpp-dev` the same way, by its own name (`apk add stable-diffusion.cpp-dev`, `oss-get install stable-diffusion.cpp-dev`, by hand with its own file and list `stable-diffusion.cpp-dev.list`); remove it before `stable-diffusion.cpp`, which it needs.

```sh
# on the QNX target, as root
apk add stable-diffusion.cpp stable-diffusion.cpp-dev
apk add qnx-test-sdcpp && /usr/local/bin/qnx-port-tests/test_sdcpp    # its on-target test, from tests-8.0.6-<arch>-s-z
apk del stable-diffusion.cpp stable-diffusion.cpp-dev qnx-test-sdcpp
```

By hand (B-2), from the release `packages-8.0.6-<arch>-s-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-s-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/stable-diffusion.cpp.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/stable-diffusion.cpp.list
rm var/lib/manual/stable-diffusion.cpp.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild stable-diffusion.cpp` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (1 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild openssl
```

### 2. Get the upstream source

```bash
git clone --depth 1 --recurse-submodules --shallow-submodules \
    https://github.com/leejet/stable-diffusion.cpp.git src/stable-diffusion.cpp
```

### 3. Apply the QNX patches

6 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/stable-diffusion.cpp < ports/stable-diffusion.cpp/patches/0001-qnx-from-qnx-ports.patch
patch -p1 -d src/stable-diffusion.cpp < ports/stable-diffusion.cpp/patches/0002-qnx-vulkan-backend-module.patch
patch -p1 -d src/stable-diffusion.cpp < ports/stable-diffusion.cpp/patches/0003-qnx-vulkan-loader-at-run-time.patch
patch -p1 -d src/stable-diffusion.cpp < ports/stable-diffusion.cpp/patches/0004-qnx-vulkan-on-request.patch
patch -p1 -d src/stable-diffusion.cpp < ports/stable-diffusion.cpp/patches/0005-vulkan-skip-types-without-shared-memory.patch
patch -p1 -d src/stable-diffusion.cpp < ports/stable-diffusion.cpp/patches/0006-sd-cli-upscaler-failure.patch
```

**[`0001-qnx-from-qnx-ports.patch`](patches/0001-qnx-from-qnx-ports.patch)** — stable-diffusion.cpp on QNX, from QNX's port (github.com/qnx-ports/

> stable-diffusion.cpp, branch qnx-8.0): the server example links QNX's
> libsocket. Left out: linking all of a static ggml-vulkan into the shared
> library, for shader objects that registered themselves -- the backend is a
> module here (patch 0002) and its shaders are no longer such objects.

Touches: `examples/server/CMakeLists.txt` · Upstream status: Inappropriate [QNX's port, kept as QNX published it]

**[`0002-qnx-vulkan-backend-module.patch`](patches/0002-qnx-vulkan-backend-module.patch)** — ggml: build the Vulkan backend alone as a run-time module.

> A Vulkan backend linked into libggml makes every program of the port need
> the Vulkan loader, and QNX images without a graphics driver (virtual
> machines, boards without one) have none. Upstream's answer is
> GGML_BACKEND_DL, which turns every backend into a module that
> ggml_backend_load_all() opens -- the CPU backend too: libggml would no
> longer link libggml-cpu, programs that use it without that call would find
> no backend.
>
> GGML_VULKAN_MODULE keeps the build as it is (CPU backend linked and
> registered at start) and makes only ggml-vulkan a module, with the same
> entry point and install rule as under GGML_BACKEND_DL. It is installed in
> GGML_BACKEND_DIR, where ggml_backend_load_all() already looks for
> libggml-vulkan.so in any build, and it is not listed as a link target in the
> installed CMake package.

Touches: `ggml/CMakeLists.txt`, `ggml/src/CMakeLists.txt` · Upstream status: QNX-specific

**[`0003-qnx-vulkan-loader-at-run-time.patch`](patches/0003-qnx-vulkan-loader-at-run-time.patch)** — ggml-vulkan: open the Vulkan loader at run time.

> The backend module linked libvulkan.so.1. On a QNX system without the
> loader, dlopen() of the module then fails, and for a library that carries
> thread-local data the QNX 8.0.6 run-time linker ends the whole process
> instead of returning an error: a program could not fall back to the
> CPU. The backend already calls Vulkan through Vulkan-Hpp's dynamic
> dispatcher and needs the loader for vkGetInstanceProcAddr only.
>
> With GGML_VULKAN_DLOPEN_LOADER the loader is not linked (headers only):
> ggml_vk_instance_init() opens libvulkan.so.1 and takes vkGetInstanceProcAddr
> from it; without a loader it throws, which ggml_backend_vk_reg() already
> turns into "no backend". The four C entry points the sources call by name
> (vkGetInstanceProcAddr, vkGetDeviceProcAddr, vkGetPhysicalDeviceFeatures2,
> vkCmdCopyBuffer) go to that function and to the dispatcher.

Touches: `ggml/CMakeLists.txt`, `ggml/src/ggml-vulkan/CMakeLists.txt`, `ggml/src/ggml-vulkan/ggml-vulkan-types.h`, `ggml/src/ggml-vulkan/ggml-vulkan.cpp` · Upstream status: QNX-specific

**[`0004-qnx-vulkan-on-request.patch`](patches/0004-qnx-vulkan-on-request.patch)** — The Vulkan backend as a module: open it on request, no libvulkan link.

> libstable-diffusion decides once whether backend modules have to be loaded,
> by whether the CPU backend is registered. Here it always is (only Vulkan is
> a module, patch 0002), so "--backend vulkan0" and --list-devices would never
> see a GPU. With SD_VULKAN_MODULE (set when GGML_VULKAN_MODULE is) the modules
> are opened when a backend other than the default or "cpu" is named, or when
> the devices are listed.
>
> The default backend stays the CPU, also after the module was opened:
> "--backend vae=vulkan0" puts the VAE on the GPU and nothing else. Upstream
> takes the first GPU as the default.
>
> The library's own Vulkan operators reach the device through functions the
> backend hands out, and need libvulkan in one place only, a query of AMD
> compute units. With GGML_VULKAN_DLOPEN_LOADER that query opens
> libvulkan.so.1 itself and the library is not linked with it, so it still
> loads on a system without a Vulkan loader.

Touches: `CMakeLists.txt`, `src/core/ggml_extend_backend.cpp`, `src/core/ggml_extend_backend.h`, `src/core/util.cpp`, `src/core/vulkan/CMakeLists.txt`, `src/core/vulkan/bf16.cpp` … · Upstream status: QNX-specific

**[`0005-vulkan-skip-types-without-shared-memory.patch`](patches/0005-vulkan-skip-types-without-shared-memory.patch)** — ggml-vulkan: leave out only the types whose tiles do not fit.

> The matrix multiplication shaders keep their tiles, and for some quantized
> types a lookup table, in shared memory. The device setup threw an exception
> when any one type did not fit at the smallest tile size, and the whole
> backend was lost. A device with 16 KiB of shared memory, the least that
> Vulkan allows (Broadcom V3D has just that), fits every type but those
> with the largest table: IQ2_S needs 8192 + 8448 = 16640 bytes.
>
> Such a type now gets no matrix multiplication pipelines, and supports_op
> answers no for MUL_MAT with it, as it already does for MUL_MAT_ID: the
> scheduler gives those operations to the CPU. F32 and F16 are still required.
>
> ggml_backend_dev_init() also lets no exception of the setup out of the C
> interface any more: it logs the reason and returns NULL, which its callers
> check for.

Touches: `ggml/src/ggml-vulkan/ggml-vulkan.cpp` · Upstream status: Pending

**[`0006-sd-cli-upscaler-failure.patch`](patches/0006-sd-cli-upscaler-failure.patch)** — sd-cli: a failed upscaler is an error.

> When the upscaler could not be created (no such model, a backend that does
> not start), sd-cli logged that, went on, saved the input image as the
> result, reported success and ended with status 0. In upscale mode it now
> ends with status 1 and writes nothing. After generating an image it still
> saves that image, says that it is not upscaled, and ends with status 1.

Touches: `examples/cli/main.cpp` · Upstream status: Pending

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/stable-diffusion.cpp; B=build/$QNX_ARCH/stable-diffusion.cpp; mkdir -p $B
```

```bash
do_patch() {
  local name url sum f d
  while read -r name url sum; do
    f="$WS/dist/stable-diffusion.cpp-vk-$name-${url##*/}.tar.gz"
    case $name in shaderc) d="$VK_SHADERC";; *) d="$VK_SHADERC/third_party/$name";; esac
    [ -f "$f" ] || curl -fsSL --retry 3 -o "$f" "$url" || { rm -f "$f"; return 1; }
    echo "$sum  $f" | sha256sum -c --status || { echo "checksum mismatch: $f"; rm -f "$f"; return 1; }
    mkdir -p "$d" && tar xzf "$f" -C "$d" --strip-components=1 || return 1
  done < <(python3 -c 'import json, sys; [print(k, v["url"], v["sha256"]) for k, v in json.load(open(sys.argv[1])).items()]' \
             "$SRCROOT/ggml/src/ggml-vulkan/cmake/shaderc/sources.json")
  [ -f "$VK_SHADERC/CMakeLists.txt" ] && [ -f "$VK_SHADERC/third_party/spirv-headers/CMakeLists.txt" ]
}
```

```bash
do_configure() {
  _host_glslc && cmake -S "$S" -B "$B" -G Ninja \
    -DCMAKE_TOOLCHAIN_FILE="$TOOLCHAIN_DIR/qnx-$arch.cmake" -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF "${CMAKE_ARGS_EXTRA[@]}" \
    -DVulkan_GLSLC_EXECUTABLE="$B/vk-host/bin/glslc"
}
```

```bash
do_install() {
  DESTDIR="$STAGE" cmake --install "$B" || return 1
  sed -i '/^set(GGML_VULKAN_SHADERC_SOURCE_DIR /d' "$STAGE$OPT/lib/cmake/ggml/ggml-config.cmake" || return 1
  local n l="$STAGE$PREFIX/share/licenses/stable-diffusion.cpp"
  install -Dm644 "$S/LICENSE" "$l/LICENSE" && install -m644 "$VK_SHADERC/LICENSE" "$l/LICENSE.shaderc" || return 1
  install -m644 "$VK_SHADERC/third_party/glslang/LICENSE.txt" "$l/LICENSE.glslang" || return 1
  for n in spirv-tools spirv-headers; do
    install -m644 "$VK_SHADERC/third_party/$n/LICENSE" "$l/LICENSE.$n" || return 1
  done
  local p; mkdir -p "$STAGE$PREFIX/bin"
  for p in sd-cli sd-server; do [ -e "$STAGE$OPT/bin/$p" ] && ln -sf "../opt/stable-diffusion.cpp/bin/$p" "$STAGE$PREFIX/bin/$p"; done; return 0
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- stable-diffusion.cpp: Stable Diffusion / FLUX image generation in C/C++ on ggml (the sd-cli and sd-server commands and the library), computing on the CPU and, where a system has a Vulkan driver, on the GPU, with QNX's changes (patches/0001, from github.com/qnx-ports/stable-diffusion.cpp, carried to this newer commit). The commands download models over HTTPS with openssl.
- It carries its own ggml (libggml*.so, ggml.h), as stable-diffusion.cpp and whisper.cpp each do, in versions that are not interchangeable: each gets a prefix of its own, /usr/local/opt/stable-diffusion.cpp, its commands linked into bin/. The run path is that prefix's lib/, absolute: QNX's loader does not expand $ORIGIN (docs/porting-hazards.md).
- Vulkan: the SDP has the loader (libvulkan.so.1) and its headers, the drivers come with a board's graphics packages -- a virtual machine or a board without one has no loader at all, and everything here still has to run there. So the backend is a module of its own, $OPT/lib/ggml/libggml-vulkan.so (patch 0002: GGML_VULKAN_MODULE), and neither it nor libstable-diffusion links the loader: they open libvulkan.so.1 at run time (patches 0003 and 0004: GGML_VULKAN_DLOPEN_LOADER). The CPU is the default; "--backend vulkan0" (or, for a part, "--backend vae=vulkan0") asks for the GPU and --list-devices names what there is (patch 0004). A quantized type whose tiles do not fit the GPU's shared memory (IQ2_S on a GPU with 16 KiB) is left to the CPU (patch 0005). On a board the SDP's Vulkan loader needs QNX Screen running: without it the SDP's libraries end the process that opens a Vulkan device. The module needs ggml's symbols, so ggml is built as shared libraries in $OPT/lib (SD_BUILD_SHARED_GGML_LIB) instead of into libstable-diffusion. Shaders: ggml's own are compiled on the target when a pipeline is first used, by a Shaderc that upstream builds into the module from pinned source archives (ggml/src/ggml-vulkan/cmake/shaderc/sources.json). Those of stable-diffusion.cpp's extra operators are compiled while building, by a glslc for the build machine made from the same archives. do_patch fetches them, checks them against the SHA-256 in that file and lays them out as a Shaderc checkout: nothing is downloaded while building. CMAKE_TRY_COMPILE_PLATFORM_VARIABLES is the list of variables upstream forwards to the nested Shaderc build, whose find modules would otherwise take the target's python3 from the SDP.
- glslc for the build machine, from the Shaderc sources of do_patch, into $B/vk-host.
- The default configuration of a CMake component, after the build machine's glslc.
- The installed ggml CMake package lists every GGML_ cache variable, and with them the Shaderc source directory of this build: that line is taken out. The licences of what is built into the Vulkan module go with the package.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH stable-diffusion.cpp`.

### 5. What it installs

51 files under `/usr/local`, 2 programs.

```
/usr/local/bin/sd-cli
/usr/local/bin/sd-server
```

The complete list is `stage/<arch>/.manifest/stable-diffusion.cpp` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa stable-diffusion.cpp
ls dists/8.0/*/ | grep '^stable-diffusion.cpp-'
```

This writes `stable-diffusion.cpp-<ver>-r0.tar.gz` (run time) and `stable-diffusion.cpp-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add stable-diffusion.cpp
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/stable-diffusion.cpp-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/stable-diffusion.cpp-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_sdcpp`](../../tests/src/) links stable-diffusion.cpp the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-sdcpp`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-s-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-sdcpp
/usr/local/bin/qnx-port-tests/test_sdcpp
```

```
== stable-diffusion.cpp ==
  ok   ...
PASS stable-diffusion.cpp
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_sdcpp` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_sdcpp`](../../tests/src/) -- a program linked against stable-diffusion.cpp the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - sd-cli --version: the commit built (400a530)
   - missing model refused (rc=…)
   - the loader reports the missing file
   - sd-cli --list-devices: the CPU, exit status 0
   - upscaler that cannot be created: refused (rc=…), nothing saved

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | stable-diffusion.cpp 0_git20260601-r2 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/stable-diffusion.cpp-0_git20260601-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | stable-diffusion.cpp 0_git20260601-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/stable-diffusion.cpp-0_git20260601-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | stable-diffusion.cpp 0_git20260601-r1 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/stable-diffusion.cpp-0_git20260601-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | stable-diffusion.cpp 0_git20261227-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/stable-diffusion.cpp-0_git20261227-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | stable-diffusion.cpp 0_git20261227-r1 | ✅ PASS | 2026-12-30 | [log](../../tests/logs/8.0.6/aarch64le/stable-diffusion.cpp-0_git20261227-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | stable-diffusion.cpp 0_git20261227-r2 | ✅ PASS | 2026-12-30 | [log](../../tests/logs/8.0.6/aarch64le/stable-diffusion.cpp-0_git20261227-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | stable-diffusion.cpp 0_git20261227-r3 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/stable-diffusion.cpp-0_git20261227-r3.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | stable-diffusion.cpp 0_git20261227-r4 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/stable-diffusion.cpp-0_git20261227-r4.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | stable-diffusion.cpp 0_git20260601-r2 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/stable-diffusion.cpp-0_git20260601-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | stable-diffusion.cpp 0_git20260601-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/stable-diffusion.cpp-0_git20260601-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | stable-diffusion.cpp 0_git20260601-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/stable-diffusion.cpp-0_git20260601-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | stable-diffusion.cpp 0_git20261227-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/stable-diffusion.cpp-0_git20261227-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | stable-diffusion.cpp 0_git20261227-r1 | ✅ PASS | 2026-12-30 | [log](../../tests/logs/8.0.6/x86_64/stable-diffusion.cpp-0_git20261227-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | stable-diffusion.cpp 0_git20261227-r2 | ✅ PASS | 2026-12-30 | [log](../../tests/logs/8.0.6/x86_64/stable-diffusion.cpp-0_git20261227-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | stable-diffusion.cpp 0_git20261227-r3 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/stable-diffusion.cpp-0_git20261227-r3.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | stable-diffusion.cpp 0_git20261227-r4 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/stable-diffusion.cpp-0_git20261227-r4.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **0_git20261227**. Kept from earlier: `0_git20260601` ([recipe and patches](versions/0_git20260601/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add stable-diffusion.cpp=<version>`), sources in `ported/stable-diffusion.cpp/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates stable-diffusion.cpp`; port one with `scripts/port-update stable-diffusion.cpp`.

<details><summary>recipe.sh</summary>

```bash
# stable-diffusion.cpp: Stable Diffusion / FLUX image generation in C/C++ on
# ggml (the sd-cli and sd-server commands and the library), computing on the CPU
# and, where a system has a Vulkan driver, on the GPU, with QNX's changes
# (patches/0001, from github.com/qnx-ports/stable-diffusion.cpp, carried to
# this newer commit). The commands download models over HTTPS with openssl.
VERSION=0_git20261227; GIT=https://github.com/leejet/stable-diffusion.cpp.git; COMMIT=400a53052b71177602590abfb33f8a39829d7d0a
DEPS="openssl"
BUILDSYS=cmake
# It carries its own ggml (libggml*.so, ggml.h), as stable-diffusion.cpp and
# whisper.cpp each do, in versions that are not interchangeable: each gets a
# prefix of its own, /usr/local/opt/stable-diffusion.cpp, its commands linked into bin/.
# The run path is that prefix's lib/, absolute: QNX's loader does not expand
# $ORIGIN (docs/porting-hazards.md).
OPT="$PREFIX/opt/stable-diffusion.cpp"
# Vulkan: the SDP has the loader (libvulkan.so.1) and its headers, the drivers
# come with a board's graphics packages -- a virtual machine or a board
# without one has no loader at all, and everything here still has to run
# there. So the backend is a module of its own,
# $OPT/lib/ggml/libggml-vulkan.so (patch 0002: GGML_VULKAN_MODULE), and neither
# it nor libstable-diffusion links the loader: they open libvulkan.so.1 at run
# time (patches 0003 and 0004: GGML_VULKAN_DLOPEN_LOADER). The CPU is the
# default; "--backend vulkan0" (or, for a part, "--backend vae=vulkan0") asks
# for the GPU and --list-devices names what there is (patch 0004). A quantized
# type whose tiles do not fit the GPU's shared memory (IQ2_S on a GPU with 16
# KiB) is left to the CPU (patch 0005).
# On a board the SDP's Vulkan loader needs QNX Screen running: without it the
# SDP's libraries end the process that opens a Vulkan device.
# The module needs ggml's symbols, so ggml is built as shared libraries in
# $OPT/lib (SD_BUILD_SHARED_GGML_LIB) instead of into libstable-diffusion.
# Shaders: ggml's own are compiled on the target when a pipeline is first
# used, by a Shaderc that upstream builds into the module from pinned source
# archives (ggml/src/ggml-vulkan/cmake/shaderc/sources.json). Those of
# stable-diffusion.cpp's extra operators are compiled while building, by a
# glslc for the build machine made from the same archives. do_patch fetches
# them, checks them against the SHA-256 in that file and lays them out as a
# Shaderc checkout: nothing is downloaded while building.
# CMAKE_TRY_COMPILE_PLATFORM_VARIABLES is the list of variables upstream
# forwards to the nested Shaderc build, whose find modules would otherwise
# take the target's python3 from the SDP.
VK_SHADERC="$SRC_DIR/stable-diffusion.cpp/vk-shaderc"
CMAKE_ARGS_EXTRA=( -DCMAKE_INSTALL_PREFIX="$OPT" -DCMAKE_INSTALL_RPATH="$OPT/lib" -DCMAKE_BUILD_WITH_INSTALL_RPATH=ON -DSD_BUILD_SHARED_LIBS=ON -DSD_BUILD_EXAMPLES=ON -DGGML_NATIVE=OFF -DGGML_OPENMP=OFF
                   -DSD_BUILD_SHARED_GGML_LIB=ON -DBUILD_SHARED_LIBS=ON
                   -DSD_VULKAN=ON -DGGML_VULKAN_MODULE=ON -DGGML_VULKAN_DLOPEN_LOADER=ON -DGGML_BACKEND_DIR="$OPT/lib/ggml"
                   -DGGML_VULKAN_SHADERC_SOURCE_DIR="$VK_SHADERC"
                   "-DCMAKE_TRY_COMPILE_PLATFORM_VARIABLES=PYTHON_EXECUTABLE;Python_EXECUTABLE;Python3_EXECUTABLE"
                   -DPYTHON_EXECUTABLE=/usr/bin/python3 -DPython_EXECUTABLE=/usr/bin/python3 -DPython3_EXECUTABLE=/usr/bin/python3 )
do_patch() {
  local name url sum f d
  while read -r name url sum; do
    f="$WS/dist/stable-diffusion.cpp-vk-$name-${url##*/}.tar.gz"
    case $name in shaderc) d="$VK_SHADERC";; *) d="$VK_SHADERC/third_party/$name";; esac
    [ -f "$f" ] || curl -fsSL --retry 3 -o "$f" "$url" || { rm -f "$f"; return 1; }
    echo "$sum  $f" | sha256sum -c --status || { echo "checksum mismatch: $f"; rm -f "$f"; return 1; }
    mkdir -p "$d" && tar xzf "$f" -C "$d" --strip-components=1 || return 1
  done < <(python3 -c 'import json, sys; [print(k, v["url"], v["sha256"]) for k, v in json.load(open(sys.argv[1])).items()]' \
             "$SRCROOT/ggml/src/ggml-vulkan/cmake/shaderc/sources.json")
  [ -f "$VK_SHADERC/CMakeLists.txt" ] && [ -f "$VK_SHADERC/third_party/spirv-headers/CMakeLists.txt" ]
}
# glslc for the build machine, from the Shaderc sources of do_patch, into
# $B/vk-host.
_host_env() { env -u CC -u CXX -u CPP -u AR -u LD -u CFLAGS -u CXXFLAGS -u CPPFLAGS -u LDFLAGS -u CMAKE_TOOLCHAIN_FILE "$@"; }
_host_glslc() {
  local H="$B/vk-host"
  _host_env cmake -S "$VK_SHADERC" -B "$H/build" -G Ninja -DCMAKE_BUILD_TYPE=Release \
      -DCMAKE_C_COMPILER=/usr/bin/gcc -DCMAKE_CXX_COMPILER=/usr/bin/g++ \
      -DPython_EXECUTABLE=/usr/bin/python3 -DPython3_EXECUTABLE=/usr/bin/python3 -DPYTHON_EXECUTABLE=/usr/bin/python3 \
      -DSHADERC_SKIP_TESTS=ON -DSHADERC_SKIP_EXAMPLES=ON -DSHADERC_SKIP_COPYRIGHT_CHECK=ON -DCMAKE_SKIP_INSTALL_RULES=ON \
      -DSPIRV_SKIP_TESTS=ON -DENABLE_GLSLANG_BINARIES=OFF -DBUILD_SHARED_LIBS=OFF \
    && _host_env cmake --build "$H/build" -j"$(nproc)" --target glslc_exe \
    && install -D "$H/build/glslc/glslc" "$H/bin/glslc" || return 1
}
# The default configuration of a CMake component, after the build machine's
# glslc.
do_configure() {
  _host_glslc && cmake -S "$S" -B "$B" -G Ninja \
    -DCMAKE_TOOLCHAIN_FILE="$TOOLCHAIN_DIR/qnx-$arch.cmake" -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF "${CMAKE_ARGS_EXTRA[@]}" \
    -DVulkan_GLSLC_EXECUTABLE="$B/vk-host/bin/glslc"
}
# The installed ggml CMake package lists every GGML_ cache variable, and with
# them the Shaderc source directory of this build: that line is taken out.
# The licences of what is built into the Vulkan module go with the package.
do_install() {
  DESTDIR="$STAGE" cmake --install "$B" || return 1
  sed -i '/^set(GGML_VULKAN_SHADERC_SOURCE_DIR /d' "$STAGE$OPT/lib/cmake/ggml/ggml-config.cmake" || return 1
  local n l="$STAGE$PREFIX/share/licenses/stable-diffusion.cpp"
  install -Dm644 "$S/LICENSE" "$l/LICENSE" && install -m644 "$VK_SHADERC/LICENSE" "$l/LICENSE.shaderc" || return 1
  install -m644 "$VK_SHADERC/third_party/glslang/LICENSE.txt" "$l/LICENSE.glslang" || return 1
  for n in spirv-tools spirv-headers; do
    install -m644 "$VK_SHADERC/third_party/$n/LICENSE" "$l/LICENSE.$n" || return 1
  done
  local p; mkdir -p "$STAGE$PREFIX/bin"
  for p in sd-cli sd-server; do [ -e "$STAGE$OPT/bin/$p" ] && ln -sf "../opt/stable-diffusion.cpp/bin/$p" "$STAGE$PREFIX/bin/$p"; done; return 0
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
