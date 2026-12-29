# arrow 27.0.0

> Apache Arrow and Parquet C++ libraries: columnar data, compute, datasets

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://archive.apache.org/dist/arrow/arrow-27.0.0/apache-arrow-27.0.0.tar.gz |
| SHA-256 | `ba2fa116c48f99f16566729bdf9f97da38b639916ba1c6988abbb51915f4f33e` |
| Build system | CMake |
| QNX patches | 3 |
| Build dependencies | [`boost`](../boost/) [`thrift`](../thrift/) [`openssl`](../openssl/) [`zlib`](../zlib/) [`zstd`](../zstd/) [`lz4`](../lz4/) [`snappy`](../snappy/) [`brotli`](../brotli/) [`bzip2`](../bzip2/) [`re2`](../re2/) [`abseil`](../abseil/) [`utf8proc`](../utf8proc/) [`xsimd`](../xsimd/) [`rapidjson`](../rapidjson/) [`uriparser`](../uriparser/) |
| Run-time dependencies | [`abseil`](../abseil/) [`brotli`](../brotli/) [`bzip2`](../bzip2/) [`lz4`](../lz4/) [`openssl`](../openssl/) [`re2`](../re2/) [`snappy`](../snappy/) [`thrift`](../thrift/) [`uriparser`](../uriparser/) [`utf8proc`](../utf8proc/) [`zlib`](../zlib/) [`zstd`](../zstd/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_arrow`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `arrow` (programs, shared libraries, run-time data) and `arrow-dev` (headers, pkg-config/CMake files, static libraries; needs `arrow`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`arrow`](https://openqnx.github.io/oss/package/x86_64/arrow.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/arrow.html)) · [`arrow-dev`](https://openqnx.github.io/oss/package/x86_64/arrow-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/arrow-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add arrow` (dependencies come along); one version: `apk add arrow=<version>` | `apk del arrow` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install arrow` (dependencies first) | `oss-get remove arrow` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`arrow-dev` the same way, by its own name (`apk add arrow-dev`, `oss-get install arrow-dev`, by hand with its own file and list `arrow-dev.list`); remove it before `arrow`, which it needs.

```sh
# on the QNX target, as root
apk add arrow arrow-dev
apk add qnx-test-arrow && /usr/local/bin/qnx-port-tests/test_arrow    # its on-target test, from tests-8.0.6-<arch>
apk del arrow arrow-dev qnx-test-arrow
```

By hand (B-2), from the release `packages-8.0.6-<arch>`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/arrow.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/arrow.list
rm var/lib/manual/arrow.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild arrow` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (21 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild boost thrift openssl zlib zstd lz4 snappy brotli bzip2 re2 abseil utf8proc xsimd rapidjson uriparser
```

<details><summary>Full build chain (21)</summary>

[`abseil`](../abseil/) [`boost`](../boost/) [`brotli`](../brotli/) [`bzip2`](../bzip2/) [`gettext`](../gettext/) [`libevent`](../libevent/) [`libiconv`](../libiconv/) [`libunistring`](../libunistring/) [`lz4`](../lz4/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`rapidjson`](../rapidjson/) [`re2`](../re2/) [`snappy`](../snappy/) [`thrift`](../thrift/) [`uriparser`](../uriparser/) [`utf8proc`](../utf8proc/) [`xsimd`](../xsimd/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
URL=https://archive.apache.org/dist/arrow/arrow-27.0.0/apache-arrow-27.0.0.tar.gz
mkdir -p dist src/arrow
curl -fL -o dist/$(basename $URL) $URL
echo "ba2fa116c48f99f16566729bdf9f97da38b639916ba1c6988abbb51915f4f33e  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/arrow --strip-components=1
```

The project lives in the `cpp/` subdirectory of the repository.

### 3. Apply the QNX patches

3 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/arrow < ports/arrow/patches/0001-qnx-compiler-driver-is-gnu.patch
patch -p1 -d src/arrow < ports/arrow/patches/0002-qnx-total-memory.patch
patch -p1 -d src/arrow < ports/arrow/patches/0003-qnx-zoneinfo-directory.patch
```

**[`0001-qnx-compiler-driver-is-gnu.patch`](patches/0001-qnx-compiler-driver-is-gnu.patch)** — QNX: accept the QNX compiler driver as a GNU compiler

> CMake identifies qcc/q++ as "QCC". SetupCxxFlags.cmake knows MSVC, Clang,
> GNU and Intel and stops with "Unknown compiler: QCC" otherwise. The driver
> runs GCC: the GNU branches (warning flags, -fno-semantic-interposition,
> -ftree-vectorize) apply.

Touches: `cpp/cmake_modules/SetupCxxFlags.cmake` · Upstream status: Pending

**[`0002-qnx-total-memory.patch`](patches/0002-qnx-total-memory.patch)** — QNX: report the installed memory

> arrow::internal::GetTotalMemoryBytes() knows Windows, macOS and Linux and
> returns 0 on every other system. QNX gives the number of physical pages
> with sysconf(_SC_PHYS_PAGES).

Touches: `cpp/src/arrow/util/io_util.cc` · Upstream status: Pending

**[`0003-qnx-zoneinfo-directory.patch`](patches/0003-qnx-zoneinfo-directory.patch)** — Find the time zone database of the tzdata port on QNX

> QNX has no /usr/share/zoneinfo; the tzdata port installs the database in
> /usr/local/share/zoneinfo. Without it every function that takes a time zone
> failed: "Cannot locate or parse timezone 'UTC': discover_tz_dir failed to
> find zoneinfo".

Touches: `cpp/src/arrow/vendored/datetime/tz.cpp` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/arrow/cpp; B=build/$QNX_ARCH/arrow; mkdir -p $B
```

```bash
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
```

```bash
do_configure() {
  CXXFLAGS="-I$SRCROOT/bundled-headers/include" \
  cmake -S "$S" -B "$B" -G Ninja -DCMAKE_TOOLCHAIN_FILE="$TOOLCHAIN_DIR/qnx-$QNX_ARCH.cmake" \
    -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$PREFIX" \
    -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
    "${CMAKE_ARGS_EXTRA[@]}"
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- Apache Arrow (C++): the columnar in-memory format and its libraries -- arrays, tables and record batches, the IPC stream and file (Feather) formats, compute kernels, CSV and JSON readers, local filesystem, datasets, the Acero streaming query engine, and Apache Parquet files (libparquet, with modular encryption). Built: libarrow, libarrow_compute, libarrow_acero, libarrow_dataset, libparquet, with zstd, lz4, snappy, brotli, zlib and bzip2 compression, and the Parquet command line tools (parquet-reader, parquet-dump-schema, ...). Not built: the cloud filesystems (S3, GCS, Azure, HDFS), Flight, Gandiva, ORC, Substrait, CUDA. The release tarball (the Git repository carries the test data as submodules); the C++ sources are in cpp/.
- tzdata: the time zone database (patches/0003).
- simdjson: Arrow needs 4.3.0 or later for its JSON reader and the installed component is older, so Arrow compiles the release its versions.txt pins into libarrow (static, not installed). The archive is fetched here, with the source (checksum from versions.txt), and named to Arrow's CMake files through ARROW_SIMDJSON_URL, so that configuring needs no network.
- aarch64: no run-time dispatch to SVE kernels -- the detection behind it reads the Linux auxiliary vector. x86_64 keeps the default: SSE4.2 as the baseline and AVX2/AVX-512 kernels chosen with CPUID at run time.
- A copy of the headers Arrow bundles (simdjson, and cpp/thirdparty's FlatBuffers, whose release the generated IPC code is tied to, and hadoop) goes in CXXFLAGS as -I, which is searched ahead of the toolchain's -isystem staging directory; otherwise the installed components' headers of those names won ("'builder' in namespace 'simdjson' does not name a type", "Non-compatible flatbuffers version included"). A copy, because CMake also names the bundled directories with -isystem, and GCC ignores a -I for a directory it already has as a system one.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH arrow`.

### 5. What it installs

443 files under `/usr/local`: 15 shared-library entries, 5 programs, 379 headers.

```
/usr/local/lib/libarrow.so
/usr/local/lib/libarrow.so.2700
/usr/local/lib/libarrow.so.2700.0.0
/usr/local/lib/libarrow_acero.so
/usr/local/lib/libarrow_acero.so.2700
/usr/local/lib/libarrow_acero.so.2700.0.0
/usr/local/lib/libarrow_compute.so
/usr/local/lib/libarrow_compute.so.2700
/usr/local/lib/libarrow_compute.so.2700.0.0
/usr/local/lib/libarrow_dataset.so
/usr/local/lib/libarrow_dataset.so.2700
/usr/local/lib/libarrow_dataset.so.2700.0.0
/usr/local/lib/libparquet.so
/usr/local/lib/libparquet.so.2700
/usr/local/lib/libparquet.so.2700.0.0
/usr/local/bin/parquet-dump-arrow-statistics
...
```

The complete list is `stage/<arch>/.manifest/arrow` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa arrow
ls dists/8.0/*/ | grep '^arrow-'
```

This writes `arrow-<ver>-r0.tar.gz` (run time) and `arrow-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add arrow
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/arrow-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/arrow-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_arrow`](../../tests/src/) links arrow the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-arrow`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-arrow
/usr/local/bin/qnx-port-tests/test_arrow
```

```
== arrow ==
  ok   ...
PASS arrow
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_arrow` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_arrow`](../../tests/src/) -- a program linked against arrow the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - version 27.0.0, headers and library
   - the codecs zstd, lz4, snappy, gzip, brotli and bz2 are built in
   - the compute function registry lists more than 200 functions
   - an int64 array of 5 with one null
   - its buffers: the validity bitmap is 10111, 40 bytes of values
   - ValidateFull and ToString
   - a zero-copy slice
   - a string array: offsets and 12 bytes of data
   - an array whose buffer is too small: Validate says Invalid
   - a table of 100 rows and 4 columns
   - a slice of 5 rows from row 10
   - SelectColumns: x, id
   - table equality
   - two tables concatenated: 200 rows in 2 chunks
   - CombineChunks: 1 chunk
   - sum of 0..999 = 499500
   - count of the non-null values: 666
   - mean of x = 124.875
   - add a scalar
   - sort_indices of 3, 1, 2, null: 1, 2, 0, 3
   - add_checked on INT64_MAX + 1: Invalid (overflow)
   - utf8_upper
   - cast int64 to string
   - an unknown function: KeyError
   - an expression prints as (id > 995) and (grp == \"g2\")
   - ... and 26 more

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | arrow 27.0.0-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/arrow-27.0.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | arrow 27.0.0-r1 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/arrow-27.0.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | arrow 27.0.0-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/arrow-27.0.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | arrow 27.0.0-r1 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/arrow-27.0.0-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **27.0.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add arrow=<version>`), sources in `ported/arrow/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates arrow`; port one with `scripts/port-update arrow`.

<details><summary>recipe.sh</summary>

```bash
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
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
