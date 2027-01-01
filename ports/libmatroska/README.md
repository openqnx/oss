# libmatroska 1.7.2

> libMatroska: C++ library for parsing and writing Matroska (MKV/WebM) files

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/Matroska-Org/libmatroska.git (tag `release-1.7.2`) |
| Build system | CMake |
| QNX patches | 0 |
| Build dependencies | [`libebml`](../libebml/) |
| Run-time dependencies | [`libebml`](../libebml/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_libmatroska`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `libmatroska` (programs, shared libraries, run-time data) and `libmatroska-dev` (headers, pkg-config/CMake files, static libraries; needs `libmatroska`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`libmatroska`](https://openqnx.github.io/oss/package/x86_64/libmatroska.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libmatroska.html)) · [`libmatroska-dev`](https://openqnx.github.io/oss/package/x86_64/libmatroska-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libmatroska-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add libmatroska` (dependencies come along); one version: `apk add libmatroska=<version>` | `apk del libmatroska` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install libmatroska` (dependencies first) | `oss-get remove libmatroska` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`libmatroska-dev` the same way, by its own name (`apk add libmatroska-dev`, `oss-get install libmatroska-dev`, by hand with its own file and list `libmatroska-dev.list`); remove it before `libmatroska`, which it needs.

```sh
# on the QNX target, as root
apk add libmatroska libmatroska-dev
apk add qnx-test-libmatroska && /usr/local/bin/qnx-port-tests/test_libmatroska    # its on-target test, from tests-8.0.6-<arch>-l
apk del libmatroska libmatroska-dev qnx-test-libmatroska
```

By hand (B-2), from the release `packages-8.0.6-<arch>-l`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-l/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/libmatroska.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/libmatroska.list
rm var/lib/manual/libmatroska.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild libmatroska` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (3 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild libebml
```

<details><summary>Full build chain (3)</summary>

[`libebml`](../libebml/) [`taglib`](../taglib/) [`zlib`](../zlib/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b release-1.7.2 --recurse-submodules --shallow-submodules \
    https://github.com/Matroska-Org/libmatroska.git src/libmatroska
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/libmatroska -B build/$QNX_ARCH/libmatroska -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DBUILD_SHARED_LIBS=ON \
      -DBUILD_EXAMPLES=OFF
cmake --build build/$QNX_ARCH/libmatroska -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/libmatroska
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- libMatroska: a C++ library that reads and writes Matroska (MKV, MKA, WebM) files on top of libEBML -- the element classes of the Matroska specification (segments, clusters, tracks, cues, chapters, tags). MKVToolNix is built on it.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH libmatroska`.

### 5. What it installs

38 files under `/usr/local`: 3 shared-library entries, 30 headers.

```
/usr/local/lib/libmatroska.so
/usr/local/lib/libmatroska.so.7
/usr/local/lib/libmatroska.so.7.0.0
```

The complete list is `stage/<arch>/.manifest/libmatroska` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa libmatroska
ls dists/8.0/*/ | grep '^libmatroska-'
```

This writes `libmatroska-<ver>-r0.tar.gz` (run time) and `libmatroska-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add libmatroska
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/libmatroska-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/libmatroska-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_libmatroska`](../../tests/src/) links libmatroska the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-libmatroska`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-l`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-libmatroska
/usr/local/bin/qnx-port-tests/test_libmatroska
```

```
== libmatroska ==
  ok   ...
PASS libmatroska
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_libmatroska` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_libmatroska`](../../tests/src/) -- a program linked against libmatroska the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - IDs of Segment, Info, Tracks and Cluster are in the output
   - TimestampScale 500000 is 2A D7 B1 83 07 A1 20
   - TrackNumber D7 81 01, TrackType 83 81 02, CodecID 86 8D \"A_PCM/INT/LIT\"
   - sampling frequency 48000 as a big-endian float (B5 84 47 3B 80 00 or the 8-byte form)
   - cluster timestamp 1000 is E7 82 03 E8
   - block: track 1, relative timestamp 40 (00 28), no lacing, then the frame bytes
   - EBML header read back: DocType matroska
   - segment found
   - segment has Info, Tracks and a Cluster
   - track entry found

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libmatroska 1.7.2-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/libmatroska-1.7.2-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libmatroska 1.7.2-r1 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/libmatroska-1.7.2-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libmatroska 1.7.2-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/libmatroska-1.7.2-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libmatroska 1.7.2-r1 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/libmatroska-1.7.2-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.7.2**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add libmatroska=<version>`), sources in `ported/libmatroska/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates libmatroska`; port one with `scripts/port-update libmatroska`.

<details><summary>recipe.sh</summary>

```bash
# libMatroska: a C++ library that reads and writes Matroska (MKV, MKA,
# WebM) files on top of libEBML -- the element classes of the Matroska
# specification (segments, clusters, tracks, cues, chapters, tags).
# MKVToolNix is built on it.
VERSION=1.7.2; GIT=https://github.com/Matroska-Org/libmatroska.git; REF=release-1.7.2
DEPS="libebml"
BUILDSYS=cmake
CMAKE_ARGS_EXTRA=( -DBUILD_SHARED_LIBS=ON -DBUILD_EXAMPLES=OFF )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
