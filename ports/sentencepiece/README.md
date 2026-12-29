# sentencepiece 0.2.3

> Unsupervised text tokenizer for neural network-based text generation

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/google/sentencepiece.git (tag `v0.2.3`) |
| Build system | CMake |
| QNX patches | 2 |
| Build dependencies | [`protobuf`](../protobuf/) [`abseil`](../abseil/) [`flatbuffers`](../flatbuffers/) |
| Run-time dependencies | [`abseil`](../abseil/) [`protobuf`](../protobuf/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_sentencepiece`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `sentencepiece` (programs, shared libraries, run-time data) and `sentencepiece-dev` (headers, pkg-config/CMake files, static libraries; needs `sentencepiece`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`sentencepiece`](https://openqnx.github.io/oss/package/x86_64/sentencepiece.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/sentencepiece.html)) · [`sentencepiece-dev`](https://openqnx.github.io/oss/package/x86_64/sentencepiece-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/sentencepiece-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add sentencepiece` (dependencies come along); one version: `apk add sentencepiece=<version>` | `apk del sentencepiece` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install sentencepiece` (dependencies first) | `oss-get remove sentencepiece` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`sentencepiece-dev` the same way, by its own name (`apk add sentencepiece-dev`, `oss-get install sentencepiece-dev`, by hand with its own file and list `sentencepiece-dev.list`); remove it before `sentencepiece`, which it needs.

```sh
# on the QNX target, as root
apk add sentencepiece sentencepiece-dev
apk add qnx-test-sentencepiece && /usr/local/bin/qnx-port-tests/test_sentencepiece    # its on-target test, from tests-8.0.6-<arch>-s-z
apk del sentencepiece sentencepiece-dev qnx-test-sentencepiece
```

By hand (B-2), from the release `packages-8.0.6-<arch>-s-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-s-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/sentencepiece.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/sentencepiece.list
rm var/lib/manual/sentencepiece.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild sentencepiece` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (4 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild protobuf abseil flatbuffers
```

<details><summary>Full build chain (4)</summary>

[`abseil`](../abseil/) [`flatbuffers`](../flatbuffers/) [`protobuf`](../protobuf/) [`zlib`](../zlib/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b v0.2.3 --recurse-submodules --shallow-submodules \
    https://github.com/google/sentencepiece.git src/sentencepiece
```

### 3. Apply the QNX patches

2 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/sentencepiece < ports/sentencepiece/patches/0001-flatbuffers-from-installed-package.patch
patch -p1 -d src/sentencepiece < ports/sentencepiece/patches/0002-pkgconfig-requires-abseil.patch
```

**[`0001-flatbuffers-from-installed-package.patch`](patches/0001-flatbuffers-from-installed-package.patch)** — Let the build use an installed FlatBuffers instead of downloading one.

> The CMake build always fetched a FlatBuffers snapshot from GitHub at
> configure time and built flatc from it for the build machine's compiler,
> while abseil and protobuf can be taken from installed packages
> (SPM_ABSL_PROVIDER, SPM_PROTOBUF_PROVIDER). A cross build for QNX has the
> FlatBuffers headers of the target in its staging tree and cannot run a
> flatc built for the target. SPM_FLATBUFFERS_PROVIDER=package takes the
> headers of the installed package (the code only uses the header-only
> runtime) and the schema compiler named by SPM_FLATC_EXECUTABLE.

Touches: `CMakeLists.txt` · Upstream status: Pending

**[`0002-pkgconfig-requires-abseil.patch`](patches/0002-pkgconfig-requires-abseil.patch)** — pkg-config: name the Abseil libraries the public headers use

> sentencepiece_processor.h includes absl/status/status.h and
> absl/strings/string_view.h since 0.2.2 and its functions return
> absl::Status, whose inline members call into libabsl_status. A program that
> links only what sentencepiece.pc names fails with "undefined reference to
> symbol absl::status_internal::StatusRep::Unref ... DSO missing from command
> line". The two Abseil modules are added to Requires.

Touches: `sentencepiece.pc.in` · Upstream status: Pending

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/sentencepiece; B=build/$QNX_ARCH/sentencepiece; mkdir -p $B
```

```bash
do_configure() {
  local flatc; flatc=$(_host_flatc) || return 1
  echo "using host flatc: $flatc ($("$flatc" --version 2>&1))"
  cmake -S "$S" -B "$B" -G Ninja -DCMAKE_TOOLCHAIN_FILE="$TOOLCHAIN_DIR/qnx-$QNX_ARCH.cmake" \
    -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$PREFIX" -DCMAKE_POLICY_VERSION_MINIMUM=3.5 \
    -Dabsl_DIR="$STAGE_SYSROOT$PREFIX/lib/cmake/absl" -DProtobuf_PROTOC_EXECUTABLE="$(_host_protoc)" \
    -DSPM_FLATC_EXECUTABLE="$flatc" "${CMAKE_ARGS_EXTRA[@]}"
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- sentencepiece: Google's unsupervised text tokenizer and detokenizer (BPE and unigram language-model subword units) -- libsentencepiece, its trainer library and the spm_train/spm_encode/spm_decode/spm_normalize/ spm_export_vocab/spm_eval commands. QNX's branch (github.com/qnx-ports/sentencepiece, qnx-mediapipe-v0.10.26) only adapts v0.1.96 for MediaPipe's build; this port needs no QNX source changes (0.2.3 takes the byte order from abseil, not from <endian.h>). abseil, protobuf and FlatBuffers are the staged components instead of the copies sentencepiece can fetch and embed: libsentencepiece.so exports what it embeds, and a program that also uses protobuf or abseil would get two versions of the same symbols. ports/python3-sentencepiece is the same version and is updated together with this component.
- flatbuffers: headers only (the model converter of "SentencePiece Lite", which is part of libsentencepiece_train); nothing of it is linked.
- protobuf_generate_cpp() runs protoc on the build machine: the host protoc the protobuf recipe built (the version its generated code must match).
- The schema of the Lite model format is compiled on the build machine too, and the generated header refuses FlatBuffers headers of another version (FLATBUFFERS_VERSION_* static_assert): a flatc for the build machine, of the version the staged headers name, built once and kept in build/host.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH sentencepiece`.

### 5. What it installs

23 files under `/usr/local`: 6 shared-library entries, 6 programs, 4 headers.

```
/usr/local/lib/libsentencepiece.so
/usr/local/lib/libsentencepiece.so.0
/usr/local/lib/libsentencepiece.so.0.0.0
/usr/local/lib/libsentencepiece_train.so
/usr/local/lib/libsentencepiece_train.so.0
/usr/local/lib/libsentencepiece_train.so.0.0.0
/usr/local/bin/spm_decode
/usr/local/bin/spm_encode
/usr/local/bin/spm_eval
/usr/local/bin/spm_export_vocab
/usr/local/bin/spm_normalize
/usr/local/bin/spm_train
```

The complete list is `stage/<arch>/.manifest/sentencepiece` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa sentencepiece
ls dists/8.0/*/ | grep '^sentencepiece-'
```

This writes `sentencepiece-<ver>-r0.tar.gz` (run time) and `sentencepiece-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add sentencepiece
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/sentencepiece-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/sentencepiece-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_sentencepiece`](../../tests/src/) links sentencepiece the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-sentencepiece`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-s-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-sentencepiece
/usr/local/bin/qnx-port-tests/test_sentencepiece
```

```
== sentencepiece ==
  ok   ...
PASS sentencepiece
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_sentencepiece` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_sentencepiece`](../../tests/src/) -- a program linked against sentencepiece the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - BPE model trained (vocabulary 64)
   - model loaded from its serialized proto
   - 64 pieces
   - <unk> <s> </s> are ids 0 1 2
   - \"the quick fox\" -> ▁the ▁qu ick ▁fox
   - ids 5 30 25 12
   - encode/decode round trip (4 texts, unseen words too)
   - an unseen word is split into several pieces
   - re-serialized model encodes the same
   - character model trained
   - character model: \"fox\" -> ▁ f o x

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | sentencepiece 0.2.1-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/sentencepiece-0.2.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | sentencepiece 0.2.1-r1 | ✅ PASS | 2026-11-03 | [log](../../tests/logs/aarch64le/sentencepiece-0.2.1-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sentencepiece 0.2.1-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/sentencepiece-0.2.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sentencepiece 0.2.1-r1 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/sentencepiece-0.2.1-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sentencepiece 0.2.1-r2 | ✅ PASS | 2026-12-22 | [log](../../tests/logs/8.0.6/aarch64le/sentencepiece-0.2.1-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sentencepiece 0.2.1-r3 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/aarch64le/sentencepiece-0.2.1-r3.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sentencepiece 0.2.3-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/sentencepiece-0.2.3-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | sentencepiece 0.2.1-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/sentencepiece-0.2.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | sentencepiece 0.2.1-r1 | ✅ PASS | 2026-11-03 | [log](../../tests/logs/x86_64/sentencepiece-0.2.1-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sentencepiece 0.2.1-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/sentencepiece-0.2.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sentencepiece 0.2.1-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/sentencepiece-0.2.1-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sentencepiece 0.2.1-r2 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/x86_64/sentencepiece-0.2.1-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sentencepiece 0.2.1-r3 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/x86_64/sentencepiece-0.2.1-r3.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sentencepiece 0.2.3-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/sentencepiece-0.2.3-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **0.2.3**. Kept from earlier: `0.2.1` ([recipe and patches](versions/0.2.1/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add sentencepiece=<version>`), sources in `ported/sentencepiece/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates sentencepiece`; port one with `scripts/port-update sentencepiece`.

<details><summary>recipe.sh</summary>

```bash
# sentencepiece: Google's unsupervised text tokenizer and detokenizer (BPE and
# unigram language-model subword units) -- libsentencepiece, its trainer
# library and the spm_train/spm_encode/spm_decode/spm_normalize/
# spm_export_vocab/spm_eval commands.
# QNX's branch (github.com/qnx-ports/sentencepiece, qnx-mediapipe-v0.10.26)
# only adapts v0.1.96 for MediaPipe's build; this port needs no QNX source
# changes (0.2.3 takes the byte order from abseil, not from <endian.h>).
#
# abseil, protobuf and FlatBuffers are the staged components instead of the
# copies sentencepiece can fetch and embed: libsentencepiece.so exports what
# it embeds, and a program that also uses protobuf or abseil would get two
# versions of the same symbols. ports/python3-sentencepiece is the same
# version and is updated together with this component.
VERSION=0.2.3; GIT=https://github.com/google/sentencepiece.git; REF=v0.2.3
# flatbuffers: headers only (the model converter of "SentencePiece Lite",
# which is part of libsentencepiece_train); nothing of it is linked.
DEPS="protobuf abseil flatbuffers"
BUILDSYS=cmake
# protobuf_generate_cpp() runs protoc on the build machine: the host protoc the
# protobuf recipe built (the version its generated code must match).
_host_protoc() { find "$BUILD_DIR/host/protobuf" -maxdepth 1 -name 'protoc*' -type f -perm -u+x | head -1; }
# The schema of the Lite model format is compiled on the build machine too,
# and the generated header refuses FlatBuffers headers of another version
# (FLATBUFFERS_VERSION_* static_assert): a flatc for the build machine, of the
# version the staged headers name, built once and kept in build/host.
_host_flatc() {
  local h="$STAGE_SYSROOT$PREFIX/include/flatbuffers/base.h" v
  v=$(sed -n 's/^#define FLATBUFFERS_VERSION_\(MAJOR\|MINOR\|REVISION\) \([0-9]*\).*/\2/p' "$h" | paste -sd. -)
  [ -n "$v" ] || { echo "no FlatBuffers version in $h: build ports/flatbuffers first" >&2; return 1; }
  local src="$SRC_DIR/flatbuffers-host-v$v" hb="$BUILD_DIR/host/flatbuffers-v$v"
  if [ ! -x "$hb/flatc" ]; then
    [ -f "$src/CMakeLists.txt" ] || { rm -rf "$src"; git clone -q --depth 1 -b "v$v" https://github.com/google/flatbuffers.git "$src" >&2 || return 1; }
    ( unset CC CXX CFLAGS CXXFLAGS LDFLAGS
      cmake -S "$src" -B "$hb" -G Ninja -DCMAKE_BUILD_TYPE=Release -DFLATBUFFERS_BUILD_TESTS=OFF \
        -DFLATBUFFERS_BUILD_FLATLIB=OFF -DFLATBUFFERS_BUILD_FLATHASH=OFF -DFLATBUFFERS_INSTALL=OFF >&2 &&
      cmake --build "$hb" -j"$(nproc)" --target flatc >&2 ) || return 1
  fi
  echo "$hb/flatc"
}
CMAKE_ARGS_EXTRA=(
  -DSPM_ENABLE_SHARED=ON -DSPM_ENABLE_TCMALLOC=OFF -DSPM_BUILD_TEST=OFF
  -DSPM_ABSL_PROVIDER=package -DSPM_PROTOBUF_PROVIDER=package
  # patches/0001: the staged FlatBuffers headers, no download at configure time.
  -DSPM_FLATBUFFERS_PROVIDER=package
  # lite/ builds static libraries and two tools that are not installed; the
  # Lite processor and converter are compiled into libsentencepiece_train
  # from src/ in any case.
  -DSPM_ENABLE_LITE=OFF
  # The SDP's compiler has no libgomp to link: the suffix-array code of the
  # trainer (libsais) runs single-threaded, as before.
  -DCMAKE_DISABLE_FIND_PACKAGE_OpenMP=ON
)
do_configure() {
  local flatc; flatc=$(_host_flatc) || return 1
  echo "using host flatc: $flatc ($("$flatc" --version 2>&1))"
  cmake -S "$S" -B "$B" -G Ninja -DCMAKE_TOOLCHAIN_FILE="$TOOLCHAIN_DIR/qnx-$QNX_ARCH.cmake" \
    -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$PREFIX" -DCMAKE_POLICY_VERSION_MINIMUM=3.5 \
    -Dabsl_DIR="$STAGE_SYSROOT$PREFIX/lib/cmake/absl" -DProtobuf_PROTOC_EXECUTABLE="$(_host_protoc)" \
    -DSPM_FLATC_EXECUTABLE="$flatc" "${CMAKE_ARGS_EXTRA[@]}"
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
