# python3-torchaudio 2.11.1

> Audio signal processing for PyTorch: spectrograms, resampling, filters, Kaldi features (import torchaudio), on python3-torch

**🟡 Runtime-standalone** — Needs other components **to build** (listed below), but what it installs runs on the target **on its own**.

| | |
|---|---|
| Upstream | https://github.com/pytorch/audio.git (tag `v2.11.1`) |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | [`python3-torch`](../python3-torch/) [`pytorch`](../pytorch/) [`python3`](../python3/) |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_python3_torchaudio`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `python3-torchaudio`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`python3-torchaudio`](https://openqnx.github.io/oss/package/x86_64/python3-torchaudio.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/python3-torchaudio.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add python3-torchaudio` (dependencies come along); one version: `apk add python3-torchaudio=<version>` | `apk del python3-torchaudio` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install python3-torchaudio` (dependencies first) | `oss-get remove python3-torchaudio` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-python3-torchaudio && /usr/local/bin/qnx-port-tests/test_python3_torchaudio    # its on-target test, from tests-8.0.6-<arch>-p
apk del python3-torchaudio qnx-test-python3-torchaudio
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/python3-torchaudio.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/python3-torchaudio.list
rm var/lib/manual/python3-torchaudio.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild python3-torchaudio` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (30 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild python3-torch pytorch python3
```

<details><summary>Full build chain (30)</summary>

