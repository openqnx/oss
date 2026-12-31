# Unity (ThrowTheSwitch): unit testing for C in one source file, made for
# embedded projects. Not the game engine. Upstream's CMake build makes a static
# library (libunity.a) and exports it as unity::framework.
# The fixture extension (TEST_GROUP / TEST_SETUP, unity_fixture.h) and the
# memory extension it uses (unity_memory.h) are in the library too; a program
# that does not call them does not link them.
VERSION=2.7.0; GIT=https://github.com/ThrowTheSwitch/Unity.git; REF=v2.7.0
BUILDSYS=cmake
CMAKE_ARGS_EXTRA=( -DUNITY_EXTENSION_FIXTURE=ON -DUNITY_EXTENSION_MEMORY=ON
                   -DCMAKE_POSITION_INDEPENDENT_CODE=ON )
# UNITY_INCLUDE_DOUBLE: the library then has the comparison functions for
# double. The macros that call them (TEST_ASSERT_EQUAL_DOUBLE ...) are switched
# in the header: a test that wants them is compiled with -DUNITY_INCLUDE_DOUBLE
# as well. Without it nothing changes for the test.
CMAKE_ARGS_EXTRA+=( "-DCMAKE_C_FLAGS=-DUNITY_INCLUDE_DOUBLE $QNX_PREFIX_MAP_FLAGS" )
do_install() {
  DESTDIR="$STAGE" cmake --install "$B" || return 1
  # The test runner generator, mock-friendly module generator and result
  # parsers (Ruby and Python scripts; run them with the ruby or python3
  # component, or on the development machine) and the documentation.
  mkdir -p "$STAGE$PREFIX/share/unity" "$STAGE$PREFIX/share/doc/unity" || return 1
  cp -R "$S/auto" "$STAGE$PREFIX/share/unity/" || return 1
  cp "$S"/docs/*.md "$STAGE$PREFIX/share/doc/unity/"
}
