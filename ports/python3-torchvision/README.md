# python3-torchvision 0.29.2

> Image operators, image file decoding/encoding and transforms for PyTorch (import torchvision), on python3-torch

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/pytorch/vision.git (tag `v0.29.2`) |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | [`python3-torch`](../python3-torch/) [`pytorch`](../pytorch/) [`python3`](../python3/) [`numpy`](../numpy/) [`python3-pillow`](../python3-pillow/) [`libpng`](../libpng/) [`libjpeg-turbo`](../libjpeg-turbo/) [`libwebp`](../libwebp/) |
| Run-time dependencies | [`libjpeg-turbo`](../libjpeg-turbo/) [`libpng`](../libpng/) [`libwebp`](../libwebp/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_python3_torchvision`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `python3-torchvision`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`python3-torchvision`](https://openqnx.github.io/oss/package/x86_64/python3-torchvision.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/python3-torchvision.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add python3-torchvision` (dependencies come along); one version: `apk add python3-torchvision=<version>` | `apk del python3-torchvision` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install python3-torchvision` (dependencies first) | `oss-get remove python3-torchvision` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-python3-torchvision && /usr/local/bin/qnx-port-tests/test_python3_torchvision    # its on-target test, from tests-8.0.6-<arch>-p
apk del python3-torchvision qnx-test-python3-torchvision
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/python3-torchvision.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/python3-torchvision.list
rm var/lib/manual/python3-torchvision.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild python3-torchvision` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (47 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild python3-torch pytorch python3 numpy python3-pillow libpng libjpeg-turbo libwebp
```

<details><summary>Full build chain (47)</summary>

[`abseil`](../abseil/) [`brotli`](../brotli/) [`bzip2`](../bzip2/) [`expat`](../expat/) [`freetype`](../freetype/) [`fribidi`](../fribidi/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`giflib`](../giflib/) [`glib`](../glib/) [`graphite2`](../graphite2/) [`harfbuzz`](../harfbuzz/) [`icu`](../icu/) [`lcms2`](../lcms2/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libjpeg-turbo`](../libjpeg-turbo/) [`libpng`](../libpng/) [`libraqm`](../libraqm/) [`libtiff`](../libtiff/) [`libunistring`](../libunistring/) [`libwebp`](../libwebp/) [`ncurses`](../ncurses/) [`numpy`](../numpy/) [`openblas`](../openblas/) [`openjpeg`](../openjpeg/) [`openssl`](../openssl/) [`pcre2`](../pcre2/) [`protobuf`](../protobuf/) [`python3`](../python3/) [`python3-filelock`](../python3-filelock/) [`python3-fsspec`](../python3-fsspec/) [`python3-jinja2`](../python3-jinja2/) [`python3-markupsafe`](../python3-markupsafe/) [`python3-mpmath`](../python3-mpmath/) [`python3-networkx`](../python3-networkx/) [`python3-pillow`](../python3-pillow/) [`python3-setuptools`](../python3-setuptools/) [`python3-sympy`](../python3-sympy/) [`python3-torch`](../python3-torch/) [`python3-typing-extensions`](../python3-typing-extensions/) [`pytorch`](../pytorch/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b v0.29.2 --recurse-submodules --shallow-submodules \
    https://github.com/pytorch/vision.git src/python3-torchvision
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/python3-torchvision; B=build/$QNX_ARCH/python3-torchvision; mkdir -p $B
```

```bash
do_configure() {
  local pt="$STAGE$PREFIX/opt/pytorch" sp="$STAGE$PREFIX/lib/python$QNX_PYV/site-packages" w="$WS/dist/$HOST_TORCH_WHL"
  local tv; tv=$(sed -n 's/^VERSION=\([^;]*\).*/\1/p' "$WS/ports/pytorch/recipe.sh")
  [ "$tv" = 2.16.0 ] || { echo "ports/pytorch builds $tv, the build-machine torch here is 2.16.0: update HOST_TORCH_*"; return 1; }
  [ -f "$pt/lib/libtorch_cpu.so" ] && [ -f "$pt/include/torch/csrc/stable/library.h" ] || { echo "no staged libtorch in $pt: build the pytorch component first"; return 1; }
  [ -f "$sp/torch/__init__.py" ] || { echo "no staged torch package: build python3-torch first"; return 1; }
  mkdir -p "$WS/dist"
  [ -f "$w" ] || curl -fsSL -o "$w" "$HOST_TORCH_URL" || return 1
  echo "$HOST_TORCH_SHA256  $w" | sha256sum -c --status || { echo "checksum mismatch: $w"; rm -f "$w"; return 1; }
  # setup.py's own imports (packaging; distutils comes from setuptools).
  qnx_py_venv "setuptools>=77" packaging "$w" || return 1
  _tx_tools
}
```

```bash
do_build() {
  local st="$STAGE$PREFIX"
  rm -rf "$S/build" "$B/wheel" && mkdir -p "$B/wheel" && cd "$S" || return 1
  PATH="$B/bin:$B/venv/bin:$PATH" PYTHONPATH="$B/py" QNX_TORCH_STAGE="$st/opt/pytorch" \
  CC="$B/bin/qnx-cc" CXX="$B/bin/qnx-c++" LDSHARED="$B/bin/qnx-cc -shared" LDCXXSHARED="$B/bin/qnx-c++ -shared" \
  CFLAGS="-O2 -D_QNX_SOURCE -I$st/include/python$QNX_PYV -isystem $st/include $QNX_PREFIX_MAP_FLAGS" \
  CXXFLAGS="-O2 -D_QNX_SOURCE -I$st/include/python$QNX_PYV -isystem $st/include $QNX_PREFIX_MAP_FLAGS" \
  LDFLAGS="-Wl,--push-state,--no-as-needed,-lc,--pop-state -Wl,--build-id=md5 -L$st/lib -Wl,-rpath-link,$st/lib -Wl,-rpath-link,$st/opt/pytorch/lib -Wl,-rpath,$PT_LIBDIR" \
  TORCH_DONT_CHECK_COMPILER_ABI=1 MAX_JOBS="$(nproc)" \
  TORCHVISION_INCLUDE="$B/jpeg-include" TORCHVISION_LIBRARY="$st/lib" \
  TORCHVISION_USE_PNG=1 TORCHVISION_USE_JPEG=1 TORCHVISION_USE_WEBP=1 TORCHVISION_USE_NVJPEG=0 FORCE_CUDA=0 \
  BUILD_VERSION="$VERSION" \
  _PYTHON_SYSCONFIGDATA_NAME=_sysconfigdata__qnx_ _PYTHON_HOST_PLATFORM="qnx_8_0_0_$QNX_CPU" \
  "$B/venv/bin/python" -m build --wheel --no-isolation --outdir "$B/wheel" . || return 1
}
```

```bash
do_install() {
  local sp="$STAGE$PREFIX/lib/python$QNX_PYV/site-packages" re="$QNX_HOST/usr/bin/nto${QNX_CPU}-readelf" f n
  qnx_py_install || return 1
  for n in _C_stable image_stable; do
    f=$(ls "$sp"/torchvision/$n.*so 2>/dev/null | head -1)
    [ -n "$f" ] || { echo "no torchvision/$n module: $(ls "$sp/torchvision" | grep '\.so')"; return 1; }
    echo "-- $(basename "$f"):"; "$re" -d "$f" | grep -E 'NEEDED|RPATH|RUNPATH' | sed 's/^ *0x[0-9a-f]* */   /'
    "$re" -d "$f" | grep -E 'RPATH|RUNPATH' | grep -qF "$PT_LIBDIR" || { echo "$(basename "$f") has no run path $PT_LIBDIR"; return 1; }
    ! "$re" -d "$f" | grep -q 'NEEDED.*libpython' || { echo "$(basename "$f") links libpython"; return 1; }
    for l in libc10.so libtorch_cpu.so; do
      "$re" -d "$f" | grep -q "NEEDED.*\[$l\]" || { echo "$(basename "$f") does not need $l"; return 1; }
    done
  done
  for l in libpng16.so libjpeg.so libwebp.so; do
    "$re" -d "$f" | grep -q "NEEDED.*\[$l" || { echo "image_stable does not link $l (format left out)"; return 1; }
  done
  grep -q "^__version__ = '$VERSION'" "$sp/torchvision/version.py" || { echo "torchvision/version.py: $(head -1 "$sp/torchvision/version.py")"; return 1; }
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- torchvision: datasets-free image tools for PyTorch -- the C++ operators (torchvision.ops: nms, roi_align, roi_pool, ps_roi_*, deform_conv2d), image file decoding and encoding (torchvision.io: JPEG, PNG, WebP, GIF), transforms (v1 and v2) and the model definitions, for the python3-torch component. Which release: 0.29.2 is upstream's newest (no 0.30 tag exists; main is 0.30.0a0). From 0.29 on torchvision is built against PyTorch's stable C ABI (setup.py: TORCH_TARGET_VERSION 2.14, requirement torch>=2.14), so 0.29 is the release for torch 2.14 and every later torch, 2.16.0 here included. What is built (upstream's setup.py, unchanged): two extension modules that torchvision loads with torch.ops.load_library -- _C_stable (the operators) and image_stable (decoders/encoders, linked to the ported libjpeg-turbo, libpng and libwebp; GIF by the giflib copy in torchvision's sources). Both are Python limited-API modules (_C_stable.so, image_stable.so, the names of upstream's wheels) that link libtorch, not libtorch_python. Not built: CUDA/ROCm/MPS kernels and nvJPEG (CPU only, like the pytorch component). Video decoding is no longer part of torchvision (0.29 has no io/video sources; upstream moved it to torchcodec), so ffmpeg is not involved.
- Imported, not linked: torch (whose libtorch lives in opt/pytorch, which no package lists as provided -- porting-hazards 222), numpy, pillow. libpng, libjpeg-turbo and libwebp are found from the modules' DT_NEEDED.
- Where the pytorch component installs libtorch on a target. QNX's loader does not expand $ORIGIN and takes DT_RPATH first, so the modules get this absolute run path.
- setup.py imports torch and builds with torch.utils.cpp_extension. A cross build cannot import the target's torch, so the build venv gets upstream's Linux CPU wheel of the same release, for the build machine only: its Python code (cpp_extension) runs, none of its files is packaged, and its headers and libraries are not used (see the sitecustomize below).
- The build helpers, in $B/bin and $B/py: - qnx-cc / qnx-c++: the QNX compilers as one word each. cpp_extension's ninja build takes the C compiler's arguments (compiler_so[1:]) as flags and runs $CXX: with CC="qcc -V<target>" q++ would get qcc's -V as well. They also turn two GCC-only argument forms into qcc's (see below). - libpng-config: setup.py asks it for libpng's directories; the staged one prints target paths (/usr/local/...), this one the staged ones. - jpeg-include/: what setup.py looks for (TORCHVISION_INCLUDE: jpeglib.h, webp/decode.h) and adds as -I. Not the whole staged include directory: as -I it would come before libtorch's headers, and the fmt component's headers there would hide the fmt copy libtorch was built with. - sitecustomize.py: with QNX_TORCH_STAGE set, cpp_extension's include_paths() and library_paths() name the staged libtorch (opt/pytorch/include, .../lib) instead of the build-machine wheel's, so the modules are compiled against the headers of the libtorch they load with. Python imports sitecustomize in every process, including the build backend's.
- !/bin/sh
- The wheel, by upstream's setup.py (python -m build, setuptools backend): - the target's sysconfig data (_PYTHON_SYSCONFIGDATA_NAME) and platform; - CFLAGS: _QNX_SOURCE (cpp_extension compiles with -std=c++20, which hides POSIX in QNX's headers), the target's Python headers, the staged headers after every -I (-isystem: zlib.h for png.h), the build-path map; - LDFLAGS: libc always (porting-hazards: --as-needed), the staged libraries, and the absolute run path of libtorch; - TORCH_DONT_CHECK_COMPILER_ABI: cpp_extension's check runs the compiler as if it were the build machine's g++; - BUILD_VERSION: __version__ is "0.29.2", as upstream's wheels (a build from git appends the commit); - TORCHVISION_USE_NVJPEG=0, FORCE_CUDA=0: CPU only.
- Unpacked into site-packages; then the checks: both modules are there, they need libtorch (c10, torch, torch_cpu) by the absolute run path, not libpython; image_stable links the three image libraries (setup.py only warns when one is missing, and the module would quietly lack that format).

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH python3-torchvision`.

### 5. What it installs

192 files under `/usr/local`.

The complete list is `stage/<arch>/.manifest/python3-torchvision` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa python3-torchvision
ls dists/8.0/*/ | grep '^python3-torchvision-'
```

This writes `python3-torchvision-<ver>-r0.tar.gz` (run time), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add python3-torchvision
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/python3-torchvision-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/python3-torchvision-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_python3_torchvision`](../../tests/src/) links python3-torchvision the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-python3-torchvision`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-p`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-python3-torchvision
/usr/local/bin/qnx-port-tests/test_python3_torchvision
```

```
== python3-torchvision ==
  ok   ...
PASS python3-torchvision
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_python3_torchvision` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_python3_torchvision`](../../tests/src/) -- a program linked against python3-torchvision the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - torchvision.__version__ is 0.29.2 (…)
   - the installed distribution \"torchvision\" is 0.29.2
   - the operators' C++ extension (_C_stable) is loaded
   - the image C++ extension (image_stable) is loaded
   - roi_align
   - CPU build: _cuda_version() is -1
   - nms keeps [3, 2] at IoU 0.5
   - nms keeps all four at IoU 0.96, by score
   - nms at IoU 0.8 drops only box 0 (IoU 0.952)
   - batched_nms: classes are suppressed separately
   - nms of no boxes is empty
   - box_iou: 81/119, 0, 1, 0
   - box_area
   - xyxy
   - generalized_box_iou of disjoint boxes: -(900 - 200)/900
   - clip_boxes_to_image
   - masks_to_boxes
   - roi_align output shape (2, 2, 2, 2)
   - roi_align of a one-pixel box is the pixel value
   - roi_pool takes each bin's maximum
   - ps_roi_pool output shape
   - roi_align backward: the gradient of the sum has total 8 (4 bins x 2 channels)
   - deform_conv2d with zero offsets equals conv2d
   - deform_conv2d v2: mask 0.5 halves the result
   - encode_png writes a PNG signature
   - ... and 36 more

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-torchvision 0.29.2-r0 | ✅ PASS | 2026-12-19 | [log](../../tests/logs/8.0.6/aarch64le/python3-torchvision-0.29.2-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-torchvision 0.29.2-r0 | ✅ PASS | 2026-12-22 | [log](../../tests/logs/8.0.6/aarch64le/python3-torchvision-0.29.2-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-torchvision 0.29.2-r1 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/python3-torchvision-0.29.2-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-torchvision 0.29.2-r0 | ✅ PASS | 2026-12-19 | [log](../../tests/logs/8.0.6/x86_64/python3-torchvision-0.29.2-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-torchvision 0.29.2-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/x86_64/python3-torchvision-0.29.2-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-torchvision 0.29.2-r1 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/python3-torchvision-0.29.2-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **0.29.2**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add python3-torchvision=<version>`), sources in `ported/python3-torchvision/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates python3-torchvision`; port one with `scripts/port-update python3-torchvision`.

<details><summary>recipe.sh</summary>

```bash
VERSION=0.29.2; GIT=https://github.com/pytorch/vision.git; REF=v0.29.2
# torchvision: datasets-free image tools for PyTorch -- the C++ operators
# (torchvision.ops: nms, roi_align, roi_pool, ps_roi_*, deform_conv2d), image
# file decoding and encoding (torchvision.io: JPEG, PNG, WebP, GIF),
# transforms (v1 and v2) and the model definitions, for the python3-torch
# component.
#
# Which release: 0.29.2 is upstream's newest (no 0.30 tag exists; main is
# 0.30.0a0). From 0.29 on torchvision is built against PyTorch's stable C ABI
# (setup.py: TORCH_TARGET_VERSION 2.14, requirement torch>=2.14), so 0.29 is
# the release for torch 2.14 and every later torch, 2.16.0 here included.
#
# What is built (upstream's setup.py, unchanged): two extension modules that
# torchvision loads with torch.ops.load_library -- _C_stable (the operators)
# and image_stable (decoders/encoders, linked to the ported libjpeg-turbo,
# libpng and libwebp; GIF by the giflib copy in torchvision's sources). Both
# are Python limited-API modules (_C_stable.so, image_stable.so, the names
# of upstream's wheels) that link libtorch, not
# libtorch_python. Not built: CUDA/ROCm/MPS kernels and nvJPEG (CPU only,
# like the pytorch component). Video decoding is no longer part of
# torchvision (0.29 has no io/video sources; upstream moved it to
# torchcodec), so ffmpeg is not involved.
DEPS="python3-torch pytorch python3 numpy python3-pillow libpng libjpeg-turbo libwebp"
# Imported, not linked: torch (whose libtorch lives in opt/pytorch, which no
# package lists as provided -- porting-hazards 222), numpy, pillow.
# libpng, libjpeg-turbo and libwebp are found from the modules' DT_NEEDED.
RUNTIME_DEPS="python3-torch pytorch python3 numpy python3-pillow"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"      # QNX_PYV, the build venv, qnx_py_install
# Where the pytorch component installs libtorch on a target. QNX's loader does
# not expand $ORIGIN and takes DT_RPATH first, so the modules get this
# absolute run path.
PT_LIBDIR="$PREFIX/opt/pytorch/lib"
# setup.py imports torch and builds with torch.utils.cpp_extension. A cross
# build cannot import the target's torch, so the build venv gets upstream's
# Linux CPU wheel of the same release, for the build machine only: its Python
# code (cpp_extension) runs, none of its files is packaged, and its headers and
# libraries are not used (see the sitecustomize below).
HOST_TORCH_WHL=torch-2.16.0+cpu-cp314-cp314-manylinux_2_28_x86_64.whl
HOST_TORCH_URL=https://download-r2.pytorch.org/whl/cpu/torch-2.16.0%2Bcpu-cp314-cp314-manylinux_2_28_x86_64.whl
HOST_TORCH_SHA256=829879eec072385f61e5bd371a2e55fd8e6e23068e58eb6562ea5c933a3fd47e
do_configure() {
  local pt="$STAGE$PREFIX/opt/pytorch" sp="$STAGE$PREFIX/lib/python$QNX_PYV/site-packages" w="$WS/dist/$HOST_TORCH_WHL"
  local tv; tv=$(sed -n 's/^VERSION=\([^;]*\).*/\1/p' "$WS/ports/pytorch/recipe.sh")
  [ "$tv" = 2.16.0 ] || { echo "ports/pytorch builds $tv, the build-machine torch here is 2.16.0: update HOST_TORCH_*"; return 1; }
  [ -f "$pt/lib/libtorch_cpu.so" ] && [ -f "$pt/include/torch/csrc/stable/library.h" ] || { echo "no staged libtorch in $pt: build the pytorch component first"; return 1; }
  [ -f "$sp/torch/__init__.py" ] || { echo "no staged torch package: build python3-torch first"; return 1; }
  mkdir -p "$WS/dist"
  [ -f "$w" ] || curl -fsSL -o "$w" "$HOST_TORCH_URL" || return 1
  echo "$HOST_TORCH_SHA256  $w" | sha256sum -c --status || { echo "checksum mismatch: $w"; rm -f "$w"; return 1; }
  # setup.py's own imports (packaging; distutils comes from setuptools).
  qnx_py_venv "setuptools>=77" packaging "$w" || return 1
  _tx_tools
}
# The build helpers, in $B/bin and $B/py:
#  - qnx-cc / qnx-c++: the QNX compilers as one word each. cpp_extension's
#    ninja build takes the C compiler's arguments (compiler_so[1:]) as flags
#    and runs $CXX: with CC="qcc -V<target>" q++ would get qcc's -V as well.
#    They also turn two GCC-only argument forms into qcc's (see below).
#  - libpng-config: setup.py asks it for libpng's directories; the staged
#    one prints target paths (/usr/local/...), this one the staged ones.
#  - jpeg-include/: what setup.py looks for (TORCHVISION_INCLUDE: jpeglib.h,
#    webp/decode.h) and adds as -I. Not the whole staged include directory:
#    as -I it would come before libtorch's headers, and the fmt component's
#    headers there would hide the fmt copy libtorch was built with.
#  - sitecustomize.py: with QNX_TORCH_STAGE set, cpp_extension's
#    include_paths() and library_paths() name the staged libtorch
#    (opt/pytorch/include, .../lib) instead of the build-machine wheel's, so
#    the modules are compiled against the headers of the libtorch they load
#    with. Python imports sitecustomize in every process, including the
#    build backend's.
_tx_tools() {
  local st="$STAGE$PREFIX" f
  mkdir -p "$B/bin" "$B/py" "$B/jpeg-include" || return 1
  # What GCC takes and qcc does not, both stop qcc with "Can't specify -P,
  # -C, -E, -c or -S with -o and have multiple files":
  #  - a second -c: the ninja rule is "$cflags -c $in" and distutils'
  #    compiler arguments in $cflags already end in -c. One is kept.
  #  - "-MMD -MF <file>": the qcc driver does not know -MF, and takes <file>
  #    for a second input. Passed to the preprocessor instead, as CMake's QCC
  #    module does (-Wp,-MD,<file>): "-Wp,-MMD,<file>".
  local w='c=0; d=0; for a; do shift; if [ $d = 1 ]; then set -- "$@" "-Wp,-MMD,$a"; d=0; continue; fi; case "$a" in -c) [ $c = 1 ] && continue; c=1 ;; -MMD) continue ;; -MF) d=1; continue ;; esac; set -- "$@" "$a"; done'
  printf '#!/bin/sh\n%s\nexec "%s" -V%s "$@"\n' "$w" "$QNX_HOST/usr/bin/qcc" "$QCC_TARGET" > "$B/bin/qnx-cc"
  printf '#!/bin/sh\n%s\nexec "%s" -V%s_cxx "$@"\n' "$w" "$QNX_HOST/usr/bin/q++" "$QCC_TARGET" > "$B/bin/qnx-c++"
  cat > "$B/bin/libpng-config" <<EOF
#!/bin/sh
case "\$1" in
  --version) sh "$st/bin/libpng-config" --version ;;
  --I_opts) echo "-I$st/include/libpng16" ;;
  --libdir) echo "$st/lib" ;;
  *) exit 1 ;;
esac
EOF
  chmod 755 "$B/bin/qnx-cc" "$B/bin/qnx-c++" "$B/bin/libpng-config"
  rm -rf "$B/jpeg-include"/* && for f in jpeglib.h jconfig.h jmorecfg.h jerror.h webp; do
    [ -e "$st/include/$f" ] || { echo "no staged $f"; return 1; }
    ln -s "$st/include/$f" "$B/jpeg-include/$f" || return 1
  done
  cat > "$B/py/sitecustomize.py" <<'PY'
import os
_st = os.environ.get("QNX_TORCH_STAGE")
if _st:
    import torch.utils.cpp_extension as _ce
    _inc = os.path.join(_st, "include")
    def include_paths(device_type="cpu", torch_include_dirs=True):
        return [_inc, os.path.join(_inc, "torch", "csrc", "api", "include")] if torch_include_dirs else []
    def library_paths(device_type="cpu", torch_include_dirs=True, cross_target_platform=None):
        return [os.path.join(_st, "lib")] if torch_include_dirs else []
    _ce.include_paths, _ce.library_paths = include_paths, library_paths
PY
}
# The wheel, by upstream's setup.py (python -m build, setuptools backend):
#  - the target's sysconfig data (_PYTHON_SYSCONFIGDATA_NAME) and platform;
#  - CFLAGS: _QNX_SOURCE (cpp_extension compiles with -std=c++20, which hides
#    POSIX in QNX's headers), the target's Python headers, the staged headers
#    after every -I (-isystem: zlib.h for png.h), the build-path map;
#  - LDFLAGS: libc always (porting-hazards: --as-needed), the staged
#    libraries, and the absolute run path of libtorch;
#  - TORCH_DONT_CHECK_COMPILER_ABI: cpp_extension's check runs the compiler
#    as if it were the build machine's g++;
#  - BUILD_VERSION: __version__ is "0.29.2", as upstream's wheels (a build
#    from git appends the commit);
#  - TORCHVISION_USE_NVJPEG=0, FORCE_CUDA=0: CPU only.
do_build() {
  local st="$STAGE$PREFIX"
  rm -rf "$S/build" "$B/wheel" && mkdir -p "$B/wheel" && cd "$S" || return 1
  PATH="$B/bin:$B/venv/bin:$PATH" PYTHONPATH="$B/py" QNX_TORCH_STAGE="$st/opt/pytorch" \
  CC="$B/bin/qnx-cc" CXX="$B/bin/qnx-c++" LDSHARED="$B/bin/qnx-cc -shared" LDCXXSHARED="$B/bin/qnx-c++ -shared" \
  CFLAGS="-O2 -D_QNX_SOURCE -I$st/include/python$QNX_PYV -isystem $st/include $QNX_PREFIX_MAP_FLAGS" \
  CXXFLAGS="-O2 -D_QNX_SOURCE -I$st/include/python$QNX_PYV -isystem $st/include $QNX_PREFIX_MAP_FLAGS" \
  LDFLAGS="-Wl,--push-state,--no-as-needed,-lc,--pop-state -Wl,--build-id=md5 -L$st/lib -Wl,-rpath-link,$st/lib -Wl,-rpath-link,$st/opt/pytorch/lib -Wl,-rpath,$PT_LIBDIR" \
  TORCH_DONT_CHECK_COMPILER_ABI=1 MAX_JOBS="$(nproc)" \
  TORCHVISION_INCLUDE="$B/jpeg-include" TORCHVISION_LIBRARY="$st/lib" \
  TORCHVISION_USE_PNG=1 TORCHVISION_USE_JPEG=1 TORCHVISION_USE_WEBP=1 TORCHVISION_USE_NVJPEG=0 FORCE_CUDA=0 \
  BUILD_VERSION="$VERSION" \
  _PYTHON_SYSCONFIGDATA_NAME=_sysconfigdata__qnx_ _PYTHON_HOST_PLATFORM="qnx_8_0_0_$QNX_CPU" \
  "$B/venv/bin/python" -m build --wheel --no-isolation --outdir "$B/wheel" . || return 1
}
# Unpacked into site-packages; then the checks: both modules are there, they
# need libtorch (c10, torch, torch_cpu) by the absolute run path, not
# libpython; image_stable links the three image libraries (setup.py only
# warns when one is missing, and the module would quietly lack that format).
do_install() {
  local sp="$STAGE$PREFIX/lib/python$QNX_PYV/site-packages" re="$QNX_HOST/usr/bin/nto${QNX_CPU}-readelf" f n
  qnx_py_install || return 1
  for n in _C_stable image_stable; do
    f=$(ls "$sp"/torchvision/$n.*so 2>/dev/null | head -1)
    [ -n "$f" ] || { echo "no torchvision/$n module: $(ls "$sp/torchvision" | grep '\.so')"; return 1; }
    echo "-- $(basename "$f"):"; "$re" -d "$f" | grep -E 'NEEDED|RPATH|RUNPATH' | sed 's/^ *0x[0-9a-f]* */   /'
    "$re" -d "$f" | grep -E 'RPATH|RUNPATH' | grep -qF "$PT_LIBDIR" || { echo "$(basename "$f") has no run path $PT_LIBDIR"; return 1; }
    ! "$re" -d "$f" | grep -q 'NEEDED.*libpython' || { echo "$(basename "$f") links libpython"; return 1; }
    for l in libc10.so libtorch_cpu.so; do
      "$re" -d "$f" | grep -q "NEEDED.*\[$l\]" || { echo "$(basename "$f") does not need $l"; return 1; }
    done
  done
  for l in libpng16.so libjpeg.so libwebp.so; do
    "$re" -d "$f" | grep -q "NEEDED.*\[$l" || { echo "image_stable does not link $l (format left out)"; return 1; }
  done
  grep -q "^__version__ = '$VERSION'" "$sp/torchvision/version.py" || { echo "torchvision/version.py: $(head -1 "$sp/torchvision/version.py")"; return 1; }
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
