# Pinned to the commit the xnnpack component's XNNPACK (and TensorFlow Lite
# 2.22.1) builds with.
VERSION=0-git-20260909; GIT=https://github.com/google/pthreadpool.git; COMMIT=15a6644ba1c45f1acc16ac1e883efc3e56c6bed2
DEPS="fxdiv"
CMAKE_ARGS_EXTRA=( -DPTHREADPOOL_BUILD_TESTS=OFF -DPTHREADPOOL_BUILD_BENCHMARKS=OFF -DPTHREADPOOL_LIBRARY_TYPE=shared
                   -DFXDIV_SOURCE_DIR="$SRC_DIR/fxdiv" -DPTHREADPOOL_SYNC_PRIMITIVE=condvar )
# pthreadpool builds fxdiv from FXDIV_SOURCE_DIR and, with it, installs
# fxdiv.h -- the fxdiv component's header. Leave that one to fxdiv.
do_install() { DESTDIR="$STAGE" cmake --install "$B" && rm -f "$STAGE$PREFIX/include/fxdiv.h"; }
