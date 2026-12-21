# shaderc 2026.5

> Tools and libraries for Vulkan shader compilation (glslc, libshaderc)

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/google/shaderc.git (tag `v2026.5`) |
| Build system | CMake |
| QNX patches | 1 |
| Build dependencies | [`glslang`](../glslang/) [`spirv-tools`](../spirv-tools/) [`spirv-headers`](../spirv-headers/) |
| Run-time dependencies | [`glslang`](../glslang/) [`spirv-tools`](../spirv-tools/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_shaderc`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `shaderc` (programs, shared libraries, run-time data) and `shaderc-dev` (headers, pkg-config/CMake files, static libraries; needs `shaderc`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`shaderc`](https://openqnx.github.io/oss/package/x86_64/shaderc.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/shaderc.html)) · [`shaderc-dev`](https://openqnx.github.io/oss/package/x86_64/shaderc-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/shaderc-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add shaderc` (dependencies come along); one version: `apk add shaderc=<version>` | `apk del shaderc` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install shaderc` (dependencies first) | `oss-get remove shaderc` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`shaderc-dev` the same way, by its own name (`apk add shaderc-dev`, `oss-get install shaderc-dev`, by hand with its own file and list `shaderc-dev.list`); remove it before `shaderc`, which it needs.

```sh
# on the QNX target, as root
apk add shaderc shaderc-dev
apk add qnx-test-shaderc && /usr/local/bin/qnx-port-tests/test_shaderc    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del shaderc shaderc-dev qnx-test-shaderc
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/shaderc.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/shaderc.list
rm var/lib/manual/shaderc.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild shaderc` performs exactly the same steps (2–5) in one command.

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
./scripts/qnxbuild glslang spirv-tools spirv-headers
```

### 2. Get the upstream source

```bash
git clone --depth 1 -b v2026.5 --recurse-submodules --shallow-submodules \
    https://github.com/google/shaderc.git src/shaderc
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/shaderc < ports/shaderc/patches/0001-use-installed-deps.patch
```

**[`0001-use-installed-deps.patch`](patches/0001-use-installed-deps.patch)** — Option to build against installed SPIRV-Tools and glslang

> shaderc builds SPIRV-Tools and glslang from source trees checked out into
> third_party/ (by utils/git-sync-deps). Distributions build it against the
> installed libraries instead; so does this port (spirv-tools and glslang are
> ports of their own, the same Vulkan SDK release). With
> -DSHADERC_USE_INSTALLED_DEPS=ON, third_party/ takes the targets from the
> installed CMake packages (glslang, SPIRV, SPIRV-Tools, SPIRV-Tools-opt) and
> the include root from glslang's, and build-version.inc names the installed
> versions instead of running git describe in source trees that are not there.

Touches: `CMakeLists.txt`, `third_party/CMakeLists.txt` · Upstream status: Inappropriate (distribution build configuration; not QNX-specific)

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/shaderc -B build/$QNX_ARCH/shaderc -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DSHADERC_USE_INSTALLED_DEPS=ON \
      -DSHADERC_SKIP_TESTS=ON \
      -DSHADERC_SKIP_EXAMPLES=ON \
      -DSHADERC_SKIP_COPYRIGHT_CHECK=ON \
      -DSHADERC_ENABLE_WGSL_OUTPUT=OFF \
      -DBUILD_SHARED_LIBS=ON \
      -DPython_EXECUTABLE=/usr/bin/python3
cmake --build build/$QNX_ARCH/shaderc -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/shaderc
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- shaderc: Google's shader compiler collection -- glslc (a GCC/Clang-like command line GLSL/HLSL -> SPIR-V compiler) and libshaderc, the API Vulkan applications and ffmpeg/libplacebo/mpv compile shaders with.
- Built against the staged glslang and SPIRV-Tools rather than source trees in third_party/ (patch 0001: SHADERC_USE_INSTALLED_DEPS, as distributions do). No tests (gmock), examples or copyright check; Python on the build machine.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH shaderc`.

### 5. What it installs

13 files under `/usr/local`: 2 shared-library entries, 1 programs, 5 headers.

```
/usr/local/lib/libshaderc_shared.so
/usr/local/lib/libshaderc_shared.so.1
/usr/local/bin/glslc
```

The complete list is `stage/<arch>/.manifest/shaderc` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa shaderc
ls dists/8.0/*/ | grep '^shaderc-'
```

This writes `shaderc-<ver>-r0.tar.gz` (run time) and `shaderc-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add shaderc
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/shaderc-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/shaderc-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_shaderc`](../../tests/src/) links shaderc the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-shaderc`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-shaderc
/usr/local/bin/qnx-port-tests/test_shaderc
```

