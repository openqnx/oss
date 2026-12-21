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
# the release for torch 2.14 and every later torch, 2.15.0 here included.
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
HOST_TORCH_WHL=torch-2.15.0+cpu-cp314-cp314-manylinux_2_28_x86_64.whl
HOST_TORCH_URL=https://download-r2.pytorch.org/whl/cpu/torch-2.15.0%2Bcpu-cp314-cp314-manylinux_2_28_x86_64.whl
HOST_TORCH_SHA256=f089c94912c955269a20e5fee6b6a371209b610849c9ece26e908a748d87a723
do_configure() {
  local pt="$STAGE$PREFIX/opt/pytorch" sp="$STAGE$PREFIX/lib/python$QNX_PYV/site-packages" w="$WS/dist/$HOST_TORCH_WHL"
  local tv; tv=$(sed -n 's/^VERSION=\([^;]*\).*/\1/p' "$WS/ports/pytorch/recipe.sh")
  [ "$tv" = 2.15.0 ] || { echo "ports/pytorch builds $tv, the build-machine torch here is 2.15.0: update HOST_TORCH_*"; return 1; }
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
