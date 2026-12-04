# geos: <what it is, in one line>. Ported by request; see ports/geos/README.md.
# <why it is built the way it is: options, what is left out and why>
VERSION=3.15.1; GIT=https://github.com/libgeos/geos.git; REF=3.15.1
DEPS=""            # components it needs first (ports/<name>), space separated
BUILDSYS=cmake
CMAKE_ARGS_EXTRA=( -DBUILD_TESTING=OFF )
