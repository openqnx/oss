# libplacebo 7.387.0

> GPU-accelerated video and image rendering library (the renderer of mpv)

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://code.videolan.org/videolan/libplacebo.git (tag `v7.387.0`) |
| Build system | Meson |
| QNX patches | 0 |
| Build dependencies | [`lcms2`](../lcms2/) |
| Run-time dependencies | [`lcms2`](../lcms2/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_libplacebo`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `libplacebo` (programs, shared libraries, run-time data) and `libplacebo-dev` (headers, pkg-config/CMake files, static libraries; needs `libplacebo`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`libplacebo`](https://openqnx.github.io/oss/package/x86_64/libplacebo.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libplacebo.html)) · [`libplacebo-dev`](https://openqnx.github.io/oss/package/x86_64/libplacebo-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libplacebo-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add libplacebo` (dependencies come along); one version: `apk add libplacebo=<version>` | `apk del libplacebo` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install libplacebo` (dependencies first) | `oss-get remove libplacebo` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`libplacebo-dev` the same way, by its own name (`apk add libplacebo-dev`, `oss-get install libplacebo-dev`, by hand with its own file and list `libplacebo-dev.list`); remove it before `libplacebo`, which it needs.

```sh
# on the QNX target, as root
apk add libplacebo libplacebo-dev
apk add qnx-test-libplacebo && /usr/local/bin/qnx-port-tests/test_libplacebo    # its on-target test, from tests-8.0.6-<arch>-l
apk del libplacebo libplacebo-dev qnx-test-libplacebo
```

By hand (B-2), from the release `packages-8.0.6-<arch>-l`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-l/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/libplacebo.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/libplacebo.list
rm var/lib/manual/libplacebo.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild libplacebo` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (2 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild lcms2
```

<details><summary>Full build chain (2)</summary>

[`lcms2`](../lcms2/) [`zlib`](../zlib/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b v7.387.0 --recurse-submodules --shallow-submodules \
    https://code.videolan.org/videolan/libplacebo.git src/libplacebo
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

```bash
meson setup build/$QNX_ARCH/libplacebo src/libplacebo \
      --cross-file $QNX_MESON_DIR/meson-$QNX_ARCH.ini \
      --native-file $QNX_MESON_DIR/meson-native.ini \
      --prefix=/usr/local --buildtype=release --default-library=both \
      -Dopengl=enabled \
      -Dgl-proc-addr=disabled \
      -Dvulkan=disabled \
      -Dvk-proc-addr=disabled \
      -Dd3d11=disabled \
      -Dshaderc=disabled \
      -Dglslang=disabled \
      -Dlcms=enabled \
      -Ddovi=enabled \
      -Dlibdovi=disabled \
      -Dxxhash=disabled \
      -Dunwind=disabled \
      -Ddemos=false \
      -Dtests=false \
      -Dbench=false \
      -Dfuzz=false
ninja -C build/$QNX_ARCH/libplacebo
DESTDIR=$STAGE ninja -C build/$QNX_ARCH/libplacebo install
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- libplacebo: the GPU video rendering library of mpv -- scaling, colour management, tone mapping, HDR, frame mixing, as GLSL shaders run through a small GPU abstraction. mpv requires it (>= 7.387.0), for both of its GPU video outputs and for its colour-space helpers. The git tag, not a release archive: the build takes glad (the OpenGL loader generator), Jinja and MarkupSafe (glad's and the GLSL preprocessor's templates) and fast_float from the repository's submodules under 3rdparty/, and the archives do not carry them.
- - opengl: the one renderer built. Its loader (glad: desktop GL, GLES and EGL in one header) is generated at build time by the build machine's python3 from the submodules (meson.build puts 3rdparty/{glad,jinja/src, markupsafe/src} on PYTHONPATH: no Python module has to be installed). Nothing of GL is linked: the application hands in its context and its function loader. - gl-proc-addr off: libplacebo's own loader (dlopen/dlsym of the GL library) is only offered when meson finds a libdl (src/opengl/meson.build: cc.find_library('dl')), and QNX has none -- dlopen() is in libc. mpv passes its own loader (eglGetProcAddress), so nothing is lost for it. - vulkan, d3d11 off, and with them the SPIR-V compilers (shaderc, glslang: only those two renderers need SPIR-V; the OpenGL renderer takes GLSL). The Vulkan headers in 3rdparty/ are still on the include path -- the public <libplacebo/vulkan.h> is installed either way -- but no Vulkan code is built and libplacebo.pc says pl_has_vulkan=0. - lcms: ICC profiles (lcms2). dovi: Dolby Vision reshaping, built in; libdovi (a Rust library, RPU parsing) is not ported. - xxhash off: the internal SipHash is used. With it on, meson.build adds the "includedir" variable of libxxhash.pc to the include path, which in this cross build is /usr/local/include of the build machine. - unwind off (no libunwind in DEPS; QNX has no <execinfo.h> either, so libplacebo's own crash backtraces are simply not printed). - no demos (SDL/GLFW windows, the plplay player), no tests, no benchmarks.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH libplacebo`.

### 5. What it installs

39 files under `/usr/local`: 2 shared-library entries, 35 headers.

```
/usr/local/lib/libplacebo.so
/usr/local/lib/libplacebo.so.387
```

The complete list is `stage/<arch>/.manifest/libplacebo` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa libplacebo
ls dists/8.0/*/ | grep '^libplacebo-'
```

This writes `libplacebo-<ver>-r0.tar.gz` (run time) and `libplacebo-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add libplacebo
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/libplacebo-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/libplacebo-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_libplacebo`](../../tests/src/) links libplacebo the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-libplacebo`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-l`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-libplacebo
/usr/local/bin/qnx-port-tests/test_libplacebo
```

```
== libplacebo ==
  ok   ...
PASS libplacebo
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_libplacebo` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_libplacebo`](../../tests/src/) -- a program linked against libplacebo the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - headers: API version 387
   - pl_version() names v7.387.0
   - pl_log_create (links only against the same API version)
   - BT.709 primaries: R .64/.33, G .30/.60, B .15/.06
   - BT.709 white point is D65 (.3127/.3290)
   - PQ 1.0 is 10000 cd/m2
   - 10000 cd/m2 is PQ 1.0
   - SDR white (1.0) is 203 cd/m2
   - pl_color_space_equal tells sRGB from BT.709
   - dummy GPU created
   - the dummy GPU has the rgba8 format
   - 4x4 rgba8 texture
   - pl_tex_upload and pl_tex_download succeed
   - the 64 bytes come back unchanged
   - pl_shader_alloc
   - pl_shader_linearize(sRGB)
   - the shader is a GLSL function with the name it reports
   - it takes a colour and returns a colour
   - filter table: lanczos
   - filter table: an unknown name is NULL

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libplacebo 7.387.0-r0 | ✅ PASS | 2026-12-10 | [log](../../tests/logs/8.0.6/aarch64le/libplacebo-7.387.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libplacebo 7.387.0-r1 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/aarch64le/libplacebo-7.387.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libplacebo 7.387.0-r2 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/libplacebo-7.387.0-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libplacebo 7.387.0-r3 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/libplacebo-7.387.0-r3.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libplacebo 7.387.0-r0 | ✅ PASS | 2026-12-10 | [log](../../tests/logs/8.0.6/x86_64/libplacebo-7.387.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libplacebo 7.387.0-r1 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/libplacebo-7.387.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libplacebo 7.387.0-r2 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/libplacebo-7.387.0-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libplacebo 7.387.0-r3 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/libplacebo-7.387.0-r3.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **7.387.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add libplacebo=<version>`), sources in `ported/libplacebo/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates libplacebo`; port one with `scripts/port-update libplacebo`.

<details><summary>recipe.sh</summary>

```bash
# libplacebo: the GPU video rendering library of mpv -- scaling, colour
# management, tone mapping, HDR, frame mixing, as GLSL shaders run through
# a small GPU abstraction. mpv requires it (>= 7.387.0), for both of its
# GPU video outputs and for its colour-space helpers.
# The git tag, not a release archive: the build takes glad (the OpenGL
# loader generator), Jinja and MarkupSafe (glad's and the GLSL
# preprocessor's templates) and fast_float from the repository's
# submodules under 3rdparty/, and the archives do not carry them.
VERSION=7.387.0; GIT=https://code.videolan.org/videolan/libplacebo.git; REF=v7.387.0
DEPS="lcms2"
BUILDSYS=meson
# - opengl: the one renderer built. Its loader (glad: desktop GL, GLES and
#   EGL in one header) is generated at build time by the build machine's
#   python3 from the submodules (meson.build puts 3rdparty/{glad,jinja/src,
#   markupsafe/src} on PYTHONPATH: no Python module has to be installed).
#   Nothing of GL is linked: the application hands in its context and its
#   function loader.
# - gl-proc-addr off: libplacebo's own loader (dlopen/dlsym of the GL
#   library) is only offered when meson finds a libdl
#   (src/opengl/meson.build: cc.find_library('dl')), and QNX has none --
#   dlopen() is in libc. mpv passes its own loader (eglGetProcAddress), so
#   nothing is lost for it.
# - vulkan, d3d11 off, and with them the SPIR-V compilers (shaderc, glslang:
#   only those two renderers need SPIR-V; the OpenGL renderer takes GLSL).
#   The Vulkan headers in 3rdparty/ are still on the include path -- the
#   public <libplacebo/vulkan.h> is installed either way -- but no Vulkan
#   code is built and libplacebo.pc says pl_has_vulkan=0.
# - lcms: ICC profiles (lcms2). dovi: Dolby Vision reshaping, built in;
#   libdovi (a Rust library, RPU parsing) is not ported.
# - xxhash off: the internal SipHash is used. With it on, meson.build adds
#   the "includedir" variable of libxxhash.pc to the include path, which in
#   this cross build is /usr/local/include of the build machine.
# - unwind off (no libunwind in DEPS; QNX has no <execinfo.h> either, so
#   libplacebo's own crash backtraces are simply not printed).
# - no demos (SDL/GLFW windows, the plplay player), no tests, no benchmarks.
MESON_ARGS_EXTRA=( -Dopengl=enabled -Dgl-proc-addr=disabled
                   -Dvulkan=disabled -Dvk-proc-addr=disabled -Dd3d11=disabled
                   -Dshaderc=disabled -Dglslang=disabled
                   -Dlcms=enabled -Ddovi=enabled -Dlibdovi=disabled
                   -Dxxhash=disabled -Dunwind=disabled
                   -Ddemos=false -Dtests=false -Dbench=false -Dfuzz=false )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
