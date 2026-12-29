# duckdb 2.0.1

> In-process analytical SQL database: library and shell

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://github.com/duckdb/duckdb.git (tag `v2.0.1`) |
| Build system | CMake |
| QNX patches | 5 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_duckdb`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `duckdb` (programs, shared libraries, run-time data) and `duckdb-dev` (headers, pkg-config/CMake files, static libraries; needs `duckdb`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`duckdb`](https://openqnx.github.io/oss/package/x86_64/duckdb.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/duckdb.html)) · [`duckdb-dev`](https://openqnx.github.io/oss/package/x86_64/duckdb-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/duckdb-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add duckdb` (dependencies come along); one version: `apk add duckdb=<version>` | `apk del duckdb` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install duckdb` (dependencies first) | `oss-get remove duckdb` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`duckdb-dev` the same way, by its own name (`apk add duckdb-dev`, `oss-get install duckdb-dev`, by hand with its own file and list `duckdb-dev.list`); remove it before `duckdb`, which it needs.

```sh
# on the QNX target, as root
apk add duckdb duckdb-dev
apk add qnx-test-duckdb && /usr/local/bin/qnx-port-tests/test_duckdb    # its on-target test, from tests-8.0.6-<arch>
apk del duckdb duckdb-dev qnx-test-duckdb
```

By hand (B-2), from the release `packages-8.0.6-<arch>`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/duckdb.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/duckdb.list
rm var/lib/manual/duckdb.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild duckdb` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

No other component has to be built first.

### 2. Get the upstream source

```bash
git clone --depth 1 -b v2.0.1 --recurse-submodules --shallow-submodules \
    https://github.com/duckdb/duckdb.git src/duckdb
```

### 3. Apply the QNX patches

5 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/duckdb < ports/duckdb/patches/0001-qnx-platform-name.patch
patch -p1 -d src/duckdb < ports/duckdb/patches/0002-fast-float-no-endian-h-on-qnx.patch
patch -p1 -d src/duckdb < ports/duckdb/patches/0003-block-allocator-posix-madvise.patch
patch -p1 -d src/duckdb < ports/duckdb/patches/0004-loadable-extensions-with-qcc.patch
patch -p1 -d src/duckdb < ports/duckdb/patches/0005-c-api-sel-t-name-on-qnx.patch
```

**[`0001-qnx-platform-name.patch`](patches/0001-qnx-platform-name.patch)** — Name the platform on QNX without <features.h>.

> platform.hpp includes glibc's <features.h> on every system that is not
> Windows, macOS or FreeBSD, to tell glibc from musl. QNX has no such header,
> so nothing that includes platform.hpp compiled. QNX is added to the systems
> that skip the check, and DuckDBPlatform() names it "qnx" (qnx_amd64,
> qnx_arm64) instead of "linux": extensions built for Linux cannot be loaded
> by a QNX process.

Touches: `src/include/duckdb/common/platform.hpp` · Upstream status: Pending

**[`0002-fast-float-no-endian-h-on-qnx.patch`](patches/0002-fast-float-no-endian-h-on-qnx.patch)** — fast_float: do not include <endian.h> on QNX.

> The bundled fast_float includes <endian.h> on every system it has no
> special case for. QNX has no <endian.h> (the BSD names are in
> <sys/param.h>). The header only needs the byte order, and takes it from the
> compiler's __BYTE_ORDER__, which GCC always defines, right after the
> include: on QNX nothing is included.

Touches: `third_party/fast_float/fast_float/fast_float.h` · Upstream status: Pending

**[`0003-block-allocator-posix-madvise.patch`](patches/0003-block-allocator-posix-madvise.patch)** — Block allocator: posix_madvise() on QNX, which has no madvise().

> QNX declares posix_madvise() and POSIX_MADV_DONTNEED in <sys/mman.h> but
> neither madvise() nor MADV_DONTNEED, so block_allocator.cpp did not
> compile. The call tells the system that the pages of a freed block are not
> needed; the POSIX call says the same. It is advisory (the system may keep
> the pages), which is allowed here: a block handed out again carries no
> promise about its contents. The block allocator is only active when the
> block_allocator_size setting is not 0, which is the default.

Touches: `src/storage/block_allocator.cpp` · Upstream status: Pending

**[`0004-loadable-extensions-with-qcc.patch`](patches/0004-loadable-extensions-with-qcc.patch)** — QNX: build the loadable extensions with the QNX compiler driver

> CMake identifies the QNX compiler driver (qcc/q++) as "QCC", not "GNU", so
> the configuration stopped with "EXTENSION static build is only intended for
> Linux and Windows on MVSC" at the first loadable extension. The driver runs
> GCC and GNU ld: the GNU branch (hidden visibility, --gc-sections, a version
> script or --exclude-libs) is the right one.

Touches: `extension/extension_build_tools.cmake` · Upstream status: Pending

**[`0005-c-api-sel-t-name-on-qnx.patch`](patches/0005-c-api-sel-t-name-on-qnx.patch)** — QNX: the C API's selection index type does not take the name sel_t

> duckdb.h declares "typedef uint32_t sel_t" at file scope. QNX's
> <sys/types.h> has a sel_t of its own (unsigned short), so every file that
> includes duckdb.h failed with "conflicting declaration 'typedef uint32_t
> sel_t'" -- DuckDB itself and any program using the C API. The C API now
> names the type duckdb_sel_t (the same uint32_t; on the other systems sel_t
> is still declared and duckdb_sel_t is its alias), and
> duckdb_selection_vector_get_data_ptr() returns duckdb_sel_t *.

Touches: `src/include/duckdb.h`, `src/include/duckdb_extension.h`, `src/include/duckdb/main/capi/extension_api.hpp`, `src/main/capi/v1/data_chunk-c.cpp` · Upstream status: Pending

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/duckdb -B build/$QNX_ARCH/duckdb -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DOVERRIDE_GIT_DESCRIBE=v2.0.1 \
      -DGIT_COMMIT_HASH=8d78114e90a53823803660bf821f6073ac87da8c \
      -DDUCKDB_EXPLICIT_PLATFORM=$_duckdb_platform \
      -DBUILD_SHELL=ON \
      -DBUILD_UNITTESTS=OFF \
      -DBUILD_BENCHMARKS=OFF \
      -DENABLE_JEMALLOC=OFF \
      -DENABLE_SANITIZER=OFF \
      -DENABLE_UBSAN=OFF \
      -DSET_DUCKDB_LIBRARY_VERSION=ON
cmake --build build/$QNX_ARCH/duckdb -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/duckdb
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- duckdb: an in-process analytical SQL database (columnar, vectorized execution) -- libduckdb with the C and C++ APIs and the duckdb command-line shell. Reads and writes its own database files, CSV, JSON and Parquet. MIT.
- No dependencies: zstd, re2, mbedtls, fmt, yyjson, ICU and the other libraries DuckDB uses are private copies in its source tree, compiled into libduckdb under its own namespaces.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH duckdb`.

