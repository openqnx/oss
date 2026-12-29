# riegeli 0_git20261218

> File format for storing a sequence of records, typically protocol buffers

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/google/riegeli.git |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | [`abseil`](../abseil/) [`protobuf`](../protobuf/) [`brotli`](../brotli/) [`zstd`](../zstd/) [`snappy`](../snappy/) [`xz`](../xz/) [`zlib`](../zlib/) [`bzip2`](../bzip2/) [`lz4`](../lz4/) [`highwayhash`](../highwayhash/) |
| Run-time dependencies | [`abseil`](../abseil/) [`brotli`](../brotli/) [`bzip2`](../bzip2/) [`highwayhash`](../highwayhash/) [`lz4`](../lz4/) [`protobuf`](../protobuf/) [`snappy`](../snappy/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_riegeli`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `riegeli` (programs, shared libraries, run-time data) and `riegeli-dev` (headers, pkg-config/CMake files, static libraries; needs `riegeli`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`riegeli`](https://openqnx.github.io/oss/package/x86_64/riegeli.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/riegeli.html)) · [`riegeli-dev`](https://openqnx.github.io/oss/package/x86_64/riegeli-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/riegeli-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add riegeli` (dependencies come along); one version: `apk add riegeli=<version>` | `apk del riegeli` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install riegeli` (dependencies first) | `oss-get remove riegeli` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`riegeli-dev` the same way, by its own name (`apk add riegeli-dev`, `oss-get install riegeli-dev`, by hand with its own file and list `riegeli-dev.list`); remove it before `riegeli`, which it needs.

```sh
# on the QNX target, as root
apk add riegeli riegeli-dev
apk add qnx-test-riegeli && /usr/local/bin/qnx-port-tests/test_riegeli    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del riegeli riegeli-dev qnx-test-riegeli
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/riegeli.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/riegeli.list
rm var/lib/manual/riegeli.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild riegeli` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (14 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild abseil protobuf brotli zstd snappy xz zlib bzip2 lz4 highwayhash
```

<details><summary>Full build chain (14)</summary>

[`abseil`](../abseil/) [`brotli`](../brotli/) [`bzip2`](../bzip2/) [`gettext`](../gettext/) [`highwayhash`](../highwayhash/) [`libiconv`](../libiconv/) [`libunistring`](../libunistring/) [`lz4`](../lz4/) [`ncurses`](../ncurses/) [`protobuf`](../protobuf/) [`snappy`](../snappy/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 --recurse-submodules --shallow-submodules \
    https://github.com/google/riegeli.git src/riegeli
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/riegeli; B=build/$QNX_ARCH/riegeli; mkdir -p $B
```

```bash
do_configure() {
  cmake -S "$RECIPE_DIR/riegeli/files" -B "$B" -G Ninja -DCMAKE_TOOLCHAIN_FILE="$TOOLCHAIN_DIR/qnx-$QNX_ARCH.cmake" \
    -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$PREFIX" -DRIEGELI_SOURCE_DIR="$S" -DPROTOC="$(_host_protoc)" \
    -Dabsl_DIR="$STAGE$PREFIX/lib/cmake/absl" -Dprotobuf_DIR="$STAGE$PREFIX/lib/cmake/protobuf"
}
```

```bash
do_build() { cmake --build "$B" -j"$(nproc)"; }
```

```bash
do_install() { DESTDIR="$STAGE" cmake --install "$B"; }
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- riegeli: Google's file format for sequences of records (protocol buffer messages or plain strings) with compression, checksums and recovery from damage -- libriegeli (its readers and writers, records, chunk encodings, Brotli/Zstd/Snappy/xz/zlib/bzip2/LZ4 compression) and describe_riegeli_file. riegeli has no releases: pinned to a commit of its master branch. No patches: what the port changed in the 2023 commit is upstream now (CRC-32C with abseil, the installed names of zlib's and LZ4's headers, protobuf's newer interfaces).
- Upstream builds only with Bazel. files/CMakeLists.txt builds the library from the same sources (all of riegeli/ except the TensorFlow ops). The protobuf code is generated with the host protoc the protobuf recipe built (the version its generated code must match). Left out: ReaderCFile()/ WriterCFile() (a Reader/Writer as a stdio FILE*), made with glibc's fopencookie(), which QNX's C library does not have. snappy is built without RTTI, so riegeli's snappy stream adapters are too. Also left out: the MD5 and SHA digesters (headers only), which include BoringSSL's <openssl/base.h>, and riegeli/gcs, which needs google-cloud-cpp.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH riegeli`.

### 5. What it installs

226 files under `/usr/local`: 3 shared-library entries, 1 programs, 222 headers.

```
/usr/local/lib/libriegeli.so
/usr/local/lib/libriegeli.so.0
/usr/local/lib/libriegeli.so.0.0.0
/usr/local/bin/describe_riegeli_file
```

The complete list is `stage/<arch>/.manifest/riegeli` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa riegeli
ls dists/8.0/*/ | grep '^riegeli-'
```

This writes `riegeli-<ver>-r0.tar.gz` (run time) and `riegeli-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add riegeli
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/riegeli-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/riegeli-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_riegeli`](../../tests/src/) links riegeli the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-riegeli`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-riegeli
/usr/local/bin/qnx-port-tests/test_riegeli
```

