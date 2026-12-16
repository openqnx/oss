VERSION=2.15.4; GIT=https://gitlab.gnome.org/GNOME/libxml2.git; REF=v2.15.4
DEPS="zlib python3"
# Since 2.15 Schematron is off by default (LIBXML2_WITH_SCHEMATRON OFF in
# CMakeLists.txt): the 2.13 package had it, and schematron.h is still installed.
CMAKE_ARGS_EXTRA=( -DBUILD_SHARED_LIBS=ON -DLIBXML2_WITH_PYTHON=ON -DLIBXML2_WITH_SCHEMATRON=ON
                   -DLIBXML2_WITH_TESTS=OFF -DLIBXML2_WITH_PROGRAMS=OFF
                   -DLIBXML2_WITH_ICONV=OFF -DLIBXML2_WITH_ZLIB=ON
                   -DCMAKE_POSITION_INDEPENDENT_CODE=ON )
# Python bindings (libxml2.py + libxml2mod.so) for the target's python3, which
# itstool imports. The generator runs on the build host's Python of the same
# version; headers and library come from staging. They install into
# site-packages; the module links no libpython, so libxml2 itself does not
# depend on python3. In 2.15 the module's C wrappers are generated from
# Doxygen XML: the build host needs doxygen. CMake looks for Python3 (not
# Python) in 2.15; patches/0001 keeps the plain libxml2mod.so name.
# LZMA support is gone upstream (2.15), so xz is no longer a dependency.
_pv=3.14
CMAKE_ARGS_EXTRA+=( -DPython3_EXECUTABLE="$WS/hosttools/bin/python$_pv"
                    -DPython3_INCLUDE_DIR="$STAGE$PREFIX/include/python$_pv"
                    -DPython3_LIBRARY="$STAGE$PREFIX/lib/libpython$_pv.so"
                    -DLIBXML2_PYTHON_INSTALL_DIR="$PREFIX/lib/python$_pv/site-packages" )
