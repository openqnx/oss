# CppUTest: unit tests for C and C++, widely used for embedded firmware, with
# memory leak detection and a mocking library (CppUTestExt). Static libraries,
# as upstream builds them. 4.0 is the last numbered release;
# "latest-passing-build" on the release page is a moving snapshot of master.
VERSION=4.0; GIT=https://github.com/cpputest/cpputest.git; REF=v4.0
BUILDSYS=cmake
# LONGLONG: the comparison macros for long long. The setting is written to the
# installed CppUTestGeneratedConfig.h, so tests see the same as the library.
CMAKE_ARGS_EXTRA=( -DTESTS=OFF -DEXAMPLES=OFF -DLONGLONG=ON -DWERROR=OFF
                   -DCMAKE_POSITION_INDEPENDENT_CODE=ON )
