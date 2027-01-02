# extra-cmake-modules 6.33.0

> Extra CMake Modules: the find modules and helper macros of KDE, needed to build fcitx5 and its add-ons

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://github.com/KDE/extra-cmake-modules.git (tag `v6.33.0`) |
| Build system | CMake |
| QNX patches | 0 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_extra_cmake_modules`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `extra-cmake-modules`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`extra-cmake-modules`](https://openqnx.github.io/oss/package/x86_64/extra-cmake-modules.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/extra-cmake-modules.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add extra-cmake-modules` (dependencies come along); one version: `apk add extra-cmake-modules=<version>` | `apk del extra-cmake-modules` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install extra-cmake-modules` (dependencies first) | `oss-get remove extra-cmake-modules` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-extra-cmake-modules && /usr/local/bin/qnx-port-tests/test_extra_cmake_modules    # its on-target test, from tests-8.0.6-<arch>
apk del extra-cmake-modules qnx-test-extra-cmake-modules
```

By hand (B-2), from the release `packages-8.0.6-<arch>`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/extra-cmake-modules.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/extra-cmake-modules.list
rm var/lib/manual/extra-cmake-modules.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild extra-cmake-modules` performs exactly the same steps (2–5) in one command.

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
git clone --depth 1 -b v6.33.0 --recurse-submodules --shallow-submodules \
    https://github.com/KDE/extra-cmake-modules.git src/extra-cmake-modules
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/extra-cmake-modules -B build/$QNX_ARCH/extra-cmake-modules -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DBUILD_DOC=OFF \
      -DBUILD_TESTING=OFF
cmake --build build/$QNX_ARCH/extra-cmake-modules -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/extra-cmake-modules
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- extra-cmake-modules (ECM): KDE's collection of CMake modules -- find modules (XCB, Wayland, WaylandScanner, EGL, ...) and helpers (version headers, export headers, uninstall targets). A build-time component only: fcitx5, its engines and toolkit modules, and xcb-imdkit call find_package(ECM). It holds CMake scripts and nothing that runs on the target, so one build serves both architectures' staging trees (share/ECM).
- ECM 6.33's own CMakeLists asks for CMake >= 3.30; the modules it installs work with the default CMake (they set their policies to 3.16).
- No documentation (it needs Sphinx on the build machine and is KDE's API reference for these modules) and no tests (they need a Qt for the build machine).

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH extra-cmake-modules`.

### 5. What it installs

135 files under `/usr/local`.

The complete list is `stage/<arch>/.manifest/extra-cmake-modules` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa extra-cmake-modules
ls dists/8.0/*/ | grep '^extra-cmake-modules-'
```

This writes `extra-cmake-modules-<ver>-r0.tar.gz` (run time), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add extra-cmake-modules
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/extra-cmake-modules-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/extra-cmake-modules-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_extra_cmake_modules`](../../tests/src/) links extra-cmake-modules the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-extra-cmake-modules`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-extra-cmake-modules
/usr/local/bin/qnx-port-tests/test_extra_cmake_modules
```

```
== extra-cmake-modules ==
  ok   ...
PASS extra-cmake-modules
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_extra_cmake_modules` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_extra_cmake_modules`](../../tests/src/) -- a program linked against extra-cmake-modules the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - ECMConfig.cmake and its version file
   - …: … modules
   - the modules fcitx5 and its add-ons use are there (version setup, header generation, Wayland, XCB)
   - version file: …
   - cmake: find_package(ECM) and ecm_setup_version() configure
   - ECM_VERSION is …
   - ECM_MODULE_DIR points into share/ECM/modules
   - ecm_setup_version sets the version variables (4.5.6, soversion 4)
   - the generated header defines ECMCHECK_VERSION_STRING \

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | extra-cmake-modules 6.33.0-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/extra-cmake-modules-6.33.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | extra-cmake-modules 6.33.0-r1 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/extra-cmake-modules-6.33.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | extra-cmake-modules 6.33.0-r2 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/extra-cmake-modules-6.33.0-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | extra-cmake-modules 6.33.0-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/extra-cmake-modules-6.33.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | extra-cmake-modules 6.33.0-r1 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/extra-cmake-modules-6.33.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | extra-cmake-modules 6.33.0-r2 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/extra-cmake-modules-6.33.0-r2.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **6.33.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add extra-cmake-modules=<version>`), sources in `ported/extra-cmake-modules/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates extra-cmake-modules`; port one with `scripts/port-update extra-cmake-modules`.

<details><summary>recipe.sh</summary>

```bash
# extra-cmake-modules (ECM): KDE's collection of CMake modules -- find modules
# (XCB, Wayland, WaylandScanner, EGL, ...) and helpers (version headers, export
# headers, uninstall targets). A build-time component only: fcitx5, its
# engines and toolkit modules, and xcb-imdkit call find_package(ECM). It holds
# CMake scripts and nothing that runs on the target, so one build serves both
# architectures' staging trees (share/ECM).
VERSION=6.33.0; GIT=https://github.com/KDE/extra-cmake-modules.git; REF=v6.33.0
BUILDSYS=cmake
# ECM 6.33's own CMakeLists asks for CMake >= 3.30; the modules it installs
# work with the default CMake (they set their policies to 3.16).
HOSTTOOLS_NEW=1
# No documentation (it needs Sphinx on the build machine and is KDE's API
# reference for these modules) and no tests (they need a Qt for the build machine).
CMAKE_ARGS_EXTRA=( -DBUILD_DOC=OFF -DBUILD_TESTING=OFF )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