[`abseil`](../abseil/) [`bzip2`](../bzip2/) [`expat`](../expat/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libunistring`](../libunistring/) [`ncurses`](../ncurses/) [`numpy`](../numpy/) [`openblas`](../openblas/) [`openssl`](../openssl/) [`protobuf`](../protobuf/) [`python3`](../python3/) [`python3-filelock`](../python3-filelock/) [`python3-fsspec`](../python3-fsspec/) [`python3-jinja2`](../python3-jinja2/) [`python3-markupsafe`](../python3-markupsafe/) [`python3-mpmath`](../python3-mpmath/) [`python3-networkx`](../python3-networkx/) [`python3-setuptools`](../python3-setuptools/) [`python3-sympy`](../python3-sympy/) [`python3-torch`](../python3-torch/) [`python3-typing-extensions`](../python3-typing-extensions/) [`pytorch`](../pytorch/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b v2.11.1 --recurse-submodules --shallow-submodules \
    https://github.com/pytorch/audio.git src/python3-torchaudio
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/python3-torchaudio; B=build/$QNX_ARCH/python3-torchaudio; mkdir -p $B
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
  qnx_py_venv "setuptools>=77" "$w" || return 1
  _ta_tools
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
  USE_CUDA=0 USE_ROCM=0 BUILD_CUDA_CTC_DECODER=0 USE_OPENMP=0 BUILD_RNNT=1 BUILD_ALIGN=1 BUILD_CPP_TEST=0 \
  BUILD_VERSION="$VERSION" \
  _PYTHON_SYSCONFIGDATA_NAME=_sysconfigdata__qnx_ _PYTHON_HOST_PLATFORM="qnx_8_0_0_$QNX_CPU" \
  "$B/venv/bin/python" -m build --wheel --no-isolation --outdir "$B/wheel" . || return 1
}
```

```bash
do_install() {
  local sp="$STAGE$PREFIX/lib/python$QNX_PYV/site-packages" re="$QNX_HOST/usr/bin/nto${QNX_CPU}-readelf" f n l
  qnx_py_install || return 1
  for n in _torchaudio libtorchaudio; do
    f=$(ls "$sp"/torchaudio/lib/$n*.so 2>/dev/null | head -1)
    [ -n "$f" ] || { echo "no torchaudio/lib/$n module: $(ls "$sp/torchaudio/lib")"; return 1; }
    echo "-- $(basename "$f"):"; "$re" -d "$f" | grep -E 'NEEDED|RPATH|RUNPATH' | sed 's/^ *0x[0-9a-f]* */   /'
    "$re" -d "$f" | grep -E 'RPATH|RUNPATH' | grep -qF "$PT_LIBDIR" || { echo "$(basename "$f") has no run path $PT_LIBDIR"; return 1; }
    ! "$re" -d "$f" | grep -q 'NEEDED.*libpython' || { echo "$(basename "$f") links libpython"; return 1; }
    for l in libc10.so libtorch_cpu.so; do
      "$re" -d "$f" | grep -q "NEEDED.*\[$l\]" || { echo "$(basename "$f") does not need $l"; return 1; }
    done
  done
  grep -q "^__version__ = '$VERSION'" "$sp/torchaudio/version.py" || { echo "torchaudio/version.py: $(head -1 "$sp/torchaudio/version.py")"; return 1; }
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- torchaudio: audio signal processing for PyTorch -- transforms (Spectrogram, MelSpectrogram, MFCC, Resample, ...), torchaudio.functional (filters, resampling, pitch, ...), Kaldi-compatible features (torchaudio.compliance.kaldi), the model definitions, and the C++ operators (lfilter, overdrive, RNN-T loss, forced alignment), for the python3-torch component. Which release: 2.11.1 is upstream's newest. TorchAudio is in maintenance: its README says 2.11 "works with torch 2.11 and with every future torch release" (built against PyTorch's stable C ABI, TORCH_TARGET_VERSION 2.10; requirement torch>=2.11) and that there will be no release per torch version -- so there is no 2.15 or 2.16 and 2.11.1 is the one for torch 2.16.0. What is built (upstream's setup.py, unchanged): torchaudio/lib/_torchaudio.so and libtorchaudio.so, which torchaudio loads with torch.ops.load_library; limited-API modules that link libtorch, not libtorch_python. RNN-T and forced alignment are on (upstream's default). Not built: CUDA kernels and the CUDA CTC decoder (CPU only), OpenMP (the pytorch component is built without it). Not part of this release at all: audio file I/O through FFmpeg or SoX. TorchAudio 2.9 removed both backends; torchaudio.load()/save() now call TorchCodec, which is not ported, and raise ImportError naming it. Sound files are read and written with python3-soundfile (libsndfile) instead.
- Imported, not linked: torch, whose libtorch lives in opt/pytorch, which no package lists as provided (porting-hazards 222).
- Where the pytorch component installs libtorch on a target. QNX's loader does not expand $ORIGIN and takes DT_RPATH first, so the modules get this absolute run path.
- setup.py imports torch and builds with torch.utils.cpp_extension. A cross build cannot import the target's torch, so the build venv gets upstream's Linux CPU wheel of the same release, for the build machine only: its Python code (cpp_extension) runs, none of its files is packaged, and its headers and libraries are not used (see the sitecustomize below). The same wheel as python3-torchvision's.
- The build helpers, in $B/bin and $B/py: - qnx-cc / qnx-c++: the QNX compilers as one word each. cpp_extension's ninja build takes the C compiler's arguments (compiler_so[1:]) as flags and runs $CXX: with CC="qcc -V<target>" q++ would get qcc's -V as well. They also turn two GCC-only argument forms into qcc's (see below). - sitecustomize.py: with QNX_TORCH_STAGE set, cpp_extension's include_paths() and library_paths() name the staged libtorch (opt/pytorch/include, .../lib) instead of the build-machine wheel's, so the modules are compiled against the headers of the libtorch they load with. Python imports sitecustomize in every process, including the build backend's.
- The wheel, by upstream's setup.py (python -m build, setuptools backend): - the target's sysconfig data (_PYTHON_SYSCONFIGDATA_NAME) and platform; - CFLAGS: _QNX_SOURCE (cpp_extension compiles with -std=c++20, which hides POSIX in QNX's headers), the target's Python headers, the staged headers after every -I (-isystem), the build-path map; - LDFLAGS: libc always (porting-hazards: --as-needed), the staged libraries, and the absolute run path of libtorch; - TORCH_DONT_CHECK_COMPILER_ABI: cpp_extension's check runs the compiler as if it were the build machine's g++; - BUILD_VERSION: __version__ is "2.11.1", as upstream's wheels (a build from git appends the commit); - USE_CUDA/USE_ROCM/BUILD_CUDA_CTC_DECODER=0: CPU only; USE_OPENMP=0: the build-machine wheel uses OpenMP, the target's libtorch does not.
- Unpacked into site-packages; then the checks: both modules are there and need libtorch (c10, torch_cpu) by the absolute run path, not libpython.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH python3-torchaudio`.

### 5. What it installs

85 files under `/usr/local`.

The complete list is `stage/<arch>/.manifest/python3-torchaudio` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa python3-torchaudio
ls dists/8.0/*/ | grep '^python3-torchaudio-'
```

This writes `python3-torchaudio-<ver>-r0.tar.gz` (run time), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add python3-torchaudio
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/python3-torchaudio-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/python3-torchaudio-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_python3_torchaudio`](../../tests/src/) links python3-torchaudio the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-python3-torchaudio`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-p`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-python3-torchaudio
/usr/local/bin/qnx-port-tests/test_python3_torchaudio
```

```
== python3-torchaudio ==
  ok   ...
PASS python3-torchaudio
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_python3_torchaudio` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_python3_torchaudio`](../../tests/src/) -- a program linked against python3-torchaudio the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - torchaudio.__version__ is 2.11.1 (…)
   - the installed distribution \"torchaudio\" is 2.11.1
   - the C++ libraries (_torchaudio, libtorchaudio) are loaded
   - forced alignment is compiled in
   - _overdrive_core_loop
   - Spectrogram(n_fft=400, hop 200) of 1 s: (1, 201, 81)
   - 1 kHz at 16 kHz with n_fft 400: peak in bin 25
   - MelSpectrogram: (1, 20, 81)
   - melscale_fbanks: (201, 10), non-negative
   - MFCC: (1, 13, 81)
   - AmplitudeToDB: 0, -10, -20 dB, clipped at -80
   - Spectrogram (complex) then InverseSpectrogram gives the signal back
   - GriffinLim gives a finite signal of the right length
   - resample 16 kHz -> 8 kHz: half the samples
   - a 440 Hz sine stays the same sine after resampling (max error …)
   - the Resample transform equals functional.resample
   - resample 16 kHz -> 44.1 kHz (Kaiser window): 4410 samples
   - lfilter: the one-pole filter's impulse response is 0.5^n
   - lfilter backward: the gradient by the feedback coefficient
   - forced_align: the path spells the tokens 1, 3, 2
   - mu_law_encoding of [-1, 1]: 0 ... 128 ... 255
   - mu-law round trip within 0.03
   - gain of +6 dB multiplies by 10^0.3
   - Kaldi fbank of 0.25 s: 23 frames x 23 bins
   - Wav2Letter (no weights) forward
   - ... and 4 more

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-torchaudio 2.11.1-r0 | ✅ PASS | 2026-12-19 | [log](../../tests/logs/8.0.6/aarch64le/python3-torchaudio-2.11.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-torchaudio 2.11.1-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/aarch64le/python3-torchaudio-2.11.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-torchaudio 2.11.1-r1 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/python3-torchaudio-2.11.1-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-torchaudio 2.11.1-r0 | ✅ PASS | 2026-12-19 | [log](../../tests/logs/8.0.6/x86_64/python3-torchaudio-2.11.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-torchaudio 2.11.1-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/x86_64/python3-torchaudio-2.11.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-torchaudio 2.11.1-r1 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/python3-torchaudio-2.11.1-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **2.11.1**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add python3-torchaudio=<version>`), sources in `ported/python3-torchaudio/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates python3-torchaudio`; port one with `scripts/port-update python3-torchaudio`.

<details><summary>recipe.sh</summary>

```bash
VERSION=2.11.1; GIT=https://github.com/pytorch/audio.git; REF=v2.11.1
# torchaudio: audio signal processing for PyTorch -- transforms
# (Spectrogram, MelSpectrogram, MFCC, Resample, ...), torchaudio.functional
# (filters, resampling, pitch, ...), Kaldi-compatible features
# (torchaudio.compliance.kaldi), the model definitions, and the C++ operators
# (lfilter, overdrive, RNN-T loss, forced alignment), for the python3-torch
# component.
#
# Which release: 2.11.1 is upstream's newest. TorchAudio is in maintenance:
# its README says 2.11 "works with torch 2.11 and with every future torch
# release" (built against PyTorch's stable C ABI, TORCH_TARGET_VERSION 2.10;
# requirement torch>=2.11) and that there will be no release per torch
# version -- so there is no 2.15 or 2.16 and 2.11.1 is the one for torch 2.16.0.
#
# What is built (upstream's setup.py, unchanged): torchaudio/lib/_torchaudio.so
# and libtorchaudio.so, which torchaudio loads with torch.ops.load_library;
# limited-API modules that link libtorch, not libtorch_python. RNN-T and
# forced alignment are on (upstream's default). Not built: CUDA kernels and
# the CUDA CTC decoder (CPU only), OpenMP (the pytorch component is built
# without it).
# Not part of this release at all: audio file I/O through FFmpeg or SoX.
# TorchAudio 2.9 removed both backends; torchaudio.load()/save() now call
# TorchCodec, which is not ported, and raise ImportError naming it. Sound
# files are read and written with python3-soundfile (libsndfile) instead.
DEPS="python3-torch pytorch python3"
# Imported, not linked: torch, whose libtorch lives in opt/pytorch, which no
# package lists as provided (porting-hazards 222).
RUNTIME_DEPS="python3-torch pytorch python3"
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
# libraries are not used (see the sitecustomize below). The same wheel as
# python3-torchvision's.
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
  qnx_py_venv "setuptools>=77" "$w" || return 1
  _ta_tools
}
# The build helpers, in $B/bin and $B/py:
#  - qnx-cc / qnx-c++: the QNX compilers as one word each. cpp_extension's
#    ninja build takes the C compiler's arguments (compiler_so[1:]) as flags
#    and runs $CXX: with CC="qcc -V<target>" q++ would get qcc's -V as well.
#    They also turn two GCC-only argument forms into qcc's (see below).
#  - sitecustomize.py: with QNX_TORCH_STAGE set, cpp_extension's
#    include_paths() and library_paths() name the staged libtorch
#    (opt/pytorch/include, .../lib) instead of the build-machine wheel's, so
#    the modules are compiled against the headers of the libtorch they load
#    with. Python imports sitecustomize in every process, including the
#    build backend's.
_ta_tools() {
  mkdir -p "$B/bin" "$B/py" || return 1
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
  chmod 755 "$B/bin/qnx-cc" "$B/bin/qnx-c++"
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
#    after every -I (-isystem), the build-path map;
#  - LDFLAGS: libc always (porting-hazards: --as-needed), the staged
#    libraries, and the absolute run path of libtorch;
#  - TORCH_DONT_CHECK_COMPILER_ABI: cpp_extension's check runs the compiler
#    as if it were the build machine's g++;
#  - BUILD_VERSION: __version__ is "2.11.1", as upstream's wheels (a build
#    from git appends the commit);
#  - USE_CUDA/USE_ROCM/BUILD_CUDA_CTC_DECODER=0: CPU only; USE_OPENMP=0: the
#    build-machine wheel uses OpenMP, the target's libtorch does not.
do_build() {
  local st="$STAGE$PREFIX"
  rm -rf "$S/build" "$B/wheel" && mkdir -p "$B/wheel" && cd "$S" || return 1
  PATH="$B/bin:$B/venv/bin:$PATH" PYTHONPATH="$B/py" QNX_TORCH_STAGE="$st/opt/pytorch" \
  CC="$B/bin/qnx-cc" CXX="$B/bin/qnx-c++" LDSHARED="$B/bin/qnx-cc -shared" LDCXXSHARED="$B/bin/qnx-c++ -shared" \
  CFLAGS="-O2 -D_QNX_SOURCE -I$st/include/python$QNX_PYV -isystem $st/include $QNX_PREFIX_MAP_FLAGS" \
  CXXFLAGS="-O2 -D_QNX_SOURCE -I$st/include/python$QNX_PYV -isystem $st/include $QNX_PREFIX_MAP_FLAGS" \
  LDFLAGS="-Wl,--push-state,--no-as-needed,-lc,--pop-state -Wl,--build-id=md5 -L$st/lib -Wl,-rpath-link,$st/lib -Wl,-rpath-link,$st/opt/pytorch/lib -Wl,-rpath,$PT_LIBDIR" \
  TORCH_DONT_CHECK_COMPILER_ABI=1 MAX_JOBS="$(nproc)" \
  USE_CUDA=0 USE_ROCM=0 BUILD_CUDA_CTC_DECODER=0 USE_OPENMP=0 BUILD_RNNT=1 BUILD_ALIGN=1 BUILD_CPP_TEST=0 \
  BUILD_VERSION="$VERSION" \
  _PYTHON_SYSCONFIGDATA_NAME=_sysconfigdata__qnx_ _PYTHON_HOST_PLATFORM="qnx_8_0_0_$QNX_CPU" \
  "$B/venv/bin/python" -m build --wheel --no-isolation --outdir "$B/wheel" . || return 1
}
# Unpacked into site-packages; then the checks: both modules are there and
# need libtorch (c10, torch_cpu) by the absolute run path, not libpython.
do_install() {
  local sp="$STAGE$PREFIX/lib/python$QNX_PYV/site-packages" re="$QNX_HOST/usr/bin/nto${QNX_CPU}-readelf" f n l
  qnx_py_install || return 1
  for n in _torchaudio libtorchaudio; do
    f=$(ls "$sp"/torchaudio/lib/$n*.so 2>/dev/null | head -1)
    [ -n "$f" ] || { echo "no torchaudio/lib/$n module: $(ls "$sp/torchaudio/lib")"; return 1; }
    echo "-- $(basename "$f"):"; "$re" -d "$f" | grep -E 'NEEDED|RPATH|RUNPATH' | sed 's/^ *0x[0-9a-f]* */   /'
    "$re" -d "$f" | grep -E 'RPATH|RUNPATH' | grep -qF "$PT_LIBDIR" || { echo "$(basename "$f") has no run path $PT_LIBDIR"; return 1; }
    ! "$re" -d "$f" | grep -q 'NEEDED.*libpython' || { echo "$(basename "$f") links libpython"; return 1; }
    for l in libc10.so libtorch_cpu.so; do
      "$re" -d "$f" | grep -q "NEEDED.*\[$l\]" || { echo "$(basename "$f") does not need $l"; return 1; }
    done
  done
  grep -q "^__version__ = '$VERSION'" "$sp/torchaudio/version.py" || { echo "torchaudio/version.py: $(head -1 "$sp/torchaudio/version.py")"; return 1; }
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
