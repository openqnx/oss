# psycopg-c: the C implementation of psycopg 3 (the optional "c"
# distribution). Same API as python3-psycopg, which it speeds up: psycopg
# imports psycopg_c when it is installed (psycopg.pq.__impl__ == "c") and
# falls back to its pure-Python implementation otherwise. Two extension
# modules (psycopg_c._psycopg, psycopg_c.pq) linked with libpq; the source
# distribution carries the C files Cython generated, so no Cython is needed.
# Cross compiled like cffi (scripts/lib/pywheel.sh). Its build backend asks
# pg_config for libpq's include and library directories: a small pg_config
# in the build directory answers with the staged postgresql component (the
# real one is a QNX program). Patch 0001: QNX has no <endian.h>.
VERSION=3.3.10
TARBALL=https://files.pythonhosted.org/packages/fe/00/4f16c92d5f4779a39a8dbae36f07f152f5429f74a931e42ea5791d7ec6fc/psycopg_c-3.3.10.tar.gz
SHA256=6591572660e5e7d34bfc8eacad1886414feed3d11ba6e5fb9a6278e1ffc4ee3c
DEPS="python3 postgresql"
# psycopg_c is imported by psycopg, which must be the same version.
RUNTIME_DEPS="python3 python3-psycopg"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_sdist; }
# The build backend pins setuptools to this exact version.
do_configure() { qnx_py_venv "setuptools==84.1.0" "wheel>=0.37"; }
do_build() {
  rm -rf "$S/build" "$B/pgc" && mkdir -p "$B/pgc" && \
  printf '#!/bin/sh\ncase "$1" in\n  --includedir) echo "%s" ;;\n  --libdir) echo "%s" ;;\n  *) echo "pg_config (build-time stand-in): $1 not supported" >&2; exit 1 ;;\nesac\n' \
    "$STAGE$PREFIX/include" "$STAGE$PREFIX/lib" > "$B/pgc/pg_config" && chmod 755 "$B/pgc/pg_config" && \
  PATH="$B/pgc:$PATH" CFLAGS="-O2 -D_QNX_SOURCE -I$STAGE$PREFIX/include/python$QNX_PYV" \
  LDFLAGS="-L$STAGE$PREFIX/lib" qnx_py_wheel
}
do_install() { qnx_py_install; }
