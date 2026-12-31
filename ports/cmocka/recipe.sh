# cmocka: unit tests for C with mock objects, expectations on parameters, and
# signals turned into test failures; needs only the C library.
# From cmocka.org, the project's own release site (the GitHub mirror stops at
# 1.1.5); the archive's PGP signature was checked with the maintainer's key
# (8DFF 53E1 8F2A BC8D 8F3C 9223 7EE0 FC4D CC01 4E3D).
VERSION=2.0.5
TARBALL=https://cmocka.org/files/2.0/cmocka-2.0.5.tar.xz
SHA256=84303d93cff31654a52deb500b2593dac188abd4420bafa9cf7ed346670368c1
BUILDSYS=cmake
# RT_LIBRARY: clock_gettime is in QNX's libc; without this the empty librt.a
# that stands in for -lrt in the build would be named as a needed library.
CMAKE_ARGS_EXTRA=( -DBUILD_SHARED_LIBS=ON -DWITH_EXAMPLES=OFF -DUNIT_TESTING=OFF
                   -DRT_LIBRARY= )
