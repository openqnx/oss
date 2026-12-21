VERSION=2.11.0; GIT=https://github.com/libexpat/libexpat.git; REF=R_2_11_0
SUBDIR=expat
CMAKE_ARGS_EXTRA=( -DEXPAT_BUILD_TESTS=OFF -DEXPAT_BUILD_EXAMPLES=OFF
                   -DEXPAT_BUILD_TOOLS=OFF -DEXPAT_SHARED_LIBS=ON
                   -DCMAKE_POSITION_INDEPENDENT_CODE=ON
                   # Hash salt entropy: QNX's libc has no getrandom, getentropy or
                   # arc4random, but has /dev/urandom (the random service). Expat
                   # 2.10 stopped reading /dev/urandom by default and then refuses
                   # to build ("no sources of high quality entropy"): turn it on,
                   # as it was by default up to 2.7.x.
                   -DEXPAT_DEV_URANDOM=ON )
