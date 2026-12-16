# debugpy: the Debug Adapter Protocol implementation for Python (on the
# vendored pydevd) -- breakpoints, stepping, variables, evaluation,
# listen/connect and the debugpy-adapter. ipykernel's debugger (JupyterLab's
# debugger panel) uses it.
# Built from the source distribution: the published "none-any" wheel
# carries pydevd's prebuilt helpers for Windows, macOS and Linux, none of
# which run here. setup.py compiles pydevd's Cython speed-ups
# (pydevd_cython and, from Python 3.12, _pydevd_sys_monitoring_cython; their
# C files are pre-generated in the release) with the build machine's Python
# set up for the QNX target, as the C extensions of scripts/lib/pywheel.sh
# are; REQUIRE_CYTHON_BUILD makes a failed compile an error instead of a
# silent fall-back to the slower pure-Python tracer. The process-attach
# helper (attach to a running PID) is not built: it exists for Linux,
# macOS and Windows only.
# CFLAGS keep the workspace path map (QNX_PREFIX_MAP_FLAGS) and NDEBUG, as
# a release Python's own flags do: without them the Python headers' asserts
# leave the build machine's include paths in the extensions.
# Its console scripts are written as launchers in bin/ (qnx_py_scripts).
VERSION=1.8.22
TARBALL=https://files.pythonhosted.org/packages/44/9d/3cb6693342acf96802dba89934a5b8da43c201d764ebd1f2c0514a3d42bd/debugpy-1.8.22.tar.gz
SHA256=e489c7268e1c7b41e13b438d9c533d2a7af73fb59bf8cd30fead8286c1c39c4e
DEPS="python3"
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_sdist; }
do_configure() { qnx_py_venv "setuptools>=77"; }
do_build() {
  rm -rf "$S/build"
  CFLAGS="-O2 -DNDEBUG -D_QNX_SOURCE -I$STAGE$PREFIX/include/python$QNX_PYV $QNX_PREFIX_MAP_FLAGS" \
  REQUIRE_CYTHON_BUILD=1 qnx_py_wheel
}
do_install() {
  qnx_py_install || return 1
  ls "$STAGE$PREFIX/lib/python$QNX_PYV/site-packages/debugpy/_vendored/pydevd/_pydevd_bundle/"pydevd_cython*.so >/dev/null || return 1
  qnx_py_scripts "$B"/wheel/*.whl
}
