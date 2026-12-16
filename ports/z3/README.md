# z3 5.5.0

> SMT solver (theorem prover) library and command-line tool

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://github.com/Z3Prover/z3.git (tag `z3-5.5.0`) |
| Build system | CMake |
| QNX patches | 2 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_z3`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `z3` (programs, shared libraries, run-time data) and `z3-dev` (headers, pkg-config/CMake files, static libraries; needs `z3`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`z3`](https://openqnx.github.io/oss/package/x86_64/z3.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/z3.html)) · [`z3-dev`](https://openqnx.github.io/oss/package/x86_64/z3-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/z3-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add z3` (dependencies come along); one version: `apk add z3=<version>` | `apk del z3` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install z3` (dependencies first) | `oss-get remove z3` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`z3-dev` the same way, by its own name (`apk add z3-dev`, `oss-get install z3-dev`, by hand with its own file and list `z3-dev.list`); remove it before `z3`, which it needs.

```sh
# on the QNX target, as root
apk add z3 z3-dev
apk add qnx-test-z3 && /usr/local/bin/qnx-port-tests/test_z3    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del z3 z3-dev qnx-test-z3
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/z3.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/z3.list
rm var/lib/manual/z3.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild z3` performs exactly the same steps (2–5) in one command.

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
git clone --depth 1 -b z3-5.5.0 --recurse-submodules --shallow-submodules \
    https://github.com/Z3Prover/z3.git src/z3
```

### 3. Apply the QNX patches

2 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/z3 < ports/z3/patches/0001-python-soname-on-qnx.patch
patch -p1 -d src/z3 < ports/z3/patches/0002-qcc-sse-fpmath.patch
```

**[`0001-python-soname-on-qnx.patch`](patches/0001-python-soname-on-qnx.patch)** — Load libz3 by its soname on QNX, as on Linux.

> The generated z3core.py loads libz3 with ctypes. Only on Linux (and only
> when CMake passes --z3py-soversion, which it does for Linux alone) does it
> look for the versioned name libz3.so.<major>.<minor>, the library's
> DT_SONAME; everywhere else it looks for plain libz3.so. On QNX libz3.so is
> the development link: the package split puts it in z3-dev, so an
> installation with only the run-time package (libz3.so.5.5) could not
> import z3. QNX is an ELF platform with the same soname scheme, so it now
> takes the Linux path: the bindings ask for libz3.so.5.5 first, then
> libz3.so (a build directory), and CMake passes the soversion for QNX too.

Touches: `scripts/update_api.py`, `src/api/python/CMakeLists.txt` · Upstream status: QNX-specific

**[`0002-qcc-sse-fpmath.patch`](patches/0002-qcc-sse-fpmath.patch)** — Treat QCC as GCC in the x86 SSE FP math check.

> The FP math block of the top-level CMakeLists.txt knows the GNU, Clang,
> Intel and MSVC compiler IDs and stops with "Unknown compiler QCC" for any
> other on x86_64 / i686. QNX's qcc/q++ (compiler ID QCC) drive GCC, which
> takes the same "-mfpmath=sse -msse -msse2" as GNU; CHECK_CXX_COMPILER_FLAG
> still decides whether they are used. aarch64 never enters this block.

Touches: `CMakeLists.txt` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/z3 -B build/$QNX_ARCH/z3 -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DBUILD_SHARED_LIBS=ON \
      -DZ3_BUILD_EXECUTABLE=ON \
      # \
      the \
      bindings \
      are \
      python3-z3-solver, \
      from \
      this \
      same \
      tree \
      -DZ3_BUILD_PYTHON_BINDINGS=OFF \
      -DZ3_BUILD_DOTNET_BINDINGS=OFF \
      -DZ3_BUILD_JAVA_BINDINGS=OFF \
      -DZ3_BUILD_TEST_EXECUTABLES=OFF \
      -DZ3_ENABLE_EXAMPLE_TARGETS=OFF \
      -DZ3_BUILD_DOCUMENTATION=OFF \
      # \
      a \
      release \
      tarball/shallow \
      clone: \
      no \
      git \
      hash \
      or \
      describe \
      output \
      to \
      embed \
      -DZ3_INCLUDE_GIT_HASH=OFF \
      -DZ3_INCLUDE_GIT_DESCRIBE=OFF \
      -DZ3_USE_LIB_GMP=OFF \
      # \
      z3 \
      runs \
      Python \
      at \
      build \
      time \
      (header \
      generators): \
      the \
      host \
      one, \
      not \
      the \
      # \
      target \
      python3 \
      that \
      FindPython3 \
      would \
      pick \
      from \
      the \
      stage \
      -DPython3_EXECUTABLE=/usr/bin/python3
cmake --build build/$QNX_ARCH/z3 -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/z3
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- z3: the Z3 theorem prover (SMT solver) from Microsoft Research -- libz3 with its C and C++ APIs (z3.h, z3++.h) and the z3 command-line solver (SMT-LIB 2, DIMACS, ...). Its Python API is python3-z3-solver, a component of its own, so that this one does not depend on python3. Pure C++17 with its own multi-precision arithmetic (no GMP) and std::thread timers: nothing QNX-specific in the library. Its build generates sources with the build machine's Python 3 (scripts/*.py), found on PATH.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH z3`.

