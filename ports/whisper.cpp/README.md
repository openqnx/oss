# whisper.cpp 1.9.6

> OpenAI Whisper speech recognition inference in C/C++

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://github.com/ggml-org/whisper.cpp.git |
| Build system | CMake |
| QNX patches | 6 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_whisper`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `whisper.cpp`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`whisper.cpp`](https://openqnx.github.io/oss/package/x86_64/whisper.cpp.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/whisper.cpp.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add whisper.cpp` (dependencies come along); one version: `apk add whisper.cpp=<version>` | `apk del whisper.cpp` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install whisper.cpp` (dependencies first) | `oss-get remove whisper.cpp` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-whisper && /usr/local/bin/qnx-port-tests/test_whisper    # its on-target test, from tests-8.0.6-<arch>-s-z
apk del whisper.cpp qnx-test-whisper
```

By hand (B-2), from the release `packages-8.0.6-<arch>-s-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-s-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/whisper.cpp.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/whisper.cpp.list
rm var/lib/manual/whisper.cpp.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild whisper.cpp` performs exactly the same steps (2–5) in one command.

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
git clone --depth 1 --recurse-submodules --shallow-submodules \
    https://github.com/ggml-org/whisper.cpp.git src/whisper.cpp
```

### 3. Apply the QNX patches

6 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/whisper.cpp < ports/whisper.cpp/patches/0001-qnx-from-qnx-ports.patch
patch -p1 -d src/whisper.cpp < ports/whisper.cpp/patches/0002-qnx-vulkan-backend-module.patch
patch -p1 -d src/whisper.cpp < ports/whisper.cpp/patches/0003-qnx-vulkan-loader-at-run-time.patch
patch -p1 -d src/whisper.cpp < ports/whisper.cpp/patches/0004-qnx-gpu-on-request.patch
patch -p1 -d src/whisper.cpp < ports/whisper.cpp/patches/0005-vulkan-skip-types-without-shared-memory.patch
patch -p1 -d src/whisper.cpp < ports/whisper.cpp/patches/0006-vad-weights-on-the-cpu.patch
```

**[`0001-qnx-from-qnx-ports.patch`](patches/0001-qnx-from-qnx-ports.patch)** — whisper.cpp on QNX, from QNX's port (github.com/qnx-ports/whisper.cpp,

> branch qnx-8.0): ggml recognises QNX's aarch64le processor name (the CPU
> backend's Arm features are chosen from it), the server example links
> QNX's libsocket, and the Vulkan backend's QNX changes (no cooperative-matrix
> shaders; one shader at a time when they are compiled on QNX itself). QNX's hand-over notes and its test fix are left out.

