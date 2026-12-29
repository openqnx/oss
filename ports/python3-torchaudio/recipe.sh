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
