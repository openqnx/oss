# rtklib: <what it is, in one line>. Ported by request; see ports/rtklib/README.md.
# <why it is built the way it is: options, what is left out and why>
VERSION=2.5.1; GIT=https://github.com/rtklibexplorer/RTKLIB.git; REF=v2.5.1
# The console programs and the library only (rnx2rtkp, rtkrcv, str2str, convbin, pos2kml):
# the Qt applications are not built, although Qt is in the staging tree.
DEPS=""
BUILDSYS=cmake
CMAKE_ARGS_EXTRA=( -DBUILD_TESTING=OFF -DCMAKE_DISABLE_FIND_PACKAGE_QT=ON )
