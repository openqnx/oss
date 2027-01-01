# libebml 1.4.7

> libEBML: C++ library for parsing and writing EBML, the binary markup under Matroska

**🟡 Runtime-standalone** — Needs other components **to build** (listed below), but what it installs runs on the target **on its own**.

| | |
|---|---|
| Upstream | https://github.com/Matroska-Org/libebml.git (tag `release-1.4.7`) |
| Build system | CMake |
| QNX patches | 0 |
| Build dependencies | [`taglib`](../taglib/) |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_libebml`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `libebml` (programs, shared libraries, run-time data) and `libebml-dev` (headers, pkg-config/CMake files, static libraries; needs `libebml`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`libebml`](https://openqnx.github.io/oss/package/x86_64/libebml.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libebml.html)) · [`libebml-dev`](https://openqnx.github.io/oss/package/x86_64/libebml-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libebml-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add libebml` (dependencies come along); one version: `apk add libebml=<version>` | `apk del libebml` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install libebml` (dependencies first) | `oss-get remove libebml` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`libebml-dev` the same way, by its own name (`apk add libebml-dev`, `oss-get install libebml-dev`, by hand with its own file and list `libebml-dev.list`); remove it before `libebml`, which it needs.

```sh
# on the QNX target, as root
apk add libebml libebml-dev
apk add qnx-test-libebml && /usr/local/bin/qnx-port-tests/test_libebml    # its on-target test, from tests-8.0.6-<arch>-l
apk del libebml libebml-dev qnx-test-libebml
```

By hand (B-2), from the release `packages-8.0.6-<arch>-l`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-l/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/libebml.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/libebml.list
rm var/lib/manual/libebml.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild libebml` performs exactly the same steps (2–5) in one command.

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
./scripts/qnxbuild taglib
```

<details><summary>Full build chain (2)</summary>

[`taglib`](../taglib/) [`zlib`](../zlib/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b release-1.4.7 --recurse-submodules --shallow-submodules \
    https://github.com/Matroska-Org/libebml.git src/libebml
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/libebml -B build/$QNX_ARCH/libebml -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DBUILD_SHARED_LIBS=ON
cmake --build build/$QNX_ARCH/libebml -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/libebml
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- libEBML: a C++ library that reads and writes EBML (Extensible Binary Meta Language, RFC 8794), the binary markup Matroska is defined in. Under libMatroska and MKVToolNix.
- UTF-8 <-> UTF-16 for EBML Unicode strings is done with utfcpp (headers, build time only). The taglib component installs utfcpp (headers and CMake package) and is where it comes from here; without it staged, CMake would download a copy while configuring.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH libebml`.

### 5. What it installs

37 files under `/usr/local`: 3 shared-library entries, 29 headers.

```
/usr/local/lib/libebml.so
/usr/local/lib/libebml.so.5
/usr/local/lib/libebml.so.5.0.0
```

The complete list is `stage/<arch>/.manifest/libebml` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa libebml
ls dists/8.0/*/ | grep '^libebml-'
```

This writes `libebml-<ver>-r0.tar.gz` (run time) and `libebml-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add libebml
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/libebml-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/libebml-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_libebml`](../../tests/src/) links libebml the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-libebml`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-l`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-libebml
/usr/local/bin/qnx-port-tests/test_libebml
```

```
== libebml ==
  ok   ...
PASS libebml
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_libebml` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_libebml`](../../tests/src/) -- a program linked against libebml the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - the stream finds an EBML header (ID 0x1A45DFA3)

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libebml 1.4.7-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/libebml-1.4.7-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libebml 1.4.7-r1 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/libebml-1.4.7-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libebml 1.4.7-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/libebml-1.4.7-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libebml 1.4.7-r1 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/libebml-1.4.7-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.4.7**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add libebml=<version>`), sources in `ported/libebml/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates libebml`; port one with `scripts/port-update libebml`.

<details><summary>recipe.sh</summary>

```bash
# libEBML: a C++ library that reads and writes EBML (Extensible Binary Meta
# Language, RFC 8794), the binary markup Matroska is defined in. Under
# libMatroska and MKVToolNix.
VERSION=1.4.7; GIT=https://github.com/Matroska-Org/libebml.git; REF=release-1.4.7
# UTF-8 <-> UTF-16 for EBML Unicode strings is done with utfcpp (headers,
# build time only). The taglib component installs utfcpp (headers and CMake
# package) and is where it comes from here; without it staged, CMake would
# download a copy while configuring.
DEPS="taglib"
BUILDSYS=cmake
CMAKE_ARGS_EXTRA=( -DBUILD_SHARED_LIBS=ON )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