```
== shaderc ==
  ok   ...
PASS shaderc
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_shaderc` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_shaderc`](../../tests/src/) -- a program linked against shaderc the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - glslc compiles a fragment shader (stage from the extension, -D macro)
   - SPIR-V magic
   - spirv-val: valid
   - the -DSCALE=0.25 constant is in the module
   - glslc -E preprocesses
   - glslc -S emits SPIR-V assembly
   - without -DSCALE: an error naming SCALE
   - HLSL front end
   - -O for Vulkan 1.2
   - glslc -M: dependency output

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | shaderc 2026.2-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/aarch64le/shaderc-2026.2-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | shaderc 2026.2-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/aarch64le/shaderc-2026.2-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | shaderc 2026.4-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/shaderc-2026.4-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | shaderc 2026.4-r1 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/shaderc-2026.4-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | shaderc 2026.5-r0 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/shaderc-2026.5-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | shaderc 2026.5-r1 | ✅ PASS | 2026-12-18 | [log](../../tests/logs/8.0.6/aarch64le/shaderc-2026.5-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | shaderc 2026.5-r2 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/aarch64le/shaderc-2026.5-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | shaderc 2026.2-r0 | ✅ PASS | 2026-11-04 | [log](../../tests/logs/x86_64/shaderc-2026.2-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | shaderc 2026.2-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/x86_64/shaderc-2026.2-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | shaderc 2026.4-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/shaderc-2026.4-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | shaderc 2026.4-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/shaderc-2026.4-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | shaderc 2026.5-r0 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/shaderc-2026.5-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | shaderc 2026.5-r1 | ✅ PASS | 2026-12-18 | [log](../../tests/logs/8.0.6/x86_64/shaderc-2026.5-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | shaderc 2026.5-r2 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/x86_64/shaderc-2026.5-r2.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **2026.5**. Kept from earlier: `2026.2` ([recipe and patches](versions/2026.2/)), `2026.4` ([recipe and patches](versions/2026.4/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add shaderc=<version>`), sources in `ported/shaderc/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates shaderc`; port one with `scripts/port-update shaderc`.

<details><summary>recipe.sh</summary>

```bash
# shaderc: Google's shader compiler collection -- glslc (a GCC/Clang-like
# command line GLSL/HLSL -> SPIR-V compiler) and libshaderc, the API Vulkan
# applications and ffmpeg/libplacebo/mpv compile shaders with.
VERSION=2026.5; GIT=https://github.com/google/shaderc.git; REF=v2026.5
DEPS="glslang spirv-tools spirv-headers"
BUILDSYS=cmake
# Built against the staged glslang and SPIRV-Tools rather than source trees in
# third_party/ (patch 0001: SHADERC_USE_INSTALLED_DEPS, as distributions do).
# No tests (gmock), examples or copyright check; Python on the build machine.
CMAKE_ARGS_EXTRA=( -DSHADERC_USE_INSTALLED_DEPS=ON -DSHADERC_SKIP_TESTS=ON -DSHADERC_SKIP_EXAMPLES=ON
                   -DSHADERC_SKIP_COPYRIGHT_CHECK=ON -DSHADERC_ENABLE_WGSL_OUTPUT=OFF
                   -DBUILD_SHARED_LIBS=ON -DPython_EXECUTABLE=/usr/bin/python3 )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