```
== riegeli ==
  ok   ...
PASS riegeli
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_riegeli` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_riegeli`](../../tests/src/) -- a program linked against riegeli the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - CRC-32C(\"123456789\") = 0xe3069283
   - 100 proto records written, transposed
   - file metadata read back
   - 100 proto records parsed back unchanged
   - file written with FdWriter (small chunks)
   - seek to the position of record 1234 and read it
   - then record 1235 follows
   - reader closed cleanly
   - damaged file: reading without recovery fails
   - with recovery: the damaged region is skipped, the rest read

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | riegeli 0_git20231212-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/riegeli-0_git20231212-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | riegeli 0_git20231212-r1 | ✅ PASS | 2026-11-03 | [log](../../tests/logs/aarch64le/riegeli-0_git20231212-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | riegeli 0_git20231212-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/riegeli-0_git20231212-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | riegeli 0_git20231212-r1 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/riegeli-0_git20231212-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | riegeli 0_git20231212-r2 | ✅ PASS | 2026-12-22 | [log](../../tests/logs/8.0.6/aarch64le/riegeli-0_git20231212-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | riegeli 0_git20231212-r3 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/aarch64le/riegeli-0_git20231212-r3.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | riegeli 0_git20261218-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/riegeli-0_git20261218-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | riegeli 0_git20231212-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/riegeli-0_git20231212-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | riegeli 0_git20231212-r1 | ✅ PASS | 2026-11-03 | [log](../../tests/logs/x86_64/riegeli-0_git20231212-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | riegeli 0_git20231212-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/riegeli-0_git20231212-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | riegeli 0_git20231212-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/riegeli-0_git20231212-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | riegeli 0_git20231212-r2 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/x86_64/riegeli-0_git20231212-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | riegeli 0_git20231212-r3 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/x86_64/riegeli-0_git20231212-r3.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | riegeli 0_git20261218-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/riegeli-0_git20261218-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **0_git20261218**. Kept from earlier: `0_git20231212` ([recipe and patches](versions/0_git20231212/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add riegeli=<version>`), sources in `ported/riegeli/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates riegeli`; port one with `scripts/port-update riegeli`.

<details><summary>recipe.sh</summary>

```bash
# riegeli: Google's file format for sequences of records (protocol buffer
# messages or plain strings) with compression, checksums and recovery from
# damage -- libriegeli (its readers and writers, records, chunk encodings,
# Brotli/Zstd/Snappy/xz/zlib/bzip2/LZ4 compression) and describe_riegeli_file.
# riegeli has no releases: pinned to a commit of its master branch. No patches:
# what the port changed in the 2023 commit is upstream now (CRC-32C with
# abseil, the installed names of zlib's and LZ4's headers, protobuf's newer
# interfaces).
VERSION=0_git20261218; GIT=https://github.com/google/riegeli.git; COMMIT=d5998e2f886bc4c4be2a61f9bb729ad02b176d4d
DEPS="abseil protobuf brotli zstd snappy xz zlib bzip2 lz4 highwayhash"
BUILDSYS=custom
# Upstream builds only with Bazel. files/CMakeLists.txt builds the library
# from the same sources (all of riegeli/ except the TensorFlow ops). The
# protobuf code is generated with the host protoc the protobuf recipe built
# (the version its generated code must match). Left out: ReaderCFile()/
# WriterCFile() (a Reader/Writer as a stdio FILE*), made with glibc's
# fopencookie(), which QNX's C library does not have. snappy is built without
# RTTI, so riegeli's snappy stream adapters are too. Also left out: the MD5
# and SHA digesters (headers only), which include BoringSSL's <openssl/base.h>,
# and riegeli/gcs, which needs google-cloud-cpp.
_host_protoc() { find "$BUILD_DIR/host/protobuf" -maxdepth 1 -name 'protoc*' -type f -perm -u+x | head -1; }
do_configure() {
  cmake -S "$RECIPE_DIR/riegeli/files" -B "$B" -G Ninja -DCMAKE_TOOLCHAIN_FILE="$TOOLCHAIN_DIR/qnx-$QNX_ARCH.cmake" \
    -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$PREFIX" -DRIEGELI_SOURCE_DIR="$S" -DPROTOC="$(_host_protoc)" \
    -Dabsl_DIR="$STAGE$PREFIX/lib/cmake/absl" -Dprotobuf_DIR="$STAGE$PREFIX/lib/cmake/protobuf"
}
do_build() { cmake --build "$B" -j"$(nproc)"; }
do_install() { DESTDIR="$STAGE" cmake --install "$B"; }
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