Touches: `examples/server/CMakeLists.txt`, `ggml/cmake/common.cmake`, `ggml/src/ggml-vulkan/CMakeLists.txt`, `ggml/src/ggml-vulkan/ggml-vulkan.cpp`, `ggml/src/ggml-vulkan/vulkan-shaders/vulkan-shaders-gen.cpp` · Upstream status: Inappropriate [QNX's port, kept as QNX published it]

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
>
> The SPIRV-Headers package this version looks for is also linked (an include
> path): upstream finds it and then relies on its headers being in a system
> directory.

Touches: `ggml/CMakeLists.txt`, `ggml/src/ggml-vulkan/CMakeLists.txt`, `ggml/src/ggml-vulkan/ggml-vulkan-types.h`, `ggml/src/ggml-vulkan/ggml-vulkan.cpp` · Upstream status: QNX-specific

**[`0004-qnx-gpu-on-request.patch`](patches/0004-qnx-gpu-on-request.patch)** — examples: use a GPU only when it is asked for.

> Every command calls ggml_backend_load_all() at start and has use_gpu = true:
> with the Vulkan backend present as a module, the commands would open the
> Vulkan loader on every run and move to the first GPU found, without being
> told to. On a QNX board that is a change of what the installed commands do,
> and a display driver that is not running would affect a CPU-only run.
>
> whisper-cli, whisper-server, whisper-bench and parakeet-cli load the module
> only with the new option -ug/--use-gpu (the name whisper-vad-speech-segments
> already has) or when a device is named (-dev N, WHISPER_ARG_DEVICE,
> PARAKEET_ARG_DEVICE). whisper-vad-speech-segments loads it with its -ug, the
> two quantize commands, which compute nothing on a GPU, never. use_gpu keeps
> its default, so a run without these options is the same as in a build
> without Vulkan; -ng still wins. The CPU backend is linked and needs no
> loading.

Touches: `examples/bench/bench.cpp`, `examples/cli/cli.cpp`, `examples/parakeet-cli/parakeet-cli.cpp`, `examples/parakeet-quantize/parakeet-quantize.cpp`, `examples/quantize/quantize.cpp`, `examples/server/server.cpp` … · Upstream status: Inappropriate [a choice of this port: upstream uses a GPU by default]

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

**[`0006-vad-weights-on-the-cpu.patch`](patches/0006-vad-weights-on-the-cpu.patch)** — whisper: voice activity detection keeps its weights on the CPU.

> whisper_vad_init_context() computes the VAD graph on the CPU only (upstream
> switched the GPU off there: slower). The loader still put the weights into
> the GPU's buffers with use_gpu. That starts the GPU for nothing, its
> exceptions end the program (nothing catches them here), and the CPU backend
> cannot compute with tensors in device memory.
>
> The weights now go to the CPU's buffers, and whisper-vad-speech-segments
> says that --use-gpu has no effect instead of opening the GPU backends.

Touches: `examples/vad-speech-segments/speech.cpp`, `src/whisper.cpp` · Upstream status: Pending

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/whisper.cpp; B=build/$QNX_ARCH/whisper.cpp; mkdir -p $B
```

```bash
do_patch() {
  local name url sum f d
  while read -r name url sum; do
    f="$WS/dist/whisper.cpp-vk-$name-${url##*/}.tar.gz"
    case $name in shaderc) d="$VK_SHADERC";; *) d="$VK_SHADERC/third_party/$name";; esac
    [ -f "$f" ] || curl -fsSL --retry 3 -o "$f" "$url" || { rm -f "$f"; return 1; }
    echo "$sum  $f" | sha256sum -c --status || { echo "checksum mismatch: $f"; rm -f "$f"; return 1; }
    mkdir -p "$d" && tar xzf "$f" -C "$d" --strip-components=1 || return 1
  done <<'EOF'
