# SQLAlchemy: the Python SQL toolkit and object relational mapper -- Core
# (engines, connection pools, the SQL expression language, schema
# definition and reflection, types, transactions) and the ORM (declarative
# mapping, Session and unit of work, relationships, loading strategies),
# with the asyncio extension (sqlalchemy.ext.asyncio). Dialects for SQLite,
# PostgreSQL, MySQL/MariaDB, Oracle and SQL Server are in the package; the
# drivers are separate: sqlite3 is in python3, PostgreSQL is
# python3-psycopg, asyncio SQLite is python3-aiosqlite.
# Built with its compiled modules (engine._processors_cy, _row_cy,
# _result_cy, _util_cy, sql._cache_key_cy, _util_cy, util._collections_cy,
# _immutabledict_cy): pure-Python-mode Cython sources (the .py files run
# unchanged when the extension is absent), which Cython compiles on the
# build machine (the venv's) and the QNX compiler builds, a setuptools C
# extension like msgpack (scripts/lib/pywheel.sh). REQUIRE_SQLALCHEMY_CEXT
# makes a failed extension a failed build instead of a silent pure-Python
# package.
VERSION=2.1.10
TARBALL=https://files.pythonhosted.org/packages/a2/bb/5779a9a9a8557567a51728bcc402c14adbc5fff9d5fdfef4e47224a1d214/sqlalchemy-2.1.10.tar.gz
SHA256=fea5643722303be9cd9a9bb18924fb451046522d3a83d9b1dea118411575b182
DEPS="python3 python3-typing-extensions python3-greenlet"
# Python modules are imported, not linked: what they need is named here
# (Requires-Dist: typing-extensions >= 4.6.0). greenlet is upstream's
# "asyncio" extra: named here so that sqlalchemy.ext.asyncio works as
# installed (it is a small package, and distributions do the same).
RUNTIME_DEPS="python3 python3-typing-extensions python3-greenlet"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_sdist; }
do_configure() { qnx_py_venv "setuptools>=77.0.3" "Cython>=3.3"; }
do_build() {
  rm -rf "$S/build"   # setuptools' build tree is in the source: no stale objects
  REQUIRE_SQLALCHEMY_CEXT=1 CFLAGS="-O2 -D_QNX_SOURCE -I$STAGE$PREFIX/include/python$QNX_PYV $QNX_PREFIX_MAP_FLAGS" qnx_py_wheel
}
do_install() { qnx_py_install; }
