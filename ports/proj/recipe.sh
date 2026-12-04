# proj: <what it is, in one line>. Ported by request; see ports/proj/README.md.
# <why it is built the way it is: options, what is left out and why>
VERSION=9.9.0; GIT=https://github.com/OSGeo/PROJ.git; REF=9.9.0
# proj.db (the coordinate reference system database) is made at build time by running
# sqlite3 on the build machine: the QNX sqlite3 in the staging tree cannot run here, so a
# small host program (files/host-sqlite3, Python's sqlite3 module) is named instead.
# The command-line programs are built; the tests (which download googletest) are not.
DEPS="sqlite libtiff curl"
BUILDSYS=cmake
CMAKE_ARGS_EXTRA=( -DBUILD_TESTING=OFF "-DEXE_SQLITE3=$RECIPE_DIR/proj/files/host-sqlite3" )
