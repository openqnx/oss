VERSION=2023.3.0; GIT=https://github.com/uxlfoundation/oneTBB.git; REF=v2023.3.0
# TBBMALLOC_PROXY_BUILD=OFF: the proxy replaces malloc only on Linux, macOS and
# Windows.  On QNX it compiles to a library with no code and no symbols, so
# preloading it would do nothing; it is left out rather than shipped empty.
CMAKE_ARGS_EXTRA=( -DTBB_TEST=OFF -DTBB_EXAMPLES=OFF -DTBB_STRICT=OFF -DBUILD_SHARED_LIBS=ON
                   -DTBBMALLOC_PROXY_BUILD=OFF )
