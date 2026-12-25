# psycopg 3: the PostgreSQL adapter for Python (connections, cursors, COPY,
# pipelines, asyncio, server-side cursors, type adaptation).
# The pure-Python implementation ("python"): it calls libpq through ctypes,
# so it needs the postgresql component's libpq.so.5 at run time and nothing
# compiled for Python. Built from the source distribution (patch 0001:
# libpq is opened by its soname on QNX, where ctypes.util.find_library()
# finds nothing). The optional C implementation (the separate psycopg-c
# distribution, a Cython extension that also needs pg_config at build time)
# is not built: the Python one is complete and needs no compiler.
VERSION=3.3.11
TARBALL=https://files.pythonhosted.org/packages/dd/4d/f5955b4ab84f3625b65c54748def895646da82b5c98a89c59680401245c0/psycopg-3.3.11.tar.gz
SHA256=4def5804265c295cf4ceb25687864f9e1dcb10960d2aa3696f00976e8c4583c4
DEPS="python3"
# Python modules are imported, not linked; libpq is loaded through ctypes.
RUNTIME_DEPS="python3 postgresql"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_sdist; }
do_build() { qnx_py_wheel_pure; }
do_install() { qnx_py_install; }