### 5. What it installs

23 files under `/usr/local`: 3 shared-library entries, 1 programs, 14 headers.

```
/usr/local/lib/libz3.so
/usr/local/lib/libz3.so.5.5
/usr/local/lib/libz3.so.5.5.0.0
/usr/local/bin/z3
```

The complete list is `stage/<arch>/.manifest/z3` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa z3
ls dists/8.0/*/ | grep '^z3-'
```

This writes `z3-<ver>-r0.tar.gz` (run time) and `z3-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add z3
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/z3-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/z3-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_z3`](../../tests/src/) links z3 the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-z3`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-z3
/usr/local/bin/qnx-port-tests/test_z3
```

```
== z3 ==
  ok   ...
PASS z3
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_z3` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_z3`](../../tests/src/) -- a program linked against z3 the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - library version 5.5
   - x + y = 10, x - y = 2 is satisfiable
   - its model is x = 6, y = 4
   - x > 0 and x < 0 is unsatisfiable
   - push: x > 5 and x < 3 is unsatisfiable
   - pop: x > 5 alone is satisfiable again
   - 8-bit bit-vectors: 0xff + 1 wraps to 0
   - 8-bit 3v = 1 has the modular inverse v = 171
   - maximum of 2x + y with x + y <= 4, x <= 3 is 7
   - at x = 3, y = 1
   - SMT-LIB 2 script: a*a = 49, a > 0 -> sat, a = 7
   - a malformed SMT-LIB 2 string throws z3::exception

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | z3 5.5.0-r0 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/z3-5.5.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | z3 5.5.0-r0 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/z3-5.5.0-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **5.5.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add z3=<version>`), sources in `ported/z3/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates z3`; port one with `scripts/port-update z3`.

<details><summary>recipe.sh</summary>

```bash
# z3: the Z3 theorem prover (SMT solver) from Microsoft Research -- libz3
# with its C and C++ APIs (z3.h, z3++.h) and the z3 command-line solver
# (SMT-LIB 2, DIMACS, ...). Its Python API is python3-z3-solver, a
# component of its own, so that this one does not depend on python3.
# Pure C++17 with its own multi-precision arithmetic (no GMP) and std::thread
# timers: nothing QNX-specific in the library. Its build generates sources
# with the build machine's Python 3 (scripts/*.py), found on PATH.
VERSION=5.5.0; GIT=https://github.com/Z3Prover/z3.git; REF=z3-5.5.0
DEPS=""
BUILDSYS=cmake
CMAKE_ARGS_EXTRA=(
  -DBUILD_SHARED_LIBS=ON
  -DZ3_BUILD_EXECUTABLE=ON
  # the bindings are python3-z3-solver, from this same tree
  -DZ3_BUILD_PYTHON_BINDINGS=OFF -DZ3_BUILD_DOTNET_BINDINGS=OFF -DZ3_BUILD_JAVA_BINDINGS=OFF
  -DZ3_BUILD_TEST_EXECUTABLES=OFF -DZ3_ENABLE_EXAMPLE_TARGETS=OFF -DZ3_BUILD_DOCUMENTATION=OFF
  # a release tarball/shallow clone: no git hash or describe output to embed
  -DZ3_INCLUDE_GIT_HASH=OFF -DZ3_INCLUDE_GIT_DESCRIBE=OFF
  -DZ3_USE_LIB_GMP=OFF
  # z3 runs Python at build time (header generators): the host one, not the
  # target python3 that FindPython3 would pick from the stage
  -DPython3_EXECUTABLE=/usr/bin/python3
)
# libz3.so.5.5 (SOVERSION is <major>.<minor> of 5.5.0.0).
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
