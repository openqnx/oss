# python3-pyarrow 27.0.0

> Python library of Apache Arrow: arrays, tables, Parquet, datasets

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://archive.apache.org/dist/arrow/arrow-27.0.0/apache-arrow-27.0.0.tar.gz |
| SHA-256 | `ba2fa116c48f99f16566729bdf9f97da38b639916ba1c6988abbb51915f4f33e` |
| Build system | custom (see recipe) |
| QNX patches | 2 |
| Build dependencies | [`python3`](../python3/) [`numpy`](../numpy/) [`arrow`](../arrow/) |
| Run-time dependencies | [`arrow`](../arrow/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_python3_pyarrow`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `python3-pyarrow` (programs, shared libraries, run-time data) and `python3-pyarrow-dev` (headers, pkg-config/CMake files, static libraries; needs `python3-pyarrow`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`python3-pyarrow`](https://openqnx.github.io/oss/package/x86_64/python3-pyarrow.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/python3-pyarrow.html)) · [`python3-pyarrow-dev`](https://openqnx.github.io/oss/package/x86_64/python3-pyarrow-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/python3-pyarrow-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add python3-pyarrow` (dependencies come along); one version: `apk add python3-pyarrow=<version>` | `apk del python3-pyarrow` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install python3-pyarrow` (dependencies first) | `oss-get remove python3-pyarrow` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`python3-pyarrow-dev` the same way, by its own name (`apk add python3-pyarrow-dev`, `oss-get install python3-pyarrow-dev`, by hand with its own file and list `python3-pyarrow-dev.list`); remove it before `python3-pyarrow`, which it needs.

```sh
# on the QNX target, as root
apk add python3-pyarrow python3-pyarrow-dev
apk add qnx-test-python3-pyarrow && /usr/local/bin/qnx-port-tests/test_python3_pyarrow    # its on-target test, from tests-8.0.6-<arch>-p
apk del python3-pyarrow python3-pyarrow-dev qnx-test-python3-pyarrow
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/python3-pyarrow.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/python3-pyarrow.list
rm var/lib/manual/python3-pyarrow.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild python3-pyarrow` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (30 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild python3 numpy arrow
```

<details><summary>Full build chain (30)</summary>

[`abseil`](../abseil/) [`arrow`](../arrow/) [`boost`](../boost/) [`brotli`](../brotli/) [`bzip2`](../bzip2/) [`expat`](../expat/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`libevent`](../libevent/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libunistring`](../libunistring/) [`lz4`](../lz4/) [`ncurses`](../ncurses/) [`numpy`](../numpy/) [`openblas`](../openblas/) [`openssl`](../openssl/) [`python3`](../python3/) [`rapidjson`](../rapidjson/) [`re2`](../re2/) [`readline`](../readline/) [`snappy`](../snappy/) [`sqlite`](../sqlite/) [`thrift`](../thrift/) [`uriparser`](../uriparser/) [`utf8proc`](../utf8proc/) [`xsimd`](../xsimd/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
URL=https://archive.apache.org/dist/arrow/arrow-27.0.0/apache-arrow-27.0.0.tar.gz
mkdir -p dist src/python3-pyarrow
curl -fL -o dist/$(basename $URL) $URL
echo "ba2fa116c48f99f16566729bdf9f97da38b639916ba1c6988abbb51915f4f33e  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/python3-pyarrow --strip-components=1
```

The project lives in the `python/` subdirectory of the repository.

### 3. Apply the QNX patches

2 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/python3-pyarrow < ports/python3-pyarrow/patches/0001-qnx-compiler-driver-is-gnu.patch
patch -p1 -d src/python3-pyarrow < ports/python3-pyarrow/patches/0002-qnx-no-origin-run-path.patch
```

**[`0001-qnx-compiler-driver-is-gnu.patch`](patches/0001-qnx-compiler-driver-is-gnu.patch)** — QNX: accept the QNX compiler driver as a GNU compiler

> CMake identifies qcc/q++ as "QCC". SetupCxxFlags.cmake knows MSVC, Clang,
> GNU and Intel and stops with "Unknown compiler: QCC" otherwise. The driver
> runs GCC: the GNU branches (warning flags, -fno-semantic-interposition,
> -ftree-vectorize) apply.

Touches: `cpp/cmake_modules/SetupCxxFlags.cmake` · Upstream status: Pending

**[`0002-qnx-no-origin-run-path.patch`](patches/0002-qnx-no-origin-run-path.patch)** — QNX: no $ORIGIN run path in the Python modules

> The extension modules get the run path $ORIGIN so that they find
> libarrow_python next to them in the pyarrow package. The run-time linker of
> QNX does not expand $ORIGIN: the entry does nothing there, and the modules
> would not find the library that way. On QNX no run path is set;
> libarrow_python is found like libarrow, through the library search path
> (the packaging installs it in the library directory).

Touches: `python/CMakeLists.txt` · Upstream status: Inappropriate [QNX specific]

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/python3-pyarrow/python; B=build/$QNX_ARCH/python3-pyarrow; mkdir -p $B
```

```bash
do_patch() {
  rm -rf "$SRCROOT/python/cmake_modules" &&
    ln -s ../cpp/cmake_modules "$SRCROOT/python/cmake_modules" &&
    grep -q QCC "$SRCROOT/python/cmake_modules/SetupCxxFlags.cmake"
}
```

```bash
do_configure() {
  qnx_py_venv "scikit-build-core>=1.0" "cython>=3.1" "numpy>=2.0" "setuptools_scm[toml]>=8" packaging || return 1
  [ -f "$STAGE$PREFIX/lib/python$QNX_PYV/site-packages/numpy/_core/include/numpy/arrayobject.h" ] || { echo "target numpy headers missing"; return 1; }
  [ -f "$STAGE$PREFIX/lib/cmake/Arrow/ArrowConfig.cmake" ] || { echo "no staged Arrow C++: build the arrow component first"; return 1; }
}
```

```bash
do_build() {
  printf "version = '%s'\n__version__ = '%s'\n" "$VERSION" "$VERSION" > "$S/pyarrow/_generated_version.py" || return 1
  SETUPTOOLS_SCM_PRETEND_VERSION="$VERSION" SETUPTOOLS_SCM_PRETEND_VERSION_FOR_PYARROW="$VERSION" \
  qnx_py_wheel --skip-dependency-check -Cbuild-dir="$B/build" \
    -Ccmake.define.CMAKE_TOOLCHAIN_FILE="$TOOLCHAIN_DIR/qnx-$QNX_ARCH.cmake" \
    -Ccmake.define.Python3_INCLUDE_DIR="$STAGE$PREFIX/include/python$QNX_PYV" \
    -Ccmake.define.Python_INCLUDE_DIR="$STAGE$PREFIX/include/python$QNX_PYV" \
    -Ccmake.define.Python3_NumPy_INCLUDE_DIR="$STAGE$PREFIX/lib/python$QNX_PYV/site-packages/numpy/_core/include" \
    -Ccmake.define.Python3_SOABI=cpython-${QNX_PYV/./} \
    -Ccmake.define.Python_SOABI=cpython-${QNX_PYV/./} \
    -Ccmake.define.CMAKE_BUILD_TYPE=Release \
    -Ccmake.define.ARROW_USE_CCACHE=OFF \
    -Ccmake.define.PYARROW_BUNDLE_ARROW_CPP=OFF
}
```

```bash
do_install() {
  qnx_py_install || return 1
  local pa="$STAGE$PREFIX/lib/python$QNX_PYV/site-packages/pyarrow" lib="$STAGE$PREFIX/lib" l full so
  ls "$pa"/lib.cpython-*.so >/dev/null || return 1
  mkdir -p "$lib"
  for l in libarrow_python libarrow_python_parquet_encryption; do
    full=$(cd "$pa" && ls $l.so.*.*.* 2>/dev/null | head -1)
    [ -n "$full" ] || { echo "no $l.so.<version> in the wheel"; return 1; }
    so=${full%.*.*}
    rm -f "$lib/$full" "$lib/$so" "$lib/$l.so"
    mv "$pa/$full" "$lib/$full" && chmod 755 "$lib/$full" || return 1
    rm -f "$pa/$so" "$pa/$l.so"
    ln -s "$full" "$lib/$so" && ln -s "$so" "$lib/$l.so" || return 1
  done
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- pyarrow: the Python library of Apache Arrow -- arrays, tables and record batches with zero-copy NumPy views, the IPC and Feather formats, compute functions, CSV and JSON readers, Parquet files (pyarrow.parquet, with encryption), datasets and the Acero engine. pandas, polars-style tools and DuckDB exchange data through it. Built from the Arrow release tarball (python/), the same one the arrow component is built from, against that component's libraries: the integrations follow what it was built with (no S3, GCS, Azure, HDFS, Flight, Gandiva, ORC, Substrait, CUDA). The Cython modules are compiled for the QNX target by scikit-build-core; Cython runs on the build machine, in the build venv.
- In the Arrow repository python/cmake_modules is a symbolic link to cpp/cmake_modules; the release tarball has a copy of the directory instead, which patches/0001 does not reach. The link is put back, so that there is one, patched, set of CMake modules.
- libcst (a build requirement) only fills in the docstrings of the type stubs, which this release does not install: it is left out, and the wheel is built with --skip-dependency-check.
- The version comes from setuptools_scm, which asks Git; a release tarball has none, so it is given. CMake is pointed at the QNX toolchain, the target's Python headers and the target numpy's headers (FindPython would otherwise take the build machine's and name the modules with its SOABI). Arrow C++ is found through its CMake package in the staging tree.
- The wheel has libarrow_python (the C++ part the modules share) inside the pyarrow package, where the modules find it through the run path $ORIGIN. QNX's loader does not expand $ORIGIN (patches/0002): the libraries go to the library directory, next to libarrow, with their version links (a wheel holds copies instead of links).

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH python3-pyarrow`.

### 5. What it installs

631 files under `/usr/local`: 6 shared-library entries.

```
/usr/local/lib/libarrow_python.so
/usr/local/lib/libarrow_python.so.2700
/usr/local/lib/libarrow_python.so.2700.0.0
/usr/local/lib/libarrow_python_parquet_encryption.so
/usr/local/lib/libarrow_python_parquet_encryption.so.2700
/usr/local/lib/libarrow_python_parquet_encryption.so.2700.0.0
```

The complete list is `stage/<arch>/.manifest/python3-pyarrow` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa python3-pyarrow
ls dists/8.0/*/ | grep '^python3-pyarrow-'
```

This writes `python3-pyarrow-<ver>-r0.tar.gz` (run time) and `python3-pyarrow-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add python3-pyarrow
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/python3-pyarrow-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/python3-pyarrow-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_python3_pyarrow`](../../tests/src/) links python3-pyarrow the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-python3-pyarrow`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-p`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-python3-pyarrow
/usr/local/bin/qnx-port-tests/test_python3_pyarrow
```

```
== python3-pyarrow ==
  ok   ...
PASS python3-pyarrow
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_python3_pyarrow` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_python3_pyarrow`](../../tests/src/) -- a program linked against python3-pyarrow the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - pyarrow 27.0.0
   - the Arrow C++ library is 27.0.0 too
   - the installed distribution says 27.0.0
   - an int64 array with a null
   - element access and validity
   - a string array: its data buffer holds 'abb'
   - cast to float32
   - an integer that does not fit in 64 bits is refused
   - a cast that would overflow int8: ArrowInvalid
   - name
   - a chunked array of two chunks, combined
   - record batches and back
   - descending
   - NumPy int32 -> Arrow -> NumPy
   - to_numpy is a zero-copy view of the Arrow buffer
   - an array with nulls has no zero-copy view: ArrowInvalid
   - with a copy the null becomes NaN
   - a tensor from a 2 x 3 NumPy array
   - datetime64[s] becomes timestamp[s]
   - sum 14, mean 2.8, count 5 (the null is skipped)
   - min_max: 1 and 5
   - add and multiply keep the null
   - greater and filter
   - unique; sort_indices puts the null last
   - add_checked reports the int64 overflow
   - ... and 44 more

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-pyarrow 27.0.0-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/python3-pyarrow-27.0.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-pyarrow 27.0.0-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/python3-pyarrow-27.0.0-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **27.0.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add python3-pyarrow=<version>`), sources in `ported/python3-pyarrow/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates python3-pyarrow`; port one with `scripts/port-update python3-pyarrow`.

<details><summary>recipe.sh</summary>

```bash
# pyarrow: the Python library of Apache Arrow -- arrays, tables and record
# batches with zero-copy NumPy views, the IPC and Feather formats, compute
# functions, CSV and JSON readers, Parquet files (pyarrow.parquet, with
# encryption), datasets and the Acero engine. pandas, polars-style tools
# and DuckDB exchange data through it.
# Built from the Arrow release tarball (python/), the same one the arrow
# component is built from, against that component's libraries: the
# integrations follow what it was built with (no S3, GCS, Azure, HDFS,
# Flight, Gandiva, ORC, Substrait, CUDA).
# The Cython modules are compiled for the QNX target by scikit-build-core;
# Cython runs on the build machine, in the build venv.
VERSION=27.0.0
TARBALL=https://archive.apache.org/dist/arrow/arrow-27.0.0/apache-arrow-27.0.0.tar.gz
SHA256=ba2fa116c48f99f16566729bdf9f97da38b639916ba1c6988abbb51915f4f33e
SUBDIR=python
DEPS="python3 numpy arrow"
RUNTIME_DEPS="python3 numpy arrow"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
# In the Arrow repository python/cmake_modules is a symbolic link to
# cpp/cmake_modules; the release tarball has a copy of the directory instead,
# which patches/0001 does not reach. The link is put back, so that there is
# one, patched, set of CMake modules.
do_patch() {
  rm -rf "$SRCROOT/python/cmake_modules" &&
    ln -s ../cpp/cmake_modules "$SRCROOT/python/cmake_modules" &&
    grep -q QCC "$SRCROOT/python/cmake_modules/SetupCxxFlags.cmake"
}
# libcst (a build requirement) only fills in the docstrings of the type
# stubs, which this release does not install: it is left out, and the wheel
# is built with --skip-dependency-check.
do_configure() {
  qnx_py_venv "scikit-build-core>=1.0" "cython>=3.1" "numpy>=2.0" "setuptools_scm[toml]>=8" packaging || return 1
  [ -f "$STAGE$PREFIX/lib/python$QNX_PYV/site-packages/numpy/_core/include/numpy/arrayobject.h" ] || { echo "target numpy headers missing"; return 1; }
  [ -f "$STAGE$PREFIX/lib/cmake/Arrow/ArrowConfig.cmake" ] || { echo "no staged Arrow C++: build the arrow component first"; return 1; }
}
# The version comes from setuptools_scm, which asks Git; a release tarball
# has none, so it is given. CMake is pointed at the QNX toolchain, the
# target's Python headers and the target numpy's headers (FindPython would
# otherwise take the build machine's and name the modules with its SOABI).
# Arrow C++ is found through its CMake package in the staging tree.
do_build() {
  printf "version = '%s'\n__version__ = '%s'\n" "$VERSION" "$VERSION" > "$S/pyarrow/_generated_version.py" || return 1
  SETUPTOOLS_SCM_PRETEND_VERSION="$VERSION" SETUPTOOLS_SCM_PRETEND_VERSION_FOR_PYARROW="$VERSION" \
  qnx_py_wheel --skip-dependency-check -Cbuild-dir="$B/build" \
    -Ccmake.define.CMAKE_TOOLCHAIN_FILE="$TOOLCHAIN_DIR/qnx-$QNX_ARCH.cmake" \
    -Ccmake.define.Python3_INCLUDE_DIR="$STAGE$PREFIX/include/python$QNX_PYV" \
    -Ccmake.define.Python_INCLUDE_DIR="$STAGE$PREFIX/include/python$QNX_PYV" \
    -Ccmake.define.Python3_NumPy_INCLUDE_DIR="$STAGE$PREFIX/lib/python$QNX_PYV/site-packages/numpy/_core/include" \
    -Ccmake.define.Python3_SOABI=cpython-${QNX_PYV/./} \
    -Ccmake.define.Python_SOABI=cpython-${QNX_PYV/./} \
    -Ccmake.define.CMAKE_BUILD_TYPE=Release \
    -Ccmake.define.ARROW_USE_CCACHE=OFF \
    -Ccmake.define.PYARROW_BUNDLE_ARROW_CPP=OFF
}
# The wheel has libarrow_python (the C++ part the modules share) inside the
# pyarrow package, where the modules find it through the run path $ORIGIN.
# QNX's loader does not expand $ORIGIN (patches/0002): the libraries go to
# the library directory, next to libarrow, with their version links (a
# wheel holds copies instead of links).
do_install() {
  qnx_py_install || return 1
  local pa="$STAGE$PREFIX/lib/python$QNX_PYV/site-packages/pyarrow" lib="$STAGE$PREFIX/lib" l full so
  ls "$pa"/lib.cpython-*.so >/dev/null || return 1
  mkdir -p "$lib"
  for l in libarrow_python libarrow_python_parquet_encryption; do
    full=$(cd "$pa" && ls $l.so.*.*.* 2>/dev/null | head -1)
    [ -n "$full" ] || { echo "no $l.so.<version> in the wheel"; return 1; }
    so=${full%.*.*}
    rm -f "$lib/$full" "$lib/$so" "$lib/$l.so"
    mv "$pa/$full" "$lib/$full" && chmod 755 "$lib/$full" || return 1
    rm -f "$pa/$so" "$pa/$l.so"
    ln -s "$full" "$lib/$so" && ln -s "$so" "$lib/$l.so" || return 1
  done
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
