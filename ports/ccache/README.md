# ccache 4.14.4

> Compiler cache: speeds up recompilation by caching object files keyed on a hash of the input

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/ccache/ccache/releases/download/v4.14.4/ccache-4.14.4.tar.xz |
| SHA-256 | `0f07db5da857f9aec867069799f643c8c44f11318521bfcaeb5633159f57310b` |
| Build system | CMake |
| QNX patches | 1 |
| Build dependencies | [`zstd`](../zstd/) [`xxhash`](../xxhash/) |
| Run-time dependencies | [`xxhash`](../xxhash/) [`zstd`](../zstd/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_ccache`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `ccache`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`ccache`](https://openqnx.github.io/oss/package/x86_64/ccache.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/ccache.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add ccache` (dependencies come along); one version: `apk add ccache=<version>` | `apk del ccache` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install ccache` (dependencies first) | `oss-get remove ccache` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-ccache && /usr/local/bin/qnx-port-tests/test_ccache    # its on-target test, from tests-8.0.6-<arch>
apk del ccache qnx-test-ccache
```

By hand (B-2), from the release `packages-8.0.6-<arch>`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/ccache.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/ccache.list
rm var/lib/manual/ccache.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild ccache` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (2 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild zstd xxhash
```

### 2. Get the upstream source

```bash
URL=https://github.com/ccache/ccache/releases/download/v4.14.4/ccache-4.14.4.tar.xz
mkdir -p dist src/ccache
curl -fL -o dist/$(basename $URL) $URL
echo "0f07db5da857f9aec867069799f643c8c44f11318521bfcaeb5633159f57310b  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/ccache --strip-components=1
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/ccache < ports/ccache/patches/0001-qnx-xopen-source.patch
```

**[`0001-qnx-xopen-source.patch`](patches/0001-qnx-xopen-source.patch)** — Define _XOPEN_SOURCE as 700 on QNX, as on FreeBSD.

> config.h defines a bare "#define _XOPEN_SOURCE" (no value) on every system
> it does not know. QNX's <sys/platform.h> accepts only the values 500, 600
> and 700 and stops with "#error This version of XOPEN_SOURCE is not
> supported" otherwise. 700 is the X/Open level that goes with the
> _POSIX_C_SOURCE 200809L config.h asks for, and what QNX 8 implements; it is
> what FreeBSD gets already.

Touches: `cmake/config.h.in` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/ccache -B build/$QNX_ARCH/ccache -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DDEPS=LOCAL \
      -DDEP_FMT=BUNDLED \
      -DDEP_TLEXPECTED=BUNDLED \
      -DREDIS_STORAGE_BACKEND=OFF \
      -DHTTP_STORAGE_BACKEND=OFF \
      -DENABLE_TESTING=OFF \
      -DENABLE_DOCUMENTATION=OFF \
      -DUSE_FASTER_LINKER=OFF \
      -DSTATIC_LINK=OFF \
      -DCMAKE_C_FLAGS= \
      -DCMAKE_CXX_FLAGS=-std=gnu++17
cmake --build build/$QNX_ARCH/ccache -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/ccache
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- ccache, the compiler cache: it hashes a compilation's preprocessed input and options and serves the object file from its cache on a repeat. Version as in QNX's own package list.
- zstd: ccache compresses its cache entries with it; xxhash: its fast checksums (ccache bundles no copy of it). fmt, tl-expected, blake3 and nonstd-span are the copies bundled in src/third_party (DEP_*=BUNDLED: not whatever staging happens to have); DEPS=LOCAL: nothing is downloaded.
- The toolchain file's "-isystem <staging>/include" on every compile is dropped: it came ahead of the bundled copies' include directories (which ccache marks SYSTEM as well), so the staging tree's fmt 11 and tl/expected headers were used instead -- fmt 12's format.cc then failed with "'locale_ref' has not been declared". zstd and xxhash still bring the staging include directory in, behind the bundled ones, through their imported targets. No remote storage back ends: Redis would need hiredis (not ported), and HTTP storage is the only use of the bundled cpp-httplib (OpenSSL-free plain HTTP). No documentation (asciidoctor), no unit tests (doctest).

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH ccache`.

### 5. What it installs

1 files under `/usr/local`, 1 programs.

```
/usr/local/bin/ccache
```

The complete list is `stage/<arch>/.manifest/ccache` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa ccache
ls dists/8.0/*/ | grep '^ccache-'
```

This writes `ccache-<ver>-r0.tar.gz` (run time), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add ccache
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/ccache-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/ccache-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_ccache`](../../tests/src/) links ccache the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-ccache`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-ccache
/usr/local/bin/qnx-port-tests/test_ccache
```

```
== ccache ==
  ok   ...
PASS ccache
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_ccache` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_ccache`](../../tests/src/) -- a program linked against ccache the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - ccache --version: …
   - first compile: a miss, the compiler ran once
   - same compile again: served from the cache (compiler not run), same object
   - stats: 1 direct hit, 1 miss
   - other options (-O3): a miss, the compiler ran
   - changed source: a miss, a new object
   - preprocessor mode (CCACHE_NODIRECT): a preprocessed hit, compiler not run
   - cache directory: … result files under \…
   - -o max_files=1234: in \…/ccache.conf, --get-config reads it back
   - -x: compression statistics (zstd)
   - -z: statistics zeroed
   - -C: cache cleared, the next compile is a miss
   - --hash-file: equal for equal content, different for different
   - --hash-file / --checksum-file: the known values
   - CCACHE_DISABLE: the compiler runs directly

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | ccache 4.12.1-r0 | ✅ PASS | 2026-11-10 | [log](../../tests/logs/aarch64le/ccache-4.12.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ccache 4.12.1-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/aarch64le/ccache-4.12.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ccache 4.14.3-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/aarch64le/ccache-4.14.3-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ccache 4.14.3-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/aarch64le/ccache-4.14.3-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ccache 4.14.4-r0 | ✅ PASS | 2026-12-01 | [log](../../tests/logs/8.0.6/aarch64le/ccache-4.14.4-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ccache 4.14.4-r1 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/ccache-4.14.4-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | ccache 4.12.1-r0 | ✅ PASS | 2026-11-04 | [log](../../tests/logs/x86_64/ccache-4.12.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ccache 4.12.1-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/x86_64/ccache-4.12.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ccache 4.14.3-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/ccache-4.14.3-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ccache 4.14.3-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/ccache-4.14.3-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ccache 4.14.4-r0 | ✅ PASS | 2026-12-01 | [log](../../tests/logs/8.0.6/x86_64/ccache-4.14.4-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ccache 4.14.4-r1 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/ccache-4.14.4-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **4.14.4**. Kept from earlier: `4.12.1` ([recipe and patches](versions/4.12.1/)), `4.14.3` ([recipe and patches](versions/4.14.3/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add ccache=<version>`), sources in `ported/ccache/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates ccache`; port one with `scripts/port-update ccache`.

<details><summary>recipe.sh</summary>

```bash
# ccache, the compiler cache: it hashes a compilation's preprocessed input
# and options and serves the object file from its cache on a repeat.
# Version as in QNX's own package list.
VERSION=4.14.4
TARBALL=https://github.com/ccache/ccache/releases/download/v4.14.4/ccache-4.14.4.tar.xz
SHA256=0f07db5da857f9aec867069799f643c8c44f11318521bfcaeb5633159f57310b
# zstd: ccache compresses its cache entries with it; xxhash: its fast
# checksums (ccache bundles no copy of it). fmt, tl-expected, blake3 and
# nonstd-span are the copies bundled in src/third_party (DEP_*=BUNDLED: not
# whatever staging happens to have); DEPS=LOCAL: nothing is downloaded.
DEPS="zstd xxhash"
BUILDSYS=cmake
# The toolchain file's "-isystem <staging>/include" on every compile is
# dropped: it came ahead of the bundled copies' include directories (which
# ccache marks SYSTEM as well), so the staging tree's fmt 11 and tl/expected
# headers were used instead -- fmt 12's format.cc then failed with "'locale_ref'
# has not been declared". zstd and xxhash still bring the staging include
# directory in, behind the bundled ones, through their imported targets.
# No remote storage back ends: Redis would need hiredis (not ported), and
# HTTP storage is the only use of the bundled cpp-httplib (OpenSSL-free
# plain HTTP). No documentation (asciidoctor), no unit tests (doctest).
CMAKE_ARGS_EXTRA=( -DDEPS=LOCAL -DDEP_FMT=BUNDLED -DDEP_TLEXPECTED=BUNDLED -DREDIS_STORAGE_BACKEND=OFF -DHTTP_STORAGE_BACKEND=OFF
                   -DENABLE_TESTING=OFF -DENABLE_DOCUMENTATION=OFF -DUSE_FASTER_LINKER=OFF
                   -DSTATIC_LINK=OFF
                   -DCMAKE_C_FLAGS= -DCMAKE_CXX_FLAGS=-std=gnu++17 )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
