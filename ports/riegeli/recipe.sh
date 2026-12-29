# riegeli: Google's file format for sequences of records (protocol buffer
# messages or plain strings) with compression, checksums and recovery from
# damage -- libriegeli (its readers and writers, records, chunk encodings,
# Brotli/Zstd/Snappy/xz/zlib/bzip2/LZ4 compression) and describe_riegeli_file.
# riegeli has no releases: pinned to a commit of its master branch. No patches:
# what the port changed in the 2023 commit is upstream now (CRC-32C with
# abseil, the installed names of zlib's and LZ4's headers, protobuf's newer
# interfaces).
VERSION=0_git20261218; GIT=https://github.com/google/riegeli.git; COMMIT=d5998e2f886bc4c4be2a61f9bb729ad02b176d4d
DEPS="abseil protobuf brotli zstd snappy xz zlib bzip2 lz4 highwayhash"
BUILDSYS=custom
# Upstream builds only with Bazel. files/CMakeLists.txt builds the library
# from the same sources (all of riegeli/ except the TensorFlow ops). The
# protobuf code is generated with the host protoc the protobuf recipe built
# (the version its generated code must match). Left out: ReaderCFile()/
# WriterCFile() (a Reader/Writer as a stdio FILE*), made with glibc's
# fopencookie(), which QNX's C library does not have. snappy is built without
# RTTI, so riegeli's snappy stream adapters are too. Also left out: the MD5
# and SHA digesters (headers only), which include BoringSSL's <openssl/base.h>,
# and riegeli/gcs, which needs google-cloud-cpp.
_host_protoc() { find "$BUILD_DIR/host/protobuf" -maxdepth 1 -name 'protoc*' -type f -perm -u+x | head -1; }
do_configure() {
  cmake -S "$RECIPE_DIR/riegeli/files" -B "$B" -G Ninja -DCMAKE_TOOLCHAIN_FILE="$TOOLCHAIN_DIR/qnx-$QNX_ARCH.cmake" \
    -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$PREFIX" -DRIEGELI_SOURCE_DIR="$S" -DPROTOC="$(_host_protoc)" \
    -Dabsl_DIR="$STAGE$PREFIX/lib/cmake/absl" -Dprotobuf_DIR="$STAGE$PREFIX/lib/cmake/protobuf"
}
do_build() { cmake --build "$B" -j"$(nproc)"; }
do_install() { DESTDIR="$STAGE" cmake --install "$B"; }
