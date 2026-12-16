# libxml2 2.15.4

> XML parser and toolkit library in C

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://gitlab.gnome.org/GNOME/libxml2.git (tag `v2.15.4`) |
| Build system | CMake |
| QNX patches | 1 |
| Build dependencies | [`zlib`](../zlib/) [`python3`](../python3/) |
| Run-time dependencies | [`zlib`](../zlib/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_libxml2`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `libxml2` (programs, shared libraries, run-time data) and `libxml2-dev` (headers, pkg-config/CMake files, static libraries; needs `libxml2`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`libxml2`](https://openqnx.github.io/oss/package/x86_64/libxml2.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libxml2.html)) · [`libxml2-dev`](https://openqnx.github.io/oss/package/x86_64/libxml2-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libxml2-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add libxml2` (dependencies come along); one version: `apk add libxml2=<version>` | `apk del libxml2` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install libxml2` (dependencies first) | `oss-get remove libxml2` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`libxml2-dev` the same way, by its own name (`apk add libxml2-dev`, `oss-get install libxml2-dev`, by hand with its own file and list `libxml2-dev.list`); remove it before `libxml2`, which it needs.

```sh
# on the QNX target, as root
apk add libxml2 libxml2-dev
apk add qnx-test-libxml2 && /usr/local/bin/qnx-port-tests/test_libxml2    # its on-target test, from tests-8.0.6-<arch>-l
apk del libxml2 libxml2-dev qnx-test-libxml2
```

By hand (B-2), from the release `packages-8.0.6-<arch>-l`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-l/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/libxml2.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/libxml2.list
rm var/lib/manual/libxml2.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild libxml2` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (15 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild zlib python3
```

<details><summary>Full build chain (15)</summary>

[`bzip2`](../bzip2/) [`expat`](../expat/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libunistring`](../libunistring/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`python3`](../python3/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b v2.15.4 --recurse-submodules --shallow-submodules \
    https://gitlab.gnome.org/GNOME/libxml2.git src/libxml2
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/libxml2 < ports/libxml2/patches/0001-python-module-not-libpython.patch
```

**[`0001-python-module-not-libpython.patch`](patches/0001-python-module-not-libpython.patch)** — Python bindings: keep the module's plain libxml2mod.so name when cross-compiling

> Upstream (2.15) builds the module with Python3_add_library(MODULE
> WITH_SOABI): no libpython NEEDED and no version suffix any more (what this
> patch did before 2.15), but the SOABI suffix comes from the build host's
> interpreter (cpython-314-x86_64-linux-gnu), which QNX's python does not
> import. A cross build keeps the plain .so suffix.

Touches: `CMakeLists.txt` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/libxml2 -B build/$QNX_ARCH/libxml2 -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DBUILD_SHARED_LIBS=ON \
      -DLIBXML2_WITH_PYTHON=ON \
      -DLIBXML2_WITH_SCHEMATRON=ON \
      -DLIBXML2_WITH_TESTS=OFF \
      -DLIBXML2_WITH_PROGRAMS=OFF \
      -DLIBXML2_WITH_ICONV=OFF \
      -DLIBXML2_WITH_ZLIB=ON \
      -DCMAKE_POSITION_INDEPENDENT_CODE=ON
cmake --build build/$QNX_ARCH/libxml2 -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/libxml2
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- Since 2.15 Schematron is off by default (LIBXML2_WITH_SCHEMATRON OFF in CMakeLists.txt): the 2.13 package had it, and schematron.h is still installed.
- Python bindings (libxml2.py + libxml2mod.so) for the target's python3, which itstool imports. The generator runs on the build host's Python of the same version; headers and library come from staging. They install into site-packages; the module links no libpython, so libxml2 itself does not depend on python3. In 2.15 the module's C wrappers are generated from Doxygen XML: the build host needs doxygen. CMake looks for Python3 (not Python) in 2.15; patches/0001 keeps the plain libxml2mod.so name. LZMA support is gone upstream (2.15), so xz is no longer a dependency.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH libxml2`.

### 5. What it installs

58 files under `/usr/local`: 3 shared-library entries, 1 programs, 46 headers.

```
/usr/local/lib/libxml2.so
/usr/local/lib/libxml2.so.16
/usr/local/lib/libxml2.so.16.1.4
/usr/local/bin/xml2-config
```

The complete list is `stage/<arch>/.manifest/libxml2` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa libxml2
ls dists/8.0/*/ | grep '^libxml2-'
```

This writes `libxml2-<ver>-r0.tar.gz` (run time) and `libxml2-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add libxml2
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/libxml2-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/libxml2-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_libxml2`](../../tests/src/) links libxml2 the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-libxml2`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-l`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-libxml2
/usr/local/bin/qnx-port-tests/test_libxml2
```

```
== libxml2 ==
  ok   ...
PASS libxml2
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_libxml2` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_libxml2`](../../tests/src/) -- a program linked against libxml2 the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - xmlReadMemory
   - XPath found both <p>
   - attribute read
   - xmlDocDumpMemory
   - mismatched tags are rejected

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64 virt (mkqnximage image + SDP runtime libraries) | bundle | – | ✅ PASS | 2026-10-30 | – |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | libxml2 2.13.5-r0 | ✅ PASS | 2026-10-31 | [log](../../tests/logs/aarch64le/libxml2-2.13.5-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | libxml2 2.13.5-r1 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/libxml2-2.13.5-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libxml2 2.13.5-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/aarch64le/libxml2-2.13.5-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libxml2 2.13.5-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/aarch64le/libxml2-2.13.5-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libxml2 2.15.4-r0 | ✅ PASS | 2026-12-08 | [log](../../tests/logs/8.0.6/aarch64le/libxml2-2.15.4-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libxml2 2.15.4-r1 | ✅ PASS | 2026-12-11 | [log](../../tests/logs/8.0.6/aarch64le/libxml2-2.15.4-r1.log) |
| x86_64 | QEMU x86_64 (mkqnximage image + SDP runtime libraries) | bundle | – | ✅ PASS | 2026-10-30 | – |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | libxml2 2.13.5-r0 | ✅ PASS | 2026-10-31 | [log](../../tests/logs/x86_64/libxml2-2.13.5-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | libxml2 2.13.5-r1 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/libxml2-2.13.5-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libxml2 2.13.5-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/libxml2-2.13.5-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libxml2 2.13.5-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/libxml2-2.13.5-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libxml2 2.15.4-r0 | ✅ PASS | 2026-12-08 | [log](../../tests/logs/8.0.6/x86_64/libxml2-2.15.4-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libxml2 2.15.4-r1 | ✅ PASS | 2026-12-11 | [log](../../tests/logs/8.0.6/x86_64/libxml2-2.15.4-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **2.15.4**. Kept from earlier: `2.13.5` ([recipe and patches](versions/2.13.5/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add libxml2=<version>`), sources in `ported/libxml2/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates libxml2`; port one with `scripts/port-update libxml2`.

<details><summary>recipe.sh</summary>

```bash
VERSION=2.15.4; GIT=https://gitlab.gnome.org/GNOME/libxml2.git; REF=v2.15.4
DEPS="zlib python3"
# Since 2.15 Schematron is off by default (LIBXML2_WITH_SCHEMATRON OFF in
# CMakeLists.txt): the 2.13 package had it, and schematron.h is still installed.
CMAKE_ARGS_EXTRA=( -DBUILD_SHARED_LIBS=ON -DLIBXML2_WITH_PYTHON=ON -DLIBXML2_WITH_SCHEMATRON=ON
                   -DLIBXML2_WITH_TESTS=OFF -DLIBXML2_WITH_PROGRAMS=OFF
                   -DLIBXML2_WITH_ICONV=OFF -DLIBXML2_WITH_ZLIB=ON
                   -DCMAKE_POSITION_INDEPENDENT_CODE=ON )
# Python bindings (libxml2.py + libxml2mod.so) for the target's python3, which
# itstool imports. The generator runs on the build host's Python of the same
# version; headers and library come from staging. They install into
# site-packages; the module links no libpython, so libxml2 itself does not
# depend on python3. In 2.15 the module's C wrappers are generated from
# Doxygen XML: the build host needs doxygen. CMake looks for Python3 (not
# Python) in 2.15; patches/0001 keeps the plain libxml2mod.so name.
# LZMA support is gone upstream (2.15), so xz is no longer a dependency.
_pv=3.14
CMAKE_ARGS_EXTRA+=( -DPython3_EXECUTABLE="$WS/hosttools/bin/python$_pv"
                    -DPython3_INCLUDE_DIR="$STAGE$PREFIX/include/python$_pv"
                    -DPython3_LIBRARY="$STAGE$PREFIX/lib/libpython$_pv.so"
                    -DLIBXML2_PYTHON_INSTALL_DIR="$PREFIX/lib/python$_pv/site-packages" )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
