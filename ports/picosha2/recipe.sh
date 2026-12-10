# picosha2: a header-only SHA-256 implementation in C++ (picosha2::hash256,
# hash256_hex_string, and a streaming hash256_one_by_one). libmavlike and
# MAVSDK use it for MAVLink 2 message signing.
# This is the fork MAVSDK builds against: upstream PicoSHA2 (okdshin) plus a
# CMake install step, which adds the picosha2Config.cmake that
# find_package(picosha2) needs. The fork has no release tags, so its commit is
# pinned; 1.0.1 is the version its CMake package reports, the date that of
# the commit.
VERSION=1.0.1-git-20250712; GIT=https://github.com/julianoes/PicoSHA2.git; COMMIT=1bf940d8a03bb752604fbb366d47b97b50b9e6ce
DEPS=""
BUILDSYS=cmake
# Nothing is compiled: the example programs and the test stay off (the default).
CMAKE_ARGS_EXTRA=( -DPICOSHA2_TEST=OFF -DPICOSHA2_EXAMPLE=OFF )