### 5. What it installs

1675 files under `/usr/local`: 3 shared-library entries, 1 programs, 1648 headers.

```
/usr/local/lib/libduckdb.so
/usr/local/lib/libduckdb.so.2.0
/usr/local/lib/libduckdb.so.2.0.1
/usr/local/bin/duckdb
```

The complete list is `stage/<arch>/.manifest/duckdb` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa duckdb
ls dists/8.0/*/ | grep '^duckdb-'
```

This writes `duckdb-<ver>-r0.tar.gz` (run time) and `duckdb-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add duckdb
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/duckdb-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/duckdb-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_duckdb`](../../tests/src/) links duckdb the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-duckdb`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-duckdb
/usr/local/bin/qnx-port-tests/test_duckdb
```

```
== duckdb ==
  ok   ...
PASS duckdb
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_duckdb` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_duckdb`](../../tests/src/) -- a program linked against duckdb the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - library version v2.x
   - in-memory database opened
   - CREATE TABLE
   - 1000 rows appended
   - count(*) = 1000
   - sum(i) = 499500
   - avg(d) = 249.75
   - 143 rows in group g0
   - GROUP BY: 143 rows in six groups, 142 in the seventh
   - statement prepared, 2 parameters
   - result columns i INTEGER, g VARCHAR, d DOUBLE
   - bound parameters select the row 701, g1, 350.5
   - prepared statement executed
   - NULL is marked in the validity mask
   - SELECT NULL
   - a syntax error is reported with its message
   - a missing table is reported by name
   - the connection is usable after the errors
   - SET threads = 4
   - sum over 10 million rows with 4 threads
   - count(DISTINCT) over 2 million rows
   - row_number() over 7 partitions
   - json: $.a.b[1] is qnx
   - json: a struct serialized
   - icu: midnight UTC is 09:00 in Asia/Seoul
   - ... and 13 more

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | duckdb 2.0.1-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/duckdb-2.0.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | duckdb 2.0.1-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/duckdb-2.0.1-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **2.0.1**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add duckdb=<version>`), sources in `ported/duckdb/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates duckdb`; port one with `scripts/port-update duckdb`.

<details><summary>recipe.sh</summary>

```bash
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
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
