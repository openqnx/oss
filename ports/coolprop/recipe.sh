# coolprop: <what it is, in one line>. Ported by request; see ports/coolprop/README.md.
# <why it is built the way it is: options, what is left out and why>
VERSION=8.1.0; GIT=https://github.com/CoolProp/CoolProp.git; REF=v8.1.0
# Upstream's default configuration builds no library at all (every output is an option):
# the shared library with the C interface (CoolPropLib.h) is what is built here. The
# language wrappers (Python, MATLAB, ...) are not.
DEPS=""
# The fluid data (dev/all_fluids.cbor) is put into the library by the assembler
# (.incbin). gcc passes its -I directories on to the assembler; qcc does not, so the
# directory is named for the assembler itself.
BUILDSYS=cmake
CMAKE_ARGS_EXTRA=( -DBUILD_TESTING=OFF -DCOOLPROP_SHARED_LIBRARY=ON -DCOOLPROP_USE_CCACHE=OFF
                   "-DCMAKE_CXX_FLAGS=-std=gnu++17 -isystem $STAGE$PREFIX/include -Wa,-I$SRC_DIR/coolprop/dev $QNX_PREFIX_MAP_FLAGS" )
