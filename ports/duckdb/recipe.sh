# duckdb: an in-process analytical SQL database (columnar, vectorized
# execution) -- libduckdb with the C and C++ APIs and the duckdb command-line
# shell. Reads and writes its own database files, CSV, JSON and Parquet.
# MIT.
VERSION=2.0.1; GIT=https://github.com/duckdb/duckdb.git; REF=v2.0.1
# No dependencies: zstd, re2, mbedtls, fmt, yyjson, ICU and the other
# libraries DuckDB uses are private copies in its source tree, compiled into
# libduckdb under its own namespaces.
DEPS=""
BUILDSYS=cmake
case "$QNX_ARCH" in aarch64*) _duckdb_platform=qnx_arm64 ;; *) _duckdb_platform=qnx_amd64 ;; esac
CMAKE_ARGS_EXTRA=(
  # The version comes from "git describe", which a shallow clone of the tag
  # cannot answer: the tag and its commit are named here.
  -DOVERRIDE_GIT_DESCRIBE=v2.0.1 -DGIT_COMMIT_HASH=8d78114e90a53823803660bf821f6073ac87da8c
  # The platform name (the directory extensions are looked up under) is
  # printed by a program the build runs, which a cross build cannot;
  # patches/0001 makes the source's own answer the same.
  -DDUCKDB_EXPLICIT_PLATFORM=$_duckdb_platform
  # The extensions of the default configuration (core_functions, parquet,
  # json, icu) are linked into the library and the shell. Extensions can
  # still be loaded from files (LOAD, dlopen); upstream publishes none for QNX.
  -DBUILD_SHELL=ON -DBUILD_UNITTESTS=OFF -DBUILD_BENCHMARKS=OFF
  # jemalloc is only built on Linux; the sanitizers are for debug builds.
  -DENABLE_JEMALLOC=OFF -DENABLE_SANITIZER=OFF -DENABLE_UBSAN=OFF
  # libduckdb.so.2.0 with the libduckdb.so link, instead of an unversioned
  # library: a program keeps finding the library it was linked with.
  -DSET_DUCKDB_LIBRARY_VERSION=ON
)
