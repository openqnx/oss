# scikit-learn: machine learning in Python -- classification, regression,
# clustering, dimensionality reduction, model selection and preprocessing
# on numpy and scipy. Cross built like scipy (meson-python with a cross
# file, scripts/lib/pywheel.sh): its Cython and C/C++ extensions compile
# against the target's staged numpy headers (the numpy-include-dir cross
# property); Cython runs in the build venv, where the build machine's scipy
# wheel of the scipy port's version provides the .pxd files of
# scipy.linalg.cython_blas (the BLAS functions are taken from the target's
# scipy at run time, through its capsules).
# OpenMP: the SDP's GCC has no libgomp, so the extensions are compiled with
# -fopenmp (GCC's GOMP_* calls) and linked against libomp of the openmp
# port, which implements them, as faiss is; patch 0001 makes Meson do that
# on QNX instead of its OpenMP probe (which would link with -fopenmp and
# ask for libgomp), with omp.h from the openmp-include-dir cross property.
# threadpoolctl finds libomp at run time and limits its threads.
VERSION=1.10.0
TARBALL=https://files.pythonhosted.org/packages/6a/da/b51443e5b14fa8958d7b48adf27efd7f81b6086a30531ba38b04d03d36ef/scikit_learn-1.10.0.tar.gz
SHA256=e69db5781da26e02a7b626538ca35738036431239ca29b45ce7c37a9bdc2c219
DEPS="numpy openmp"
RUNTIME_DEPS="numpy python3-scipy python3-joblib python3-narwhals python3-threadpoolctl openmp"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_sdist; }
# The build requirements of pyproject.toml: meson-python>=0.17.1,<0.23.0,
# Cython>=3.1.2,<3.2.6 (newer ones excluded until cython/cython#7846 is fixed),
# numpy<2.6 and scipy<1.19 (here the ports' versions), and Meson 1.9.
do_configure() {
  local sp="$STAGE$PREFIX/lib/python$QNX_PYV/site-packages"
  qnx_py_venv "meson-python>=0.17.1,<0.23.0" "meson>=1.9.0" "Cython>=3.1.2,<3.2.6" \
              "numpy==$(sed -n 's/^VERSION=\([^;]*\).*/\1/p' "$WS/ports/numpy/recipe.sh")" \
              "scipy==$(sed -n 's/^VERSION=\([^;]*\).*/\1/p' "$WS/ports/python3-scipy/recipe.sh")" \
              "patchelf>=0.11.0" || return 1
  [ -d "$sp/numpy/_core/include" ] || { echo "staged numpy headers missing"; return 1; }
  [ -f "$STAGE$PREFIX/include/omp.h" ] && [ -e "$STAGE$PREFIX/lib/libomp.so" ] || { echo "staged libomp missing (openmp port)"; return 1; }
  qnx_py_crossfile "numpy-include-dir = '$sp/numpy/_core/include'" "openmp-include-dir = '$STAGE$PREFIX/include'"
}
do_build() {
  qnx_py_wheel -Cbuild-dir="$B/build" -Csetup-args="--cross-file=$B/qnx-cross.ini" \
    -Csetup-args="--native-file=$B/qnx-native.ini" -Csetup-args="--wrap-mode=nodownload"
}
do_install() { qnx_py_install; }
