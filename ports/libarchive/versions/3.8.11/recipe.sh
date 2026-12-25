VERSION=3.8.11; GIT=https://github.com/libarchive/libarchive.git; REF=v3.8.11
# Also linked at run time (found by scripts/gen-dependency-index): expat lz4
DEPS="zlib bzip2 xz zstd openssl libxml2 expat lz4"
# iconv: QNX SDP ships libiconv (CP437, CP932, ... verified on the target).
# Without it libarchive cannot convert archive name charsets (hdrcharset=,
# non-UTF-8 zip/7z/cpio names) and its CMake also skips libxml2, which leaves
# the xar writer out ("Xar not supported on this platform").
CMAKE_ARGS_EXTRA=( -DBUILD_SHARED_LIBS=ON -DENABLE_TEST=OFF -DENABLE_CPIO=OFF
                   -DENABLE_CAT=OFF -DENABLE_TAR=ON -DENABLE_ACL=OFF
                   -DENABLE_ICONV=ON -DENABLE_PCREPOSIX=OFF
                   -DCMAKE_POSITION_INDEPENDENT_CODE=ON )
