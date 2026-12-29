# Apache Arrow (C++): the columnar in-memory format and its libraries --
# arrays, tables and record batches, the IPC stream and file (Feather)
# formats, compute kernels, CSV and JSON readers, local filesystem,
# datasets, the Acero streaming query engine, and Apache Parquet files
# (libparquet, with modular encryption).
# Built: libarrow, libarrow_compute, libarrow_acero, libarrow_dataset,
# libparquet, with zstd, lz4, snappy, brotli, zlib and bzip2 compression,
# and the Parquet command line tools (parquet-reader, parquet-dump-schema,
# ...). Not built: the cloud filesystems (S3, GCS, Azure, HDFS), Flight,
# Gandiva, ORC, Substrait, CUDA.
# The release tarball (the Git repository carries the test data as
# submodules); the C++ sources are in cpp/.
VERSION=27.0.0
TARBALL=https://archive.apache.org/dist/arrow/arrow-27.0.0/apache-arrow-27.0.0.tar.gz
SHA256=ba2fa116c48f99f16566729bdf9f97da38b639916ba1c6988abbb51915f4f33e
SUBDIR=cpp
DEPS="boost thrift openssl zlib zstd lz4 snappy brotli bzip2 re2 abseil utf8proc xsimd rapidjson uriparser"
# tzdata: the time zone database (patches/0003).
RUNTIME_DEPS="tzdata"
# simdjson: Arrow needs 4.3.0 or later for its JSON reader and the installed
# component is older, so Arrow compiles the release its versions.txt pins
# into libarrow (static, not installed). The archive is fetched here, with
# the source (checksum from versions.txt), and named to Arrow's CMake files
# through ARROW_SIMDJSON_URL, so that configuring needs no network.
SIMDJSON_VERSION=5.2.0
SIMDJSON_SHA256=499176afd4b32fbe6f65551ef573b880407280072e1c19e22df0b45da58cdf64
export ARROW_SIMDJSON_URL="$DIST_DIR/simdjson-$SIMDJSON_VERSION.tar.gz"
do_patch() {
  mkdir -p "$DIST_DIR"
  [ -f "$ARROW_SIMDJSON_URL" ] || curl -fsSL --retry 3 -o "$ARROW_SIMDJSON_URL" \
    "https://github.com/simdjson/simdjson/archive/refs/tags/v$SIMDJSON_VERSION.tar.gz" || return 1
  echo "$SIMDJSON_SHA256  $ARROW_SIMDJSON_URL" | sha256sum -c --status || { echo "checksum mismatch: $ARROW_SIMDJSON_URL"; rm -f "$ARROW_SIMDJSON_URL"; return 1; }
  local h="$SRCROOT/bundled-headers"
  mkdir -p "$h" &&
    tar -xzf "$ARROW_SIMDJSON_URL" -C "$h" --strip-components=1 "simdjson-$SIMDJSON_VERSION/include" &&
    cp -a "$SRCROOT/cpp/thirdparty/flatbuffers/include/." "$SRCROOT/cpp/thirdparty/hadoop/include/." "$h/include/" || return 1
  [ -f "$h/include/simdjson.h" ] && [ -f "$h/include/flatbuffers/flatbuffers.h" ] || { echo "bundled headers missing in $h"; return 1; }
}
# aarch64: no run-time dispatch to SVE kernels -- the detection behind it
# reads the Linux auxiliary vector. x86_64 keeps the default: SSE4.2 as the
# baseline and AVX2/AVX-512 kernels chosen with CPUID at run time.
case "$QNX_ARCH" in
  aarch64le) _arrow_simd=( -DARROW_RUNTIME_SIMD_LEVEL=NONE ) ;;
  *)         _arrow_simd=( ) ;;
esac
CMAKE_ARGS_EXTRA=(
  -DARROW_BUILD_SHARED=ON -DARROW_BUILD_STATIC=OFF
  -DARROW_BUILD_TESTS=OFF -DARROW_BUILD_BENCHMARKS=OFF -DARROW_BUILD_EXAMPLES=OFF
  -DARROW_BUILD_UTILITIES=OFF -DARROW_TESTING=OFF
  -DARROW_COMPUTE=ON -DARROW_CSV=ON -DARROW_JSON=ON -DARROW_IPC=ON
  -DARROW_FILESYSTEM=ON -DARROW_DATASET=ON -DARROW_ACERO=ON
  -DARROW_PARQUET=ON -DPARQUET_REQUIRE_ENCRYPTION=ON -DPARQUET_BUILD_EXECUTABLES=ON
  -DARROW_WITH_ZSTD=ON -DARROW_WITH_LZ4=ON -DARROW_WITH_SNAPPY=ON -DARROW_WITH_BROTLI=ON
  -DARROW_WITH_ZLIB=ON -DARROW_WITH_BZ2=ON -DARROW_WITH_UTF8PROC=ON -DARROW_WITH_RE2=ON
  -DARROW_S3=OFF -DARROW_GCS=OFF -DARROW_AZURE=OFF -DARROW_HDFS=OFF
  -DARROW_FLIGHT=OFF -DARROW_GANDIVA=OFF -DARROW_ORC=OFF -DARROW_SUBSTRAIT=OFF -DARROW_CUDA=OFF
  -DARROW_WITH_OPENTELEMETRY=OFF
  # The allocators: the system's. (Arrow builds its own copies of mimalloc
  # and jemalloc when they are enabled.)
  -DARROW_MIMALLOC=OFF -DARROW_JEMALLOC=OFF
  # No <execinfo.h> on QNX.
  -DARROW_WITH_BACKTRACE=OFF
  # Everything from the installed components, except simdjson: Arrow needs
  # 4.3.0 or newer and builds the version its release pins (versions.txt,
  # checksum verified) into libarrow.
  -DARROW_DEPENDENCY_SOURCE=SYSTEM -Dsimdjson_SOURCE=BUNDLED
  -DARROW_THRIFT_USE_SHARED=ON -DARROW_USE_CCACHE=OFF
  "${_arrow_simd[@]}"
)
# A copy of the headers Arrow bundles (simdjson, and cpp/thirdparty's
# FlatBuffers, whose release the generated IPC code is tied to, and hadoop)
# goes in CXXFLAGS as -I, which is searched ahead of the toolchain's
# -isystem staging directory; otherwise the installed components' headers of
# those names won ("'builder' in namespace 'simdjson' does not name a type",
# "Non-compatible flatbuffers version included"). A copy, because CMake also
# names the bundled directories with -isystem, and GCC ignores a -I for a
# directory it already has as a system one.
do_configure() {
  CXXFLAGS="-I$SRCROOT/bundled-headers/include" \
  cmake -S "$S" -B "$B" -G Ninja -DCMAKE_TOOLCHAIN_FILE="$TOOLCHAIN_DIR/qnx-$QNX_ARCH.cmake" \
    -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$PREFIX" \
    -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
    "${CMAKE_ARGS_EXTRA[@]}"
}
