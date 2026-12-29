# gnatcoll-db: GNATcoll database packages: GNATCOLL.SQL with its ORM (gnatcoll_sql), the
# SQLite and PostgreSQL back ends (gnatcoll_sqlite, gnatcoll_postgres), the cross-reference
# database GNATCOLL.Xref (gnatcoll_xref), and the tools gnatcoll_db2ada, gnatcoll_sqlite2ada,
# gnatcoll_postgres2ada, gnatcoll_all2ada (database schema -> Ada; their -orm output uses
# share/gnatcoll/dborm.py and python3) and gnatinspect.
#
# License: gnatcoll_sql, gnatcoll_sqlite and gnatcoll_postgres are GPL-3.0-or-later with the
# GCC Runtime Library Exception 3.1 (the GNADE part of gnatcoll_postgres: GPL-2.0-or-later
# with the equivalent GNAT exception). GNATCOLL.Xref (gnatcoll_xref) is GPL-3.0-or-later
# WITHOUT the exception: a program that links it is under the GPL.
VERSION=26.0.0; GIT=https://github.com/AdaCore/gnatcoll-db.git; REF=v26.0.0
BUILDSYS=custom
DEPS="gnat-runtime gprbuild xmlada libgpr gnatcoll-core gnatcoll-bindings sqlite postgresql"
# dborm.py (gnatcoll_db2ada -orm)
RUNTIME_DEPS="python3"
. "$WS/ports/gprbuild/files/ada-env.sh"
_LIBS="sql sqlite postgres xref"
_TOOLS="gnatcoll_db2ada/gnatcoll_db2ada gnatcoll_db2ada/gnatcoll_sqlite2ada
        gnatcoll_db2ada/gnatcoll_postgres2ada gnatcoll_db2ada/gnatcoll_all2ada gnatinspect/gnatinspect"
# GNATCOLL_SQLITE=external: the sqlite component, not the copy in the release
_OPTS=( -XGNATCOLL_VERSION=$VERSION -XGNATCOLL_SQLITE=external )
do_patch() {
  # QNX has no "python", the python3 component installs python3
  sed -i 's/(Command     => "python",/(Command     => "python3",/' "$SRCROOT/gnatcoll_db2ada/gnatcoll-db2ada-main.adb"
  grep -q '"python3",' "$SRCROOT/gnatcoll_db2ada/gnatcoll-db2ada-main.adb"
}
do_configure() { rm -rf "$B" && cp -a "$S" "$B"; }
_paths() { export GPR_PROJECT_PATH="$B/sql:$B/sqlite:$B/postgres:$B/xref:$GPR_PROJECT_PATH"; }
do_build() {
  ada_env || return 1; cd "$B" || return 1; _paths
  local k p
  for k in $ADA_KINDS; do for p in $_LIBS; do
    ada_lib_build $k $p/gnatcoll_$p.gpr "${_OPTS[@]}" || return 1; done; done
  for p in $_TOOLS; do ada_lib_build static $p.gpr "${_OPTS[@]}" || return 1; done
}
do_install() {
  ada_env || return 1; cd "$B" || return 1; _paths
  local k p
  for k in $ADA_KINDS; do for p in $_LIBS; do
    ada_lib_install $k $p/gnatcoll_$p.gpr "${_OPTS[@]}" --install-name=gnatcoll_$p || return 1; done; done
  for p in $_TOOLS; do
    ada_lib_install static $p.gpr "${_OPTS[@]}" --mode=usage --no-project || return 1; done
  ada_shlibs_to_libdir && ada_check_installed || return 1
  install -Dm644 -t "$STAGE$PREFIX/share/doc/gnatcoll-db" "$S/COPYING3" "$S/COPYING.RUNTIME"
}
