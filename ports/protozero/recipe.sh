# protozero: <what it is, in one line>. Ported by request; see ports/protozero/README.md.
# <why it is built the way it is: options, what is left out and why>
VERSION=1.8.2; GIT=https://github.com/mapbox/protozero.git; REF=v1.8.2
DEPS=""            # components it needs first (ports/<name>), space separated
BUILDSYS=cmake
CMAKE_ARGS_EXTRA=( -DBUILD_TESTING=OFF )