shaderc https://codeload.github.com/google/shaderc/tar.gz/b64fd42c4a2a9d501c47aca5d3571f7673a5e9cc b0f73c2f50df5f24e78fae6d04f1e95131c65ea3ea13fd8998a317a5d632a51f
glslang https://codeload.github.com/KhronosGroup/glslang/tar.gz/e1b562a8bed273a02f30b59b66a5d499793cede5 907174a24713c6202c146f164bf81783f1fbc79c8cb821a30f18f159eb980312
spirv-tools https://codeload.github.com/KhronosGroup/SPIRV-Tools/tar.gz/ef96ed763b43b59b33b31b362f09a02b729fa1c9 82c62146083fd558735a3171cf97cfc47903ca7d368482e87f94bd44883c0f00
spirv-headers https://codeload.github.com/KhronosGroup/SPIRV-Headers/tar.gz/04fd3caa1e8267e4d95c806cad901181728e1006 392f4801409aad9c4f1b77745f179952fd6264e4c8bd0fc1bc45dfa6807bf6d0
EOF
  [ -f "$VK_SHADERC/CMakeLists.txt" ] && [ -f "$VK_SHADERC/third_party/spirv-headers/CMakeLists.txt" ]
}
```

```bash
do_configure() {
  _host_glslc && cmake -S "$S" -B "$B" -G Ninja \
    -DCMAKE_TOOLCHAIN_FILE="$TOOLCHAIN_DIR/qnx-$arch.cmake" -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF "${CMAKE_ARGS_EXTRA[@]}" \
    -DVulkan_GLSLC_EXECUTABLE="$B/vk-host/bin/glslc" -DSPIRV-Headers_DIR="$B/vk-host/share/cmake/SPIRV-Headers"
}
```

```bash
do_install() {
  DESTDIR="$STAGE" cmake --install "$B" || return 1
  local p; mkdir -p "$STAGE$PREFIX/bin"
  # The Silero voice-activity model the project tests with and its JFK
  # speech sample (both small): to try it, and for the test.
  install -Dm644 "$S/models/for-tests-silero-v6.2.0-ggml.bin" "$STAGE$OPT/share/models/ggml-silero-v6.2.0.bin" || return 1
  install -Dm644 "$S/samples/jfk.wav" "$STAGE$OPT/share/samples/jfk.wav" || return 1
  for p in whisper-cli whisper-server; do [ -e "$STAGE$OPT/bin/$p" ] && ln -sf "../opt/whisper.cpp/bin/$p" "$STAGE$PREFIX/bin/$p"; done; return 0
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- whisper.cpp: OpenAI Whisper speech recognition in C/C++ on ggml (the library, whisper-cli, the server), computing on the CPU and, where a system has a Vulkan driver, on the GPU, with QNX's changes (patches/0001, from github.com/qnx-ports/whisper.cpp, carried over to the upstream release; COMMIT is the commit of the v1.9.6 tag).
- It carries its own ggml (libggml*.so, ggml.h), as stable-diffusion.cpp and whisper.cpp each do, in versions that are not interchangeable: each gets a prefix of its own, /usr/local/opt/whisper.cpp, its commands linked into bin/. The run path is that prefix's lib/, absolute: QNX's loader does not expand $ORIGIN (docs/porting-hazards.md).
- Vulkan: the SDP has the loader (libvulkan.so.1) and its headers, the drivers come with a board's graphics packages -- a virtual machine or a board without one has no loader at all, and everything here still has to run there. So the backend is a module of its own, $OPT/lib/ggml/libggml-vulkan.so, which ggml_backend_load_all() opens (patch 0002: GGML_VULKAN_MODULE), and it does not link the loader: it opens libvulkan.so.1 when the backend starts (patch 0003: GGML_VULKAN_DLOPEN_LOADER). The commands compute on the CPU unless they are given -ug/--use-gpu or a device number, -dev N (patch 0004); a program using the library calls ggml_backend_load_all() before whisper_init_*(). Voice activity detection always computes on the CPU (patch 0006), and a quantized type whose tiles do not fit the GPU's shared memory (IQ2_S on a GPU with 16 KiB) is left to the CPU (patch 0005). On a board the SDP's Vulkan loader needs QNX Screen running: without it the SDP's libraries end the process that opens a Vulkan device. This ggml compiles its shaders to SPIR-V while building, with glslc. The build image has none, so one is built for the build machine from the sources below: Shaderc v2026.4 and the glslang, SPIRV-Tools and SPIRV-Headers it is tested with, the archives later ggml releases pin for the same shaders. The backend also needs the SPIRV-Headers package at compile time (headers only). do_patch fetches and checks them: nothing is downloaded while building.
- WHISPER_BUILD_IS_DEV=OFF: this is a release tag; left at its default the build calls itself "1.9.6-dev" (whisper_version(), whisper.pc).
- glslc for the build machine, from the Shaderc sources of do_patch, into $B/vk-host.
- The default configuration of a CMake component, after the build machine's glslc and SPIRV-Headers.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH whisper.cpp`.

### 5. What it installs

55 files under `/usr/local`, 2 programs.

```
/usr/local/bin/whisper-cli
/usr/local/bin/whisper-server
```

The complete list is `stage/<arch>/.manifest/whisper.cpp` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa whisper.cpp
ls dists/8.0/*/ | grep '^whisper.cpp-'
```

This writes `whisper.cpp-<ver>-r0.tar.gz` (run time), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add whisper.cpp
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/whisper.cpp-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/whisper.cpp-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_whisper`](../../tests/src/) links whisper.cpp the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-whisper`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-s-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-whisper
/usr/local/bin/qnx-port-tests/test_whisper
```

```
== whisper.cpp ==
  ok   ...
PASS whisper.cpp
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_whisper` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_whisper`](../../tests/src/) -- a program linked against whisper.cpp the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - release version (no -dev suffix)
   - language table (99+ languages)
   - en is language 0
   - fr known
   - jfk.wav: 16 kHz, 11 s
   - Silero VAD model loaded
   - speech found, in more than one segment
   - speech starts in the first second
   - speech ends between 9 s and the end (11 s)
   - before the module is loaded: the CPU backend is registered, no Vulkan device
   - speech probabilities computed on the CPU
   - ggml_backend_load_all(): the process goes on, the CPU backend is still there
   - with use_gpu: the same speech probabilities
   - Vulkan: matrix products with F32, F16, Q4_0 and Q8_0 weights

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | whisper.cpp 0_git20260728-r2 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/whisper.cpp-0_git20260728-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | whisper.cpp 0_git20260728-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/whisper.cpp-0_git20260728-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | whisper.cpp 0_git20260728-r1 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/whisper.cpp-0_git20260728-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | whisper.cpp 1.9.6-r0 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/whisper.cpp-1.9.6-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | whisper.cpp 1.9.6-r1 | ✅ PASS | 2026-12-30 | [log](../../tests/logs/8.0.6/aarch64le/whisper.cpp-1.9.6-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | whisper.cpp 1.9.6-r2 | ✅ PASS | 2026-12-30 | [log](../../tests/logs/8.0.6/aarch64le/whisper.cpp-1.9.6-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | whisper.cpp 1.9.6-r3 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/whisper.cpp-1.9.6-r3.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | whisper.cpp 0_git20260728-r2 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/whisper.cpp-0_git20260728-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | whisper.cpp 0_git20260728-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/whisper.cpp-0_git20260728-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | whisper.cpp 0_git20260728-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/whisper.cpp-0_git20260728-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | whisper.cpp 1.9.6-r0 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/x86_64/whisper.cpp-1.9.6-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | whisper.cpp 1.9.6-r1 | ✅ PASS | 2026-12-30 | [log](../../tests/logs/8.0.6/x86_64/whisper.cpp-1.9.6-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | whisper.cpp 1.9.6-r2 | ✅ PASS | 2026-12-30 | [log](../../tests/logs/8.0.6/x86_64/whisper.cpp-1.9.6-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | whisper.cpp 1.9.6-r3 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/whisper.cpp-1.9.6-r3.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.9.6**. Kept from earlier: `0_git20260728` ([recipe and patches](versions/0_git20260728/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add whisper.cpp=<version>`), sources in `ported/whisper.cpp/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates whisper.cpp`; port one with `scripts/port-update whisper.cpp`.

<details><summary>recipe.sh</summary>

```bash
# whisper.cpp: OpenAI Whisper speech recognition in C/C++ on ggml (the library,
# whisper-cli, the server), computing on the CPU and, where a system has a
# Vulkan driver, on the GPU, with QNX's changes
# (patches/0001, from github.com/qnx-ports/whisper.cpp, carried over to
# the upstream release; COMMIT is the commit of the v1.9.6 tag).
VERSION=1.9.6; GIT=https://github.com/ggml-org/whisper.cpp.git; COMMIT=96ec4d9823e9d0211944172da35f9f29134af990
DEPS=""
BUILDSYS=cmake
# It carries its own ggml (libggml*.so, ggml.h), as stable-diffusion.cpp and
# whisper.cpp each do, in versions that are not interchangeable: each gets a
# prefix of its own, /usr/local/opt/whisper.cpp, its commands linked into bin/.
# The run path is that prefix's lib/, absolute: QNX's loader does not expand
# $ORIGIN (docs/porting-hazards.md).
OPT="$PREFIX/opt/whisper.cpp"
# Vulkan: the SDP has the loader (libvulkan.so.1) and its headers, the drivers
# come with a board's graphics packages -- a virtual machine or a board
# without one has no loader at all, and everything here still has to run
# there. So the backend is a module of its own,
# $OPT/lib/ggml/libggml-vulkan.so, which ggml_backend_load_all() opens (patch
# 0002: GGML_VULKAN_MODULE), and it does not link the loader: it opens
# libvulkan.so.1 when the backend starts (patch 0003:
# GGML_VULKAN_DLOPEN_LOADER). The commands compute on the CPU unless they are
# given -ug/--use-gpu or a device number, -dev N (patch 0004); a program using
# the library calls ggml_backend_load_all() before whisper_init_*().
# Voice activity detection always computes on the CPU (patch 0006), and a
# quantized type whose tiles do not fit the GPU's shared memory (IQ2_S on a
# GPU with 16 KiB) is left to the CPU (patch 0005).
# On a board the SDP's Vulkan loader needs QNX Screen running: without it the
# SDP's libraries end the process that opens a Vulkan device.
# This ggml compiles its shaders to SPIR-V while building, with glslc. The
# build image has none, so one is built for the build machine from the sources
# below: Shaderc v2026.4 and the glslang, SPIRV-Tools and SPIRV-Headers it is
# tested with, the archives later ggml releases pin for the same shaders. The
# backend also needs the SPIRV-Headers package at compile time (headers only).
# do_patch fetches and checks them: nothing is downloaded while building.
VK_SHADERC="$SRC_DIR/whisper.cpp/vk-shaderc"
CMAKE_ARGS_EXTRA=( -DCMAKE_INSTALL_PREFIX="$OPT" -DCMAKE_INSTALL_RPATH="$OPT/lib" -DCMAKE_BUILD_WITH_INSTALL_RPATH=ON -DBUILD_SHARED_LIBS=ON -DGGML_STATIC=OFF -DWHISPER_BUILD_TESTS=OFF -DWHISPER_BUILD_EXAMPLES=ON
                   -DWHISPER_BUILD_SERVER=ON -DWHISPER_SDL2=OFF -DGGML_NATIVE=OFF -DGGML_OPENMP=OFF -DWHISPER_CURL=OFF
                   -DWHISPER_BUILD_IS_DEV=OFF
                   -DGGML_VULKAN=ON -DGGML_VULKAN_MODULE=ON -DGGML_VULKAN_DLOPEN_LOADER=ON -DGGML_BACKEND_DIR="$OPT/lib/ggml" )
# WHISPER_BUILD_IS_DEV=OFF: this is a release tag; left at its default the
# build calls itself "1.9.6-dev" (whisper_version(), whisper.pc).
do_patch() {
  local name url sum f d
  while read -r name url sum; do
    f="$WS/dist/whisper.cpp-vk-$name-${url##*/}.tar.gz"
    case $name in shaderc) d="$VK_SHADERC";; *) d="$VK_SHADERC/third_party/$name";; esac
    [ -f "$f" ] || curl -fsSL --retry 3 -o "$f" "$url" || { rm -f "$f"; return 1; }
    echo "$sum  $f" | sha256sum -c --status || { echo "checksum mismatch: $f"; rm -f "$f"; return 1; }
    mkdir -p "$d" && tar xzf "$f" -C "$d" --strip-components=1 || return 1
  done <<'EOF'
