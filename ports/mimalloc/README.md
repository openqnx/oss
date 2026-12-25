# mimalloc 3.7.3

> Compact general-purpose memory allocator from Microsoft

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://github.com/microsoft/mimalloc.git (tag `v3.7.3`) |
| Build system | CMake |
| QNX patches | 1 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_mimalloc`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `mimalloc` (programs, shared libraries, run-time data) and `mimalloc-dev` (headers, pkg-config/CMake files, static libraries; needs `mimalloc`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`mimalloc`](https://openqnx.github.io/oss/package/x86_64/mimalloc.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/mimalloc.html)) · [`mimalloc-dev`](https://openqnx.github.io/oss/package/x86_64/mimalloc-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/mimalloc-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add mimalloc` (dependencies come along); one version: `apk add mimalloc=<version>` | `apk del mimalloc` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install mimalloc` (dependencies first) | `oss-get remove mimalloc` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`mimalloc-dev` the same way, by its own name (`apk add mimalloc-dev`, `oss-get install mimalloc-dev`, by hand with its own file and list `mimalloc-dev.list`); remove it before `mimalloc`, which it needs.

```sh
# on the QNX target, as root
apk add mimalloc mimalloc-dev
apk add qnx-test-mimalloc && /usr/local/bin/qnx-port-tests/test_mimalloc    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del mimalloc mimalloc-dev qnx-test-mimalloc
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/mimalloc.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/mimalloc.list
rm var/lib/manual/mimalloc.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild mimalloc` performs exactly the same steps (2–5) in one command.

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
git clone --depth 1 -b v3.7.3 --recurse-submodules --shallow-submodules \
    https://github.com/microsoft/mimalloc.git src/mimalloc
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/mimalloc < ports/mimalloc/patches/0001-qnx-from-qnx-ports.patch
```

**[`0001-qnx-from-qnx-ports.patch`](patches/0001-qnx-from-qnx-ports.patch)** — mimalloc on QNX, from QNX's port (github.com/qnx-ports/mimalloc, branch

> qnx-v3.1.5): the thread-pointer TLS slot fast path only on QNX 8 (older QNX
> falls back to the TLS slot assembly), and cfree() with the int return type
> QNX before 8.0 declares.

Touches: `include/mimalloc/prim/prim-tls.h`, `src/alloc/alloc-override.c` · Upstream status: Inappropriate [QNX's port, kept as QNX published it]

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/mimalloc -B build/$QNX_ARCH/mimalloc -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DMI_BUILD_TESTS=OFF \
      -DMI_BUILD_OBJECT=OFF \
      -DMI_OVERRIDE=OFF \
      -DMI_BIG_ENDIAN_EXITCODE=1
cmake --build build/$QNX_ARCH/mimalloc -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/mimalloc
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- mimalloc: Microsoft's compact general-purpose allocator (link it, or preload it to replace malloc), with QNX's changes (patches/0001, from github.com/qnx-ports/mimalloc).
- check_big_endian() runs a program, which cannot be done when cross-compiling: both targets are little endian, where that program exits with 1.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH mimalloc`.

### 5. What it installs

14 files under `/usr/local`: 3 shared-library entries, 5 headers.

```
/usr/local/lib/libmimalloc.so
/usr/local/lib/libmimalloc.so.3
/usr/local/lib/libmimalloc.so.3.7
```

The complete list is `stage/<arch>/.manifest/mimalloc` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa mimalloc
ls dists/8.0/*/ | grep '^mimalloc-'
```

This writes `mimalloc-<ver>-r0.tar.gz` (run time) and `mimalloc-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add mimalloc
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/mimalloc-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/mimalloc-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_mimalloc`](../../tests/src/) links mimalloc the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-mimalloc`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-mimalloc
/usr/local/bin/qnx-port-tests/test_mimalloc
```

```
== mimalloc ==
  ok   ...
PASS mimalloc
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_mimalloc` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_mimalloc`](../../tests/src/) -- a program linked against mimalloc the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - mimalloc 3.7.3
   - mi_malloc 1 B .. 4 MB, usable size, written, freed
   - mi_malloc_aligned(4096)
   - mi_heap_new
   - mi_heap_destroy frees 10000 blocks at once
   - mi_strdup

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | mimalloc 3.1.5-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/mimalloc-3.1.5-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mimalloc 3.1.5-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/aarch64le/mimalloc-3.1.5-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mimalloc 3.7.0-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/aarch64le/mimalloc-3.7.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mimalloc 3.7.0-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/aarch64le/mimalloc-3.7.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mimalloc 3.7.1-r0 | ✅ PASS | 2026-11-29 | [log](../../tests/logs/8.0.6/aarch64le/mimalloc-3.7.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mimalloc 3.7.2-r0 | ✅ PASS | 2026-12-01 | [log](../../tests/logs/8.0.6/aarch64le/mimalloc-3.7.2-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mimalloc 3.7.3-r0 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/aarch64le/mimalloc-3.7.3-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | mimalloc 3.1.5-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/mimalloc-3.1.5-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mimalloc 3.1.5-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/x86_64/mimalloc-3.1.5-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mimalloc 3.7.0-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/mimalloc-3.7.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mimalloc 3.7.0-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/mimalloc-3.7.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mimalloc 3.7.1-r0 | ✅ PASS | 2026-11-29 | [log](../../tests/logs/8.0.6/x86_64/mimalloc-3.7.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mimalloc 3.7.2-r0 | ✅ PASS | 2026-12-01 | [log](../../tests/logs/8.0.6/x86_64/mimalloc-3.7.2-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mimalloc 3.7.3-r0 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/x86_64/mimalloc-3.7.3-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **3.7.3**. Kept from earlier: `3.1.5` ([recipe and patches](versions/3.1.5/)), `3.7.0` ([recipe and patches](versions/3.7.0/)), `3.7.1` ([recipe and patches](versions/3.7.1/)), `3.7.2` ([recipe and patches](versions/3.7.2/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add mimalloc=<version>`), sources in `ported/mimalloc/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates mimalloc`; port one with `scripts/port-update mimalloc`.

<details><summary>recipe.sh</summary>

```bash
# mimalloc: Microsoft's compact general-purpose allocator (link it, or preload
# it to replace malloc), with QNX's changes (patches/0001, from
# github.com/qnx-ports/mimalloc).
VERSION=3.7.3; GIT=https://github.com/microsoft/mimalloc.git; REF=v3.7.3
DEPS=""
BUILDSYS=cmake
# check_big_endian() runs a program, which cannot be done when cross-compiling:
# both targets are little endian, where that program exits with 1.
CMAKE_ARGS_EXTRA=( -DMI_BUILD_TESTS=OFF -DMI_BUILD_OBJECT=OFF -DMI_OVERRIDE=OFF -DMI_BIG_ENDIAN_EXITCODE=1 )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
