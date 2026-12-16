VERSION=2.15.0; GIT=https://github.com/pytorch/pytorch.git; REF=v2.15.0
# PyTorch's Python package (import torch: tensors, autograd, torch.nn,
# torch.optim, torch.jit, save/load, the numpy bridge) for the ported python3
# and numpy -- as a component of its own, so that the pytorch component (the
# C++ library, libtorch) does not come to depend on python3.
#
# What is built: PyTorch's "Python only" build (BUILD_LIBTORCHLESS, upstream's
# BUILD_PYTHON_ONLY split): libtorch_python.so, the extension module
# torch/_C.cpython-314.so, libshm.so and torch_shm_manager, linked to the
# libtorch.so, libtorch_cpu.so and libc10.so the pytorch component installed
# (LIBTORCH_LIB_PATH). None of those three is built or packaged here: there is
# one copy of libtorch on a target, in /usr/local/opt/pytorch/lib.
#
# The same release, the same QNX patches and the same CMake options as the
# pytorch component (the VERSION/GIT/REF line above must be that of
# ports/pytorch/recipe.sh): the headers this build compiles against, the
# generated ones included, have to describe the libtorch it links. The patches
# and the options are read from ports/pytorch, not copied. patches/ here holds
# only what the Python sources (torch/csrc, torch/lib/libshm) need on QNX.
# The source tree is this component's own: the wheel build writes generated
# files into it (torch/version.py, the .pyi stubs).
do_fetch() {
  local p
  git clone -q --depth 1 --branch "$REF" "$GIT" "$SRCROOT" || return 1
  git -C "$SRCROOT" submodule update -q --init --recursive --depth 1 || return 1
  for p in "$RECIPE_DIR"/pytorch/patches/*.patch; do
    echo "-- patch (pytorch) $(basename "$p")"
    patch -p1 -d "$SRCROOT" < "$p" || { rm -rf "$SRCROOT"; return 1; }
  done
  # ... and the pytorch recipe's do_patch: the QNX changes to the third_party
  # submodules (ports/pytorch/deps).
  ( source "$RECIPE_DIR/pytorch/recipe.sh" >/dev/null && do_patch ) || { rm -rf "$SRCROOT"; return 1; }
}
# numpy: torch.from_numpy()/Tensor.numpy() are compiled in (USE_NUMPY) against
# numpy's C API headers. The others are what the torch wheel requires at run
# time (upstream's metadata: tools/metadata/dependencies.py).
DEPS="pytorch python3 numpy python3-typing-extensions python3-sympy python3-networkx python3-jinja2 python3-fsspec python3-filelock python3-setuptools"
# Python modules are imported, not linked: what they need is named here.
# libtorch lives in opt/pytorch/lib, which packages do not list as provided
# libraries, so the pytorch component is named here too.
RUNTIME_DEPS="pytorch python3 numpy python3-typing-extensions python3-sympy python3-networkx python3-jinja2 python3-fsspec python3-filelock python3-setuptools"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"      # QNX_PYV, the build venv, qnx_py_wheel
# Where things are on a target. QNX's loader does not expand $ORIGIN (the run
# path upstream gives these binaries), so they get absolute run paths:
# libtorch's directory, and torch/lib for _C -> libtorch_python.so and
# torch_shm_manager -> libshm.so.
PT_LIBDIR="$PREFIX/opt/pytorch/lib"
PT_PYDIR="$PREFIX/lib/python$QNX_PYV/site-packages/torch"
do_configure() {
  local lt="$STAGE$PT_LIBDIR" sp="$STAGE$PREFIX/lib/python$QNX_PYV/site-packages" pt i args=()
  local npv; npv=$(sed -n 's/^VERSION=\([^;]*\).*/\1/p' "$WS/ports/numpy/recipe.sh")
  [ -f "$lt/libtorch.so" ] && [ -f "$lt/libtorch_cpu.so" ] && [ -f "$lt/libc10.so" ] || { echo "no staged libtorch in $lt: build the pytorch component first"; return 1; }
  [ -f "$sp/numpy/_core/include/numpy/arrayobject.h" ] || { echo "staged numpy headers missing"; return 1; }
  # The build venv: PyTorch's build requirements (pyproject.toml,
  # [build-system] requires). numpy is the build machine's, of the target's
  # version: the code generators only need it importable; the headers used
  # are the staged ones (Python_NumPy_INCLUDE_DIR below).
  qnx_py_venv "scikit-build-core>=1.0" "packaging>=24.2" pyyaml "typing-extensions>=4.13.0" six "numpy==$npv" || return 1
  # The pytorch component's configuration: its do_configure is run with
  # "cmake" replaced by a function that prints the arguments of its last
  # command, the configure of the PyTorch tree. Everything before that is
  # done for real, and is needed here too: SLEEF's build-machine helper
  # programs (kept in build/host, built only when missing), the check for the
  # build-machine protoc, and the copy of the bundled XNNPACK headers in
  # $B/xnnpack-include that its CFLAGS name.
  mapfile -t pt < <( source "$RECIPE_DIR/pytorch/recipe.sh" >/dev/null 2>&1
                     printf '%s\n' "$VERSION"
                     cmake() { printf '%s\n' "CFLAGS=$CFLAGS" "CXXFLAGS=$CXXFLAGS" "$@" >&3; }
                     do_configure 3>&1 1>&2 )
  [ "${pt[0]}" = "$VERSION" ] || { echo "ports/pytorch builds ${pt[0]}, this recipe $VERSION: update the two together"; return 1; }
  [ "${#pt[@]}" -gt 20 ] && [[ "${pt[1]}" == CFLAGS=* ]] && [[ "${pt[2]}" == CXXFLAGS=* ]] || { echo "no CMake arguments from ports/pytorch"; return 1; }
  for ((i = 3; i < ${#pt[@]}; i++)); do
    case "${pt[i]}" in
      -S|-B|-G) i=$((i + 1)) ;;          # source, build directory, generator: scikit-build-core's
      *) args+=( "${pt[i]}" ) ;;
    esac
  done
  # pytorch's arguments first: a later -D wins.
  args+=(
    -DBUILD_PYTHON=ON -DBUILD_LIBTORCHLESS=ON -DUSE_NUMPY=ON
    # torch_python is linked with ${TORCH_LIB} alone, and libtorch.so is only
    # a stub that needs libtorch_cpu.so. Naming all three puts all three in
    # libtorch_python.so's DT_NEEDED, where its own run path finds them:
    # libtorch.so's run path is $ORIGIN, which QNX's loader does not follow
    # to libtorch_cpu.so.
    "-DTORCH_LIB:STRING=$lt/libtorch.so;$lt/libtorch_cpu.so;$lt/libc10.so"
    # The build machine's Python 3.14 of the venv runs the code generators;
    # the headers are the target's (the build machine's pyconfig.h is
    # Linux's), and so are numpy's.
    -DPython_EXECUTABLE="$B/venv/bin/python"
    -DPython_INCLUDE_DIR="$STAGE$PREFIX/include/python$QNX_PYV"
    -DPython_NumPy_INCLUDE_DIR="$sp/numpy/_core/include"
  )
  # Kept for do_build: the arguments as CMAKE_ARGS (scikit-build-core splits
  # it like a shell; it drops the CMAKE_INSTALL_PREFIX of pytorch's
  # arguments, which the wheel build sets itself), and pytorch's compiler
  # flags.
  printf '%q ' "${args[@]}" > "$B/cmake-args" || return 1
  printf '%s\n' "${pt[1]#CFLAGS=}" > "$B/cflags"; printf '%s\n' "${pt[2]#CXXFLAGS=}" > "$B/cxxflags"
  echo "-- CMake arguments: $(cat "$B/cmake-args")"
}
# The wheel, by PyTorch's own build (pyproject.toml: scikit-build-core, which
# configures, builds and installs the CMake project and collects the Python
# packages torch, torchgen and functorch), run by the build venv with the
# target's sysconfig data (qnx_py_wheel): the extension suffix
# (.cpython-314.so) and the wheel's platform come from there.
#  - cmake.python-hints=false, search.site-packages=false: scikit-build-core
#    otherwise gives CMake the build machine's Python headers and puts the
#    venv's site-packages on CMAKE_PREFIX_PATH.
#  - PYTORCH_BUILD_VERSION/NUMBER: torch.__version__ is "2.15.0", as in
#    upstream's release wheels (the tag's version.txt says 2.15.0a0, and a
#    build from git appends the commit).
#  - BUILD_PYTHON_ONLY is not set in the environment (BUILD_LIBTORCHLESS=ON
#    is given to CMake instead): from the environment it also adds upstream's
#    separate libtorch wheel ("torch_no_python") to the wheel's requirements,
#    which is not how libtorch is installed here.
#  - --skip-dependency-check: the build requirements are in the venv; CMake
#    and Ninja are the build image's, not Python packages.
#  - build.tool-args=-k0: Ninja goes on after a failed file, so one run of
#    this half-hour build lists every file that does not compile.
#  - LDFLAGS: the absolute run paths (see PT_LIBDIR above). CMake keeps them
#    when it replaces its build run path at install. And -rpath-link to the
#    staged libtorch: torch_shm_manager is linked with libshm.so, which
#    needs libtorch_cpu.so, and the linker has to find that to link a
#    program ("libtorch_cpu.so, needed by lib/libshm.so, not found").
do_build() {
  CMAKE_ARGS="$(cat "$B/cmake-args")" CMAKE_GENERATOR=Ninja \
  CFLAGS="$(cat "$B/cflags")" CXXFLAGS="$(cat "$B/cxxflags")" \
  LDFLAGS="-Wl,-rpath,$PT_LIBDIR -Wl,-rpath,$PT_PYDIR/lib -Wl,-rpath-link,$STAGE$PT_LIBDIR" \
  LIBTORCH_LIB_PATH="$STAGE$PT_LIBDIR" \
  PYTORCH_BUILD_VERSION="$VERSION" PYTORCH_BUILD_NUMBER=1 \
  qnx_py_wheel --skip-dependency-check -Cbuild.tool-args=-k0 -Cbuild-dir="$B/build" -Ccmake.python-hints=false -Csearch.site-packages=false
}
# The wheel is unpacked into site-packages, then:
#  - what belongs to the pytorch component is taken out: the C++ headers and
#    CMake package files (torch/include, torch/share/cmake; pytorch has them
#    in /usr/local/opt/pytorch) and the static third_party libraries;
#  - libnnapi_backend.so (the Android NNAPI delegate) is left out;
#  - torch/lib/libtorch_global_deps.so becomes a link to the pytorch
#    component's: "import torch" loads it by that path first, and in
#    upstream's split the libtorch wheel puts it there;
#  - RECORD lists what is left.
do_install() {
  local sp="$STAGE$PREFIX/lib/python$QNX_PYV/site-packages" re="$QNX_HOST/usr/bin/nto${QNX_CPU}-readelf" t f n
  grep -q '^USE_NUMPY:BOOL=ON' "$B/build/CMakeCache.txt" || { echo "the build turned USE_NUMPY off (numpy headers not found)"; return 1; }
  qnx_py_install || return 1
  t="$sp/torch"
  [ -f "$t/_C.cpython-${QNX_PYV/./}.so" ] || { echo "no torch/_C.cpython-${QNX_PYV/./}.so: $(ls "$t" | grep '^_C\.')"; return 1; }
  [ -f "$t/lib/libtorch_python.so" ] && [ -f "$t/lib/libshm.so" ] && [ -f "$t/bin/torch_shm_manager" ] || { echo "libtorch_python.so, libshm.so or torch_shm_manager missing"; return 1; }
  chmod 755 "$t/bin/torch_shm_manager"       # unzipping does not keep the mode
  rm -rf "$t/include" "$t/share" "$t/lib/cmake" "$t/lib/pkgconfig" "$t/lib/libnnapi_backend.so"
  find "$t/lib" -name '*.a' -delete
  # Nothing of libtorch itself may be in this package (one copy per soname).
  for f in libtorch.so libtorch_cpu.so libc10.so libtorch_global_deps.so; do
    [ ! -e "$t/lib/$f" ] || { echo "the wheel carries its own $f"; return 1; }
  done
  echo "-- shared objects and programs of the package:"; find "$sp" -type f \( -name '*.so' -o -name '*.so.*' -o -path '*/bin/*' \) | sed "s#^$sp/#   #" | LC_ALL=C sort
  # Their run paths and what they need.
  for f in "$t/_C.cpython-${QNX_PYV/./}.so" "$t/lib/libtorch_python.so" "$t/lib/libshm.so" "$t/bin/torch_shm_manager"; do
    echo "-- $(basename "$f"):"; "$re" -d "$f" | grep -E 'NEEDED|RPATH|RUNPATH' | sed 's/^ *0x[0-9a-f]* */   /'
    "$re" -d "$f" | grep -E 'RPATH|RUNPATH' | grep -qF "$PT_LIBDIR" || { echo "$(basename "$f") has no run path $PT_LIBDIR"; return 1; }
    ! "$re" -d "$f" | grep -q 'NEEDED.*libpython' || { echo "$(basename "$f") links libpython"; return 1; }
  done
  for n in libtorch.so libtorch_cpu.so libc10.so; do
    "$re" -d "$t/lib/libtorch_python.so" | grep -q "NEEDED.*\[$n\]" || { echo "libtorch_python.so does not need $n"; return 1; }
  done
  # From torch/lib up to $PREFIX (lib/python3.14/site-packages/torch/lib);
  # the link's target is in the pytorch component.
  ln -s "../../../../../opt/pytorch/lib/libtorch_global_deps.so" "$t/lib/libtorch_global_deps.so"
  [ -f "$STAGE_SYSROOT$PT_LIBDIR/libtorch_global_deps.so" ] || { echo "no staged libtorch_global_deps.so for the link"; return 1; }
  "$WS/hosttools/bin/python$QNX_PYV" - "$sp" <<'PY' || return 1
import base64, csv, glob, hashlib, os, sys
sp = sys.argv[1]
rec, = glob.glob(os.path.join(sp, "torch-*.dist-info", "RECORD"))
rows = []
for r in csv.reader(open(rec, newline="")):
    p = os.path.join(sp, r[0])
    if not os.path.isfile(p):
        continue                     # taken out above
    if r[1]:
        d = open(p, "rb").read()
        r = [r[0], "sha256=" + base64.urlsafe_b64encode(hashlib.sha256(d).digest()).rstrip(b"=").decode(), str(len(d))]
    rows.append(r)
csv.writer(open(rec, "w", newline=""), lineterminator="\n").writerows(rows)
print("-- RECORD: %d files" % len(rows))
PY
  # torchrun, torchfrtrace
  qnx_py_scripts "$B"/wheel/*.whl
}