shaderc https://codeload.github.com/google/shaderc/tar.gz/b64fd42c4a2a9d501c47aca5d3571f7673a5e9cc b0f73c2f50df5f24e78fae6d04f1e95131c65ea3ea13fd8998a317a5d632a51f
glslang https://codeload.github.com/KhronosGroup/glslang/tar.gz/e1b562a8bed273a02f30b59b66a5d499793cede5 907174a24713c6202c146f164bf81783f1fbc79c8cb821a30f18f159eb980312
spirv-tools https://codeload.github.com/KhronosGroup/SPIRV-Tools/tar.gz/ef96ed763b43b59b33b31b362f09a02b729fa1c9 82c62146083fd558735a3171cf97cfc47903ca7d368482e87f94bd44883c0f00
spirv-headers https://codeload.github.com/KhronosGroup/SPIRV-Headers/tar.gz/04fd3caa1e8267e4d95c806cad901181728e1006 392f4801409aad9c4f1b77745f179952fd6264e4c8bd0fc1bc45dfa6807bf6d0
EOF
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
  _host_env cmake -S "$VK_SHADERC/third_party/spirv-headers" -B "$H/build-headers" -G Ninja -DCMAKE_INSTALL_PREFIX="$H" \
      -DCMAKE_C_COMPILER=/usr/bin/gcc -DCMAKE_CXX_COMPILER=/usr/bin/g++ -DSPIRV_HEADERS_ENABLE_TESTS=OFF \
    && _host_env cmake --install "$H/build-headers"
}
# The default configuration of a CMake component, after the build machine's
# glslc and SPIRV-Headers.
do_configure() {
  _host_glslc && cmake -S "$S" -B "$B" -G Ninja \
    -DCMAKE_TOOLCHAIN_FILE="$TOOLCHAIN_DIR/qnx-$arch.cmake" -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF "${CMAKE_ARGS_EXTRA[@]}" \
    -DVulkan_GLSLC_EXECUTABLE="$B/vk-host/bin/glslc" -DSPIRV-Headers_DIR="$B/vk-host/share/cmake/SPIRV-Headers"
}
do_install() {
  DESTDIR="$STAGE" cmake --install "$B" || return 1
  local p; mkdir -p "$STAGE$PREFIX/bin"
  # The Silero voice-activity model the project tests with and its JFK
  # speech sample (both small): to try it, and for the test.
  install -Dm644 "$S/models/for-tests-silero-v6.2.0-ggml.bin" "$STAGE$OPT/share/models/ggml-silero-v6.2.0.bin" || return 1
  install -Dm644 "$S/samples/jfk.wav" "$STAGE$OPT/share/samples/jfk.wav" || return 1
  for p in whisper-cli whisper-server; do [ -e "$STAGE$OPT/bin/$p" ] && ln -sf "../opt/whisper.cpp/bin/$p" "$STAGE$PREFIX/bin/$p"; done; return 0
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
