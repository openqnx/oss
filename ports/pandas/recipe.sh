VERSION=3.1.2; GIT=https://github.com/pandas-dev/pandas.git; REF=v3.1.2
# pandas 3 (2.3.3 kept in versions/) no longer needs pytz: time zones are
# zoneinfo. QNX has no system zoneinfo database, so tzdata stays a
# dependency (zoneinfo falls back to the tzdata package).
DEPS="numpy python3-dateutil python3-tzdata"
BUILDSYS=custom
# Cross built like numpy (scripts/lib/pywheel.sh). pandas finds numpy's C
# headers by asking the build-host numpy for get_include().
# pandas 3 is C++20 (std::span) and builds two Meson subprojects from wrap
# files, fetched at configure time with their SHA-256 pinned in
# subprojects/*.wrap: fast_float 8.2.10 and xsimd 14.2.0 (header only). The
# moments (skew, kurtosis) use xsimd: NEON when Meson's cpu_family is
# aarch64 (the cross file's, QNX_CPU), SSE2 on x86_64.
#
# pandas is built against numpy 2.3 (PANDAS_BUILD_NUMPY), not the target's
# newer numpy: pandas 2.3.3 built against numpy 2.5 headers crashed
# (SIGSEGV) in Timestamp.as_unit() and date_range() on QNX, while built
# against numpy 2.3.4 it passed with numpy 2.5.5 at run time -- numpy's C ABI
# is forward compatible. (pandas 3's pyproject excludes numpy 2.5.0 for
# the same kind of crash, numpy GH#31804.) pandas 3 asks numpy>=2.3.3 at run
# time on Python 3.14: the target has 2.5.5.
# The venv's numpy 2.3.4 headers equal the QNX build's except that QNX has no
# <endian.h> (NPY_HAVE_ENDIAN_H): that line is switched off here, and
# npy_endian.h then takes the compiler's __BYTE_ORDER__ like on QNX.
# qnx-ports' pandas change only touches setup.py, which the Meson build does
# not use -- no patch is needed.
PANDAS_BUILD_NUMPY=2.3.4
source "$WS/scripts/lib/pywheel.sh"
do_configure() {
  qnx_py_venv "meson-python>=0.19.0,<1" "meson>=1.2.3,<2" "Cython>3.1.0,<4" "versioneer[toml]" "numpy==$PANDAS_BUILD_NUMPY" "patchelf>=0.11.0" || return 1
  local hostinc
  hostinc=$("$B/venv/bin/python" -c 'import numpy; print(numpy.get_include())') || return 1
  sed -i 's|^#define NPY_HAVE_ENDIAN_H 1$|/* #undef NPY_HAVE_ENDIAN_H */|' "$hostinc/numpy/_numpyconfig.h" || return 1
  grep -q '^#define NPY_HAVE_ENDIAN_H' "$hostinc/numpy/_numpyconfig.h" && { echo "NPY_HAVE_ENDIAN_H still set"; return 1; }
  qnx_py_crossfile
}
do_build() { qnx_py_wheel -Cbuild-dir="$B/build" -Csetup-args="--cross-file=$B/qnx-cross.ini" -Csetup-args="--native-file=$B/qnx-native.ini"; }
do_install() { qnx_py_install; }
