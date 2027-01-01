# ncnn 20261020

> Neural network inference framework for mobile and embedded devices

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/Tencent/ncnn.git (tag `20261020`) |
| Build system | CMake |
| QNX patches | 2 |
| Build dependencies | [`openmp`](../openmp/) |
| Run-time dependencies | [`openmp`](../openmp/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_ncnn`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `ncnn` (programs, shared libraries, run-time data) and `ncnn-dev` (headers, pkg-config/CMake files, static libraries; needs `ncnn`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`ncnn`](https://openqnx.github.io/oss/package/x86_64/ncnn.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/ncnn.html)) · [`ncnn-dev`](https://openqnx.github.io/oss/package/x86_64/ncnn-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/ncnn-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add ncnn` (dependencies come along); one version: `apk add ncnn=<version>` | `apk del ncnn` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install ncnn` (dependencies first) | `oss-get remove ncnn` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`ncnn-dev` the same way, by its own name (`apk add ncnn-dev`, `oss-get install ncnn-dev`, by hand with its own file and list `ncnn-dev.list`); remove it before `ncnn`, which it needs.

```sh
# on the QNX target, as root
apk add ncnn ncnn-dev
apk add qnx-test-ncnn && /usr/local/bin/qnx-port-tests/test_ncnn    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del ncnn ncnn-dev qnx-test-ncnn
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/ncnn.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/ncnn.list
rm var/lib/manual/ncnn.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild ncnn` performs exactly the same steps (2–5) in one command.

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
./scripts/qnxbuild openmp
```

### 2. Get the upstream source

```bash
git clone --depth 1 -b 20261020 --recurse-submodules --shallow-submodules \
    https://github.com/Tencent/ncnn.git src/ncnn
```

### 3. Apply the QNX patches

2 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/ncnn < ports/ncnn/patches/0001-qnx-bundled-glslang-not-exported.patch
patch -p1 -d src/ncnn < ports/ncnn/patches/0002-qnx-openmp-with-libomp.patch
```

**[`0001-qnx-bundled-glslang-not-exported.patch`](patches/0001-qnx-bundled-glslang-not-exported.patch)** — Shared libncnn: do not export the bundled glslang.

> With NCNN_VULKAN the pinned glslang is linked into libncnn.so as static
> libraries. -fvisibility=hidden is given to two of its targets only, so the
> rest (the parser, the SPIR-V generator: about 1600 symbols) is exported
> from libncnn.so. In a process that also loads the glslang component's
> libglslang.so -- another glslang version with the same symbol names -- the
> run-time linker would bind one copy's calls to the other.
>
> On QNX the link of the shared library excludes the symbols of all static
> archives from its dynamic symbol table (--exclude-libs,ALL); ncnn's own
> objects are not in an archive and keep their exports.

Touches: `src/CMakeLists.txt` · Upstream status: QNX-specific

**[`0002-qnx-openmp-with-libomp.patch`](patches/0002-qnx-openmp-with-libomp.patch)** — OpenMP on QNX with LLVM's libomp.

> ncnn's threads are OpenMP's. The QNX SDP's GCC compiles -fopenmp but has no
> libgomp, so CMake's FindOpenMP fails and the library is built for one thread:
> Option::num_threads has no effect, and the number of CPUs is taken to be 1.
> LLVM's libomp has the entry points GCC's code calls: compile with -fopenmp
> and link it.
>
> It is linked privately. Upstream puts OpenMP::OpenMP_CXX into the public
> link interface, and the installed CMake package then looks for OpenMP with
> the user's compiler, which cannot find it here; a program that links the
> shared libncnn needs neither the flag nor the library.
>
> _OPENMP_LLVM_RUNTIME is ncnn's own switch for a compiler other than Clang
> used with libomp (thread affinity left alone, kmp_set_blocktime).

Touches: `cmake/ncnnConfig.cmake.in`, `src/CMakeLists.txt` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/ncnn; B=build/$QNX_ARCH/ncnn; mkdir -p $B
```

```bash
do_install() {
  DESTDIR="$STAGE" cmake --install "$B" || return 1
  local l="$STAGE$PREFIX/share/licenses/ncnn"
  install -Dm644 "$S/LICENSE.txt" "$l/LICENSE.txt" && install -m644 "$S/glslang/LICENSE.txt" "$l/LICENSE.glslang" || return 1
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- ncnn: Tencent's neural-network inference framework, tuned for CPUs (x86 SSE/AVX, Arm NEON), with a Vulkan compute path for GPUs, as a shared library. Its threads are OpenMP's (Option::num_threads, by default one per CPU), here with LLVM's libomp, the openmp component: QNX's GCC has no OpenMP runtime of its own (patch 0002). Programs that link libncnn need neither -fopenmp nor libomp.
- Vulkan: the SDP has the loader (libvulkan.so.1), the drivers come with a board's graphics packages; a virtual machine or a board without one has no loader, and libncnn still has to load there. ncnn's own answer is its default: NCNN_SIMPLEVK, a loader of its own with its own copy of the Vulkan declarations. libncnn does not link libvulkan (and the build does not look for it): it opens libvulkan.so, then libvulkan.so.1, when a program first asks for a GPU (ncnn::get_gpu_count(), Option::use_vulkan_compute, which is off unless a program sets it; benchncnn's fourth argument), and reports no GPU when there is none -- the network then runs on the CPU. On a board the SDP's Vulkan loader needs QNX Screen running: without it the SDP's libraries end the process that opens a Vulkan device. The layers' compute shaders are kept as GLSL text in the library and compiled when a pipeline is created, by the glslang that ncnn pins as a submodule (cloned with the source), built into libncnn with hidden symbols: not the glslang component, whose shared libraries every user of libncnn would then need. Patch 0001 keeps that copy's symbols out of libncnn's exports, so it cannot be mixed up with the component's libglslang.so in a process that loads both. NCNN_VERSION: upstream puts the date of the build there, and in the file name of the library, when it is not given.
- The licences: ncnn's own and that of the glslang built into the library.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH ncnn`.

### 5. What it installs

39 files under `/usr/local`: 3 shared-library entries, 29 headers.

```
/usr/local/lib/libncnn.so
/usr/local/lib/libncnn.so.1
/usr/local/lib/libncnn.so.1.0.20261020
```

The complete list is `stage/<arch>/.manifest/ncnn` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa ncnn
ls dists/8.0/*/ | grep '^ncnn-'
```

This writes `ncnn-<ver>-r0.tar.gz` (run time) and `ncnn-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add ncnn
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/ncnn-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/ncnn-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_ncnn`](../../tests/src/) links ncnn the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-ncnn`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-ncnn
/usr/local/bin/qnx-port-tests/test_ncnn
```

```
== ncnn ==
  ok   ...
PASS ncnn
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_ncnn` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_ncnn`](../../tests/src/) -- a program linked against ncnn the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - load_param_mem
   - load_model (no weights needed)
   - extract
   - 2x2 output
   - max pool of ReLU = [5 7; 13 12]
   - CPU: convolution + ReLU = [7.5 14.5; 0 0]
   - ncnn::get_cpu_count(): the system's number of CPUs
   - num_threads 1: one thread does the work
   - num_threads 4: four threads share the work
   - the same result with 1 and 4 threads
   - get_gpu_count(): the process goes on with or without a Vulkan loader
   - without a Vulkan device: use_vulkan_compute falls back to the CPU, same values
   - Vulkan: the network is loaded on the device and runs
   - Vulkan: convolution + ReLU = [7.5 14.5; 0 0], as on the CPU

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | ncnn 20260526-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/ncnn-20260526-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ncnn 20260526-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/aarch64le/ncnn-20260526-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ncnn 20260526-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/aarch64le/ncnn-20260526-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ncnn 20261020-r0 | ✅ PASS | 2026-12-01 | [log](../../tests/logs/8.0.6/aarch64le/ncnn-20261020-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ncnn 20261020-r1 | ✅ PASS | 2026-12-30 | [log](../../tests/logs/8.0.6/aarch64le/ncnn-20261020-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ncnn 20261020-r2 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/aarch64le/ncnn-20261020-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ncnn 20261020-r3 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/ncnn-20261020-r3.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | ncnn 20260526-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/ncnn-20260526-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ncnn 20260526-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/ncnn-20260526-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ncnn 20260526-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/ncnn-20260526-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ncnn 20261020-r0 | ✅ PASS | 2026-12-01 | [log](../../tests/logs/8.0.6/x86_64/ncnn-20261020-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ncnn 20261020-r1 | ✅ PASS | 2026-12-30 | [log](../../tests/logs/8.0.6/x86_64/ncnn-20261020-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ncnn 20261020-r2 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/ncnn-20261020-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ncnn 20261020-r3 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/ncnn-20261020-r3.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **20261020**. Kept from earlier: `20260526` ([recipe and patches](versions/20260526/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add ncnn=<version>`), sources in `ported/ncnn/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates ncnn`; port one with `scripts/port-update ncnn`.

<details><summary>recipe.sh</summary>

```bash
# ncnn: Tencent's neural-network inference framework, tuned for CPUs (x86 SSE/AVX,
# Arm NEON), with a Vulkan compute path for GPUs, as a shared library. Its
# threads are OpenMP's (Option::num_threads, by default one per CPU), here with
# LLVM's libomp, the openmp component: QNX's GCC has no OpenMP runtime of its
# own (patch 0002). Programs that link libncnn need neither -fopenmp nor libomp.
VERSION=20261020; GIT=https://github.com/Tencent/ncnn.git; REF=20261020
DEPS="openmp"
BUILDSYS=cmake
# Vulkan: the SDP has the loader (libvulkan.so.1), the drivers come with a
# board's graphics packages; a virtual machine or a board without one has no
# loader, and libncnn still has to load there. ncnn's own answer is its
# default: NCNN_SIMPLEVK, a loader of its own with its own copy of the Vulkan
# declarations. libncnn does not link libvulkan (and the build does not look
# for it): it opens libvulkan.so, then libvulkan.so.1, when a program first
# asks for a GPU (ncnn::get_gpu_count(), Option::use_vulkan_compute, which is
# off unless a program sets it; benchncnn's fourth argument), and reports no
# GPU when there is none -- the network then runs on the CPU.
# On a board the SDP's Vulkan loader needs QNX Screen running: without it the
# SDP's libraries end the process that opens a Vulkan device.
# The layers' compute shaders are kept as GLSL text in the library and
# compiled when a pipeline is created, by the glslang that ncnn pins as a
# submodule (cloned with the source), built into libncnn with hidden symbols:
# not the glslang component, whose shared libraries every user of libncnn
# would then need. Patch 0001 keeps that copy's symbols out of libncnn's
# exports, so it cannot be mixed up with the component's libglslang.so in a
# process that loads both.
# NCNN_VERSION: upstream puts the date of the build there, and in the file name of
# the library, when it is not given.
CMAKE_ARGS_EXTRA=( -DNCNN_VERSION="$VERSION" -DNCNN_SHARED_LIB=ON -DNCNN_VULKAN=ON -DNCNN_SIMPLEVK=ON -DNCNN_SYSTEM_GLSLANG=OFF
                   -DNCNN_OPENMP=ON -DNCNN_BUILD_TOOLS=OFF -DNCNN_BUILD_EXAMPLES=OFF -DNCNN_BUILD_BENCHMARK=ON -DNCNN_BUILD_TESTS=OFF -DNCNN_PYTHON=OFF -DNCNN_SIMPLEOCV=ON )
# The licences: ncnn's own and that of the glslang built into the library.
do_install() {
  DESTDIR="$STAGE" cmake --install "$B" || return 1
  local l="$STAGE$PREFIX/share/licenses/ncnn"
  install -Dm644 "$S/LICENSE.txt" "$l/LICENSE.txt" && install -m644 "$S/glslang/LICENSE.txt" "$l/LICENSE.glslang" || return 1
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
