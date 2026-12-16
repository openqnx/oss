# lief 1.0.0

> Library to parse, modify and rebuild ELF, PE and Mach-O executables

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://github.com/lief-project/LIEF.git (tag `1.0.0`) |
| Build system | CMake |
| QNX patches | 1 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_lief`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `lief` (programs, shared libraries, run-time data) and `lief-dev` (headers, pkg-config/CMake files, static libraries; needs `lief`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`lief`](https://openqnx.github.io/oss/package/x86_64/lief.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/lief.html)) · [`lief-dev`](https://openqnx.github.io/oss/package/x86_64/lief-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/lief-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add lief` (dependencies come along); one version: `apk add lief=<version>` | `apk del lief` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install lief` (dependencies first) | `oss-get remove lief` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`lief-dev` the same way, by its own name (`apk add lief-dev`, `oss-get install lief-dev`, by hand with its own file and list `lief-dev.list`); remove it before `lief`, which it needs.

```sh
# on the QNX target, as root
apk add lief lief-dev
apk add qnx-test-lief && /usr/local/bin/qnx-port-tests/test_lief    # its on-target test, from tests-8.0.6-<arch>-l
apk del lief lief-dev qnx-test-lief
```

By hand (B-2), from the release `packages-8.0.6-<arch>-l`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-l/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/lief.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/lief.list
rm var/lib/manual/lief.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild lief` performs exactly the same steps (2–5) in one command.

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
git clone --depth 1 -b 1.0.0 --recurse-submodules --shallow-submodules \
    https://github.com/lief-project/LIEF.git src/lief
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/lief < ports/lief/patches/0001-qnx-major-minor-macros.patch
```

**[`0001-qnx-major-minor-macros.patch`](patches/0001-qnx-major-minor-macros.patch)** — Do not let QNX's major()/minor() macros expand in version_t.

> QNX's <sys/types.h> defines major(device) and minor(device) as
> function-like macros, as glibc's <sys/sysmacros.h> once did. The
> constructors of runtime::osx::Host::version_t and
> runtime::windows::Host::version_t initialise their members as
> "major(major), minor(minor)", which the preprocessor expands, so
> src/runtime/{osx,windows}/common.cpp (built on every platform) fail with
> "anachronistic old-style base class initializer". Brace initialisation is
> not a macro call; behaviour is unchanged. These headers are installed,
> so applications including LIEF/runtime/*/Host.hpp need it too.

Touches: `include/LIEF/runtime/osx/Host.hpp`, `include/LIEF/runtime/windows/Host.hpp` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/lief -B build/$QNX_ARCH/lief -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DBUILD_SHARED_LIBS=ON \
      # \
      libLIEF.so.1: \
      upstream \
      sets \
      no \
      soname \
      unless \
      asked \
      (LIEF_SO_VERSION); \
      # \
      an \
      unversioned \
      libLIEF.so \
      in \
      DT_NEEDED \
      would \
      put \
      the \
      development \
      link \
      # \
      in \
      the \
      run-time \
      package. \
      Upstream's \
      SOVERSION \
      is \
      the \
      major \
      version \
      only. \
      -DLIEF_SO_VERSION=ON \
      -DLIEF_C_API=ON \
      -DLIEF_PYTHON_API=OFF \
      -DLIEF_RUNTIME=OFF \
      -DLIEF_EXAMPLES=OFF \
      -DLIEF_TESTS=OFF \
      -DLIEF_USE_CCACHE=OFF \
      -DLIEF_LOGGING=ON \
      -DLIEF_LOGGING_DEBUG=OFF \
      # \
      Bundled \
      mbedtls \
      4 \
      / \
      spdlog \
      headers \
      before \
      the \
      staged \
      mbedtls \
      3.6 \
      and \
      # \
      spdlog \
      ones: \
      see \
      files/qcc-isystem.cmake. \
      -DCMAKE_USER_MAKE_RULES_OVERRIDE="$RECIPE_DIR/lief/files/qcc-isystem.cmake"
cmake --build build/$QNX_ARCH/lief -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/lief
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- lief: Library to Instrument Executable Formats -- parse, inspect, modify and rebuild ELF, PE/COFF and Mach-O binaries and Android OAT/DEX/VDEX/ART files, from C++ (LIEF/LIEF.hpp) and C (LIEF/ELF.h ...). Its Python binding is python3-lief, a component of its own. Its third-party code (spdlog, mbedtls 4, nlohmann/json, frozen, utfcpp, tl::expected, tcb::span) is vendored as zip files in the source tree and linked statically into libLIEF.so with --exclude-libs,ALL: nothing of it is exported, so it cannot clash with the spdlog or mbedtls components. The runtime (process inspection) feature stays off: it only exists for Linux, Android, macOS and Windows.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH lief`.

