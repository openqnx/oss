# libxlsxwriter 1.2.5

**🟡 Runtime-standalone** — Needs other components **to build** (listed below), but what it installs runs on the target **on its own**.

| | |
|---|---|
| Upstream | https://github.com/jmcnamara/libxlsxwriter.git (tag `v1.2.5`) |
| Build system | CMake |
| QNX patches | 0 |
| Build dependencies | [`zlib`](../zlib/) |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_libxlsxwriter`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `libxlsxwriter-dev` -- header-only: there is no run-time package, the -dev package is the whole component (headers, pkg-config/CMake files).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`libxlsxwriter-dev`](https://openqnx.github.io/oss/package/x86_64/libxlsxwriter-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libxlsxwriter-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add libxlsxwriter-dev` (dependencies come along); one version: `apk add libxlsxwriter-dev=<version>` | `apk del libxlsxwriter-dev` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install libxlsxwriter-dev` (dependencies first) | `oss-get remove libxlsxwriter-dev` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-libxlsxwriter && /usr/local/bin/qnx-port-tests/test_libxlsxwriter    # its on-target test, from tests-8.0.6-<arch>-l
apk del libxlsxwriter-dev qnx-test-libxlsxwriter
```

By hand (B-2), from the release `packages-8.0.6-<arch>-l`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-l/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/libxlsxwriter-dev.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/libxlsxwriter-dev.list
rm var/lib/manual/libxlsxwriter-dev.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild libxlsxwriter` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (1 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild zlib
```

### 2. Get the upstream source

```bash
git clone --depth 1 -b v1.2.5 --recurse-submodules --shallow-submodules \
    https://github.com/jmcnamara/libxlsxwriter.git src/libxlsxwriter
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/libxlsxwriter -B build/$QNX_ARCH/libxlsxwriter -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DBUILD_TESTING=OFF \
      -DIOAPI_NO_64=ON
cmake --build build/$QNX_ARCH/libxlsxwriter -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/libxlsxwriter
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- libxlsxwriter: C library that writes Excel .xlsx files.
- minizip (carried by libxlsxwriter) calls fopen64/fseeko64/ftello64, which QNX does not have: on 64-bit QNX off_t is 64 bits already, so the plain functions are used (IOAPI_NO_64). Without it the library builds, but linking a program to it fails.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH libxlsxwriter`.

### 5. What it installs

37 files under `/usr/local`, 35 headers.

The complete list is `stage/<arch>/.manifest/libxlsxwriter` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa libxlsxwriter
ls dists/8.0/*/ | grep '^libxlsxwriter-'
```

This writes `libxlsxwriter-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add libxlsxwriter
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/libxlsxwriter-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/libxlsxwriter-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_libxlsxwriter`](../../tests/src/) links libxlsxwriter the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-libxlsxwriter`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-l`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-libxlsxwriter
/usr/local/bin/qnx-port-tests/test_libxlsxwriter
```

```
== libxlsxwriter ==
  ok   ...
PASS libxlsxwriter
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_libxlsxwriter` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_libxlsxwriter`](../../tests/src/) -- a program linked against libxlsxwriter the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - a string cell is written
   - number cells are written
   - a formula cell is written
   - a row beyond the sheet is refused
   - the workbook is closed without an error
   - the file is a ZIP container
   - it holds xl/workbook.xml and xl/worksheets/sheet1.xml

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libxlsxwriter 1.2.5-r0 | ✅ PASS | 2026-12-04 | [log](../../tests/logs/8.0.6/aarch64le/libxlsxwriter-1.2.5-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libxlsxwriter 1.2.5-r1 | ✅ PASS | 2026-12-05 | [log](../../tests/logs/8.0.6/aarch64le/libxlsxwriter-1.2.5-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libxlsxwriter 1.2.5-r2 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/libxlsxwriter-1.2.5-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libxlsxwriter 1.2.5-r0 | ✅ PASS | 2026-12-04 | [log](../../tests/logs/8.0.6/x86_64/libxlsxwriter-1.2.5-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libxlsxwriter 1.2.5-r1 | ✅ PASS | 2026-12-05 | [log](../../tests/logs/8.0.6/x86_64/libxlsxwriter-1.2.5-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libxlsxwriter 1.2.5-r2 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/libxlsxwriter-1.2.5-r2.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.2.5**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add libxlsxwriter=<version>`), sources in `ported/libxlsxwriter/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates libxlsxwriter`; port one with `scripts/port-update libxlsxwriter`.

<details><summary>recipe.sh</summary>

```bash
# libxlsxwriter: C library that writes Excel .xlsx files.
VERSION=1.2.5; GIT=https://github.com/jmcnamara/libxlsxwriter.git; REF=v1.2.5
# minizip (carried by libxlsxwriter) calls fopen64/fseeko64/ftello64, which QNX does not
# have: on 64-bit QNX off_t is 64 bits already, so the plain functions are used
# (IOAPI_NO_64). Without it the library builds, but linking a program to it fails.
DEPS="zlib"
BUILDSYS=cmake
CMAKE_ARGS_EXTRA=( -DBUILD_TESTING=OFF -DIOAPI_NO_64=ON )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
