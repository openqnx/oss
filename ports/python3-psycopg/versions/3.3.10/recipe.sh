# psycopg 3: the PostgreSQL adapter for Python (connections, cursors, COPY,
# pipelines, asyncio, server-side cursors, type adaptation).
# The pure-Python implementation ("python"): it calls libpq through ctypes,
# so it needs the postgresql component's libpq.so.5 at run time and nothing
# compiled for Python. Built from the source distribution (patch 0001:
# libpq is opened by its soname on QNX, where ctypes.util.find_library()
# finds nothing). The optional C implementation (the separate psycopg-c
# distribution, a Cython extension that also needs pg_config at build time)
# is not built: the Python one is complete and needs no compiler.
VERSION=3.3.10
TARBALL=https://files.pythonhosted.org/packages/ec/4b/efb6c1e76188dac8eae5cf0f097eac7fc0af28691225bb673e3a19804a30/psycopg-3.3.10.tar.gz
SHA256=29583a16c32c3472839df753e4297ce1b02511b3b0204d7f8e90c53de6a1d972
DEPS="python3"
# Python modules are imported, not linked; libpq is loaded through ctypes.
RUNTIME_DEPS="python3 postgresql"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_sdist; }
do_build() { qnx_py_wheel_pure; }
do_install() { qnx_py_install; }