### 5. What it installs

595 files under `/usr/local`: 3 shared-library entries, 587 headers.

```
/usr/local/lib/libLIEF.so
/usr/local/lib/libLIEF.so.1
/usr/local/lib/libLIEF.so.1.0.0
```

The complete list is `stage/<arch>/.manifest/lief` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa lief
ls dists/8.0/*/ | grep '^lief-'
```

This writes `lief-<ver>-r0.tar.gz` (run time) and `lief-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add lief
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/lief-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/lief-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_lief`](../../tests/src/) links lief the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-lief`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-l`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-lief
/usr/local/bin/qnx-port-tests/test_lief
```

```
== lief ==
  ok   ...
PASS lief
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_lief` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_lief`](../../tests/src/) -- a program linked against lief the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - library version 1.0
   - a hand-made ELF is detected as ELF, not PE
   - the hand-made ELF parses
   - header: x86-64, EXEC
   - entry point 0x400078
   - one PT_LOAD segment at 0x400000 covering the file
   - no sections
   - virtual address 0x400078 is file offset 120
   - the code read back by virtual address
   - entry point changed to 0x40007d, written and parsed again
   - 256 bytes of junk are neither ELF nor PE and do not parse
   - its machine is the one it was built for
   - its interpreter is QNX's ldqnx
   - it needs libLIEF.so.1

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | lief 1.0.0-r0 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/lief-1.0.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | lief 1.0.0-r0 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/lief-1.0.0-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.0.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add lief=<version>`), sources in `ported/lief/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates lief`; port one with `scripts/port-update lief`.

<details><summary>recipe.sh</summary>

```bash
# lief: Library to Instrument Executable Formats -- parse, inspect, modify
# and rebuild ELF, PE/COFF and Mach-O binaries and Android OAT/DEX/VDEX/ART
# files, from C++ (LIEF/LIEF.hpp) and C (LIEF/ELF.h ...). Its Python
# binding is python3-lief, a component of its own.
# Its third-party code (spdlog, mbedtls 4, nlohmann/json, frozen, utfcpp,
# tl::expected, tcb::span) is vendored as zip files in the source tree and
# linked statically into libLIEF.so with --exclude-libs,ALL: nothing of it
# is exported, so it cannot clash with the spdlog or mbedtls components.
# The runtime (process inspection) feature stays off: it only exists for
# Linux, Android, macOS and Windows.
VERSION=1.0.0; GIT=https://github.com/lief-project/LIEF.git; REF=1.0.0
DEPS=""
BUILDSYS=cmake
CMAKE_ARGS_EXTRA=(
  -DBUILD_SHARED_LIBS=ON
  # libLIEF.so.1: upstream sets no soname unless asked (LIEF_SO_VERSION);
  # an unversioned libLIEF.so in DT_NEEDED would put the development link
  # in the run-time package. Upstream's SOVERSION is the major version only.
  -DLIEF_SO_VERSION=ON
  -DLIEF_C_API=ON -DLIEF_PYTHON_API=OFF -DLIEF_RUNTIME=OFF
  -DLIEF_EXAMPLES=OFF -DLIEF_TESTS=OFF -DLIEF_USE_CCACHE=OFF
  -DLIEF_LOGGING=ON -DLIEF_LOGGING_DEBUG=OFF
  # Bundled mbedtls 4 / spdlog headers before the staged mbedtls 3.6 and
  # spdlog ones: see files/qcc-isystem.cmake.
  -DCMAKE_USER_MAKE_RULES_OVERRIDE="$RECIPE_DIR/lief/files/qcc-isystem.cmake"
)
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
