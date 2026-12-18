# python3-h5py 3.16.0

> Pythonic interface to the HDF5 binary data format (on the system libhdf5)

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://files.pythonhosted.org/packages/db/33/acd0ce6863b6c0d7735007df01815403f5589a21ff8c2e1ee2587a38f548/h5py-3.16.0.tar.gz |
| SHA-256 | `a0dbaad796840ccaa67a4c144a0d0c8080073c34c76d5a6941d6818678ef2738` |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | [`python3`](../python3/) [`hdf5`](../hdf5/) [`numpy`](../numpy/) |
| Run-time dependencies | [`hdf5`](../hdf5/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_python3_h5py`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `python3-h5py`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`python3-h5py`](https://openqnx.github.io/oss/package/x86_64/python3-h5py.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/python3-h5py.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add python3-h5py` (dependencies come along); one version: `apk add python3-h5py=<version>` | `apk del python3-h5py` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install python3-h5py` (dependencies first) | `oss-get remove python3-h5py` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-python3-h5py && /usr/local/bin/qnx-port-tests/test_python3_h5py    # its on-target test, from tests-8.0.6-<arch>-p
apk del python3-h5py qnx-test-python3-h5py
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/python3-h5py.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/python3-h5py.list
rm var/lib/manual/python3-h5py.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild python3-h5py` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (19 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild python3 hdf5 numpy
```

<details><summary>Full build chain (19)</summary>

[`bzip2`](../bzip2/) [`expat`](../expat/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`hdf5`](../hdf5/) [`libaec`](../libaec/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libunistring`](../libunistring/) [`ncurses`](../ncurses/) [`numpy`](../numpy/) [`openblas`](../openblas/) [`openssl`](../openssl/) [`python3`](../python3/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
URL=https://files.pythonhosted.org/packages/db/33/acd0ce6863b6c0d7735007df01815403f5589a21ff8c2e1ee2587a38f548/h5py-3.16.0.tar.gz
mkdir -p dist src/python3-h5py
curl -fL -o dist/$(basename $URL) $URL
echo "a0dbaad796840ccaa67a4c144a0d0c8080073c34c76d5a6941d6818678ef2738  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/python3-h5py --strip-components=1
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/python3-h5py; B=build/$QNX_ARCH/python3-h5py; mkdir -p $B
```

```bash
do_configure() {
  qnx_py_venv "setuptools>=77.0.1" "Cython>=3.0.0,<4" "numpy==$(_np_version)" "packaging>=23.0" "pkgconfig>=1.5.5" || return 1
  [ -d "$STAGE$PREFIX/lib/python$QNX_PYV/site-packages/numpy/_core/include" ] || { echo "staged numpy headers missing"; return 1; }
}
```

```bash
do_build() {
  local np="$STAGE$PREFIX/lib/python$QNX_PYV/site-packages/numpy/_core/include"
  rm -rf "$S/build"
  HDF5_INCLUDEDIR="$STAGE$PREFIX/include" HDF5_VERSION="$(_hdf5_version)" H5PY_ROS3=0 H5PY_DIRECT_VFD=0 \
  CFLAGS="-O2 -D_QNX_SOURCE -I$np -I$STAGE$PREFIX/include/python$QNX_PYV" \
  LDFLAGS="-L$STAGE$PREFIX/lib" qnx_py_wheel
}
```

```bash
do_install() {
  local f
  qnx_py_install || return 1
  for f in "$STAGE$PREFIX/lib/python$QNX_PYV/site-packages/h5py"/*.so; do
    ! ${QNX_HOST}/usr/bin/nto${QNX_CPU}-readelf -d "$f" | grep -q 'R.*PATH' || { echo "RPATH in $f"; return 1; }
  done
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- h5py: the Pythonic interface to HDF5 -- File, Group and Dataset objects with NumPy slicing, attributes, chunking, compression filters (gzip, lzf, szip through the library, shuffle, fletcher32), resizable and virtual datasets, soft/external links, references, string and compound types, and the low-level h5py.h5* API. Built on ports/hdf5 (libhdf5, libhdf5_hl) and numpy. Cython modules compiled as a setuptools C extension, cross compiled like netifaces (scripts/lib/pywheel.sh): - setup.py would load libhdf5 to ask its version and whether it has the ROS3 and direct VFDs: a QNX library cannot be loaded here, so the answers are given (HDF5_VERSION from ports/hdf5; ROS3 and the direct VFD are not built there). - HDF5_INCLUDEDIR only, with the library directory in LDFLAGS: setup.py makes every library directory it is given an RPATH too, which would put this build machine's staging path into the modules. - numpy's C headers are the target's staged ones, ahead of the build machine's numpy that Cython and setup.py import (the same release as ports/numpy).
- The modules link libhdf5 and libhdf5_hl; numpy is imported.
- No RPATH into the build machine's directories.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH python3-h5py`.

### 5. What it installs

100 files under `/usr/local`.

The complete list is `stage/<arch>/.manifest/python3-h5py` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa python3-h5py
ls dists/8.0/*/ | grep '^python3-h5py-'
```

This writes `python3-h5py-<ver>-r0.tar.gz` (run time) and `python3-h5py-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add python3-h5py
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/python3-h5py-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/python3-h5py-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_python3_h5py`](../../tests/src/) links python3-h5py the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-python3-h5py`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-p`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-python3-h5py
/usr/local/bin/qnx-port-tests/test_python3_h5py
```

```
== python3-h5py ==
  ok   ...
PASS python3-h5py
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_python3_h5py` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_python3_h5py`](../../tests/src/) -- a program linked against python3-h5py the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - deflate, lzf (32000, h5py's own) and shuffle filters are available
   - the file starts with the HDF5 signature
   - sensors
   - int64 dataset: shape, sum 499500, indexing
   - float64 2-D slicing with a step
   - attributes (a UTF-8 string)
   - fill value and a partial write
   - a file opened 'r' refuses writes
   - fixed-length byte strings
   - a compound type with an array field
   - float16 (the largest half value 65504)
   - complex and boolean
   - gzip + shuffle + fletcher32 dataset properties
   - compressed datasets read back exactly
   - compression made them smaller (gzip …, lzf …, raw … bytes)
   - a resizable dataset grown 5 times
   - a hard link is the same object
   - a soft link
   - an external link into another file
   - a dangling soft link resolves to nothing

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-h5py 3.16.0-r0 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/python3-h5py-3.16.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-h5py 3.16.0-r0 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/python3-h5py-3.16.0-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **3.16.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add python3-h5py=<version>`), sources in `ported/python3-h5py/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates python3-h5py`; port one with `scripts/port-update python3-h5py`.

<details><summary>recipe.sh</summary>

```bash
# h5py: the Pythonic interface to HDF5 -- File, Group and Dataset objects
# with NumPy slicing, attributes, chunking, compression filters (gzip,
# lzf, szip through the library, shuffle, fletcher32), resizable and
# virtual datasets, soft/external links, references, string and compound
# types, and the low-level h5py.h5* API. Built on ports/hdf5 (libhdf5,
# libhdf5_hl) and numpy.
# Cython modules compiled as a setuptools C extension, cross compiled like
# netifaces (scripts/lib/pywheel.sh):
# - setup.py would load libhdf5 to ask its version and whether it has the
#   ROS3 and direct VFDs: a QNX library cannot be loaded here, so the
#   answers are given (HDF5_VERSION from ports/hdf5; ROS3 and the direct
#   VFD are not built there).
# - HDF5_INCLUDEDIR only, with the library directory in LDFLAGS: setup.py
#   makes every library directory it is given an RPATH too, which would
#   put this build machine's staging path into the modules.
# - numpy's C headers are the target's staged ones, ahead of the build
#   machine's numpy that Cython and setup.py import (the same release as
#   ports/numpy).
VERSION=3.16.0
TARBALL=https://files.pythonhosted.org/packages/db/33/acd0ce6863b6c0d7735007df01815403f5589a21ff8c2e1ee2587a38f548/h5py-3.16.0.tar.gz
SHA256=a0dbaad796840ccaa67a4c144a0d0c8080073c34c76d5a6941d6818678ef2738
DEPS="python3 hdf5 numpy"
# The modules link libhdf5 and libhdf5_hl; numpy is imported.
RUNTIME_DEPS="python3 hdf5 numpy"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
_np_version() { sed -n 's/^VERSION=\([^;]*\).*/\1/p' "$WS/ports/numpy/recipe.sh"; }
_hdf5_version() { sed -n 's/^VERSION=\([^;]*\).*/\1/p' "$WS/ports/hdf5/recipe.sh"; }
do_fetch() { qnx_py_fetch_sdist; }
do_configure() {
  qnx_py_venv "setuptools>=77.0.1" "Cython>=3.0.0,<4" "numpy==$(_np_version)" "packaging>=23.0" "pkgconfig>=1.5.5" || return 1
  [ -d "$STAGE$PREFIX/lib/python$QNX_PYV/site-packages/numpy/_core/include" ] || { echo "staged numpy headers missing"; return 1; }
}
do_build() {
  local np="$STAGE$PREFIX/lib/python$QNX_PYV/site-packages/numpy/_core/include"
  rm -rf "$S/build"
  HDF5_INCLUDEDIR="$STAGE$PREFIX/include" HDF5_VERSION="$(_hdf5_version)" H5PY_ROS3=0 H5PY_DIRECT_VFD=0 \
  CFLAGS="-O2 -D_QNX_SOURCE -I$np -I$STAGE$PREFIX/include/python$QNX_PYV" \
  LDFLAGS="-L$STAGE$PREFIX/lib" qnx_py_wheel
}
# No RPATH into the build machine's directories.
do_install() {
  local f
  qnx_py_install || return 1
  for f in "$STAGE$PREFIX/lib/python$QNX_PYV/site-packages/h5py"/*.so; do
    ! ${QNX_HOST}/usr/bin/nto${QNX_CPU}-readelf -d "$f" | grep -q 'R.*PATH' || { echo "RPATH in $f"; return 1; }
  done
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
