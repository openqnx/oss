# nanopb 0.4.9.3

> Protocol Buffers runtime in plain C for small systems, with its code generator

**🟡 Runtime-standalone** — Needs other components **to build** (listed below), but what it installs runs on the target **on its own**.

| | |
|---|---|
| Upstream | https://github.com/nanopb/nanopb.git (tag `nanopb-0.4.9.3`) |
| Build system | CMake |
| QNX patches | 0 |
| Build dependencies | [`protobuf`](../protobuf/) [`python3`](../python3/) [`python3-protobuf`](../python3-protobuf/) |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_nanopb`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `nanopb` (programs, shared libraries, run-time data) and `nanopb-dev` (headers, pkg-config/CMake files, static libraries; needs `nanopb`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`nanopb`](https://openqnx.github.io/oss/package/x86_64/nanopb.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/nanopb.html)) · [`nanopb-dev`](https://openqnx.github.io/oss/package/x86_64/nanopb-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/nanopb-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add nanopb` (dependencies come along); one version: `apk add nanopb=<version>` | `apk del nanopb` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install nanopb` (dependencies first) | `oss-get remove nanopb` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`nanopb-dev` the same way, by its own name (`apk add nanopb-dev`, `oss-get install nanopb-dev`, by hand with its own file and list `nanopb-dev.list`); remove it before `nanopb`, which it needs.

```sh
# on the QNX target, as root
apk add nanopb nanopb-dev
apk add qnx-test-nanopb && /usr/local/bin/qnx-port-tests/test_nanopb    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del nanopb nanopb-dev qnx-test-nanopb
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/nanopb.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/nanopb.list
rm var/lib/manual/nanopb.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild nanopb` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (18 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild protobuf python3 python3-protobuf
```

<details><summary>Full build chain (18)</summary>

[`abseil`](../abseil/) [`bzip2`](../bzip2/) [`expat`](../expat/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libunistring`](../libunistring/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`protobuf`](../protobuf/) [`python3`](../python3/) [`python3-protobuf`](../python3-protobuf/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b nanopb-0.4.9.3 --recurse-submodules --shallow-submodules \
    https://github.com/nanopb/nanopb.git src/nanopb
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/nanopb; B=build/$QNX_ARCH/nanopb; mkdir -p $B
```

```bash
do_configure() {
  local protoc="$BUILD_DIR/host/protobuf/protoc"
  [ -x "$protoc" ] || { echo "host protoc missing: build the protobuf component first ($protoc)"; return 1; }
  cmake -S "$S" -B "$B" -G Ninja \
    -DCMAKE_TOOLCHAIN_FILE="$TOOLCHAIN_DIR/qnx-$QNX_ARCH.cmake" \
    -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$PREFIX" \
    -DCMAKE_POLICY_VERSION_MINIMUM=3.5 \
    -DBUILD_SHARED_LIBS=ON -DBUILD_STATIC_LIBS=ON \
    -Dnanopb_BUILD_RUNTIME=ON -Dnanopb_BUILD_GENERATOR=ON \
    -Dnanopb_PROTOC_PATH="$protoc" \
    -Dnanopb_PYTHON_INSTDIR_OVERRIDE="$PREFIX/lib/python$QNX_PYV/site-packages"
}
```

```bash
do_build() { cmake --build "$B" -j"$(nproc)"; }
```

```bash
do_install() {
  DESTDIR="$STAGE" cmake --install "$B" || return 1
  local f
  for f in nanopb_generator nanopb_generator.py protoc-gen-nanopb; do
    sed -i "1s|^#!.*|#!$PREFIX/bin/python3 -B|" "$STAGE$PREFIX/bin/$f" || return 1
  done || return 1
  # nanopb.proto imports it, and upstream's CMake files leave it out: protoc finds
  # it beside nanopb.proto (the protobuf package has the .proto files in its -dev part).
  f=generator/proto/google/protobuf/descriptor.proto
  install -Dm644 "$S/$f" "$STAGE$PREFIX/lib/python$QNX_PYV/site-packages/nanopb/$f"
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- nanopb: Protocol Buffers for small systems in plain C -- the runtime (pb_encode, pb_decode, pb_common: a few kilobytes, no dynamic memory unless asked for) and the generator that turns a .proto file into the .pb.c/.pb.h descriptors the runtime works from. Microcontroller firmware speaks it; with this the QNX side of such a link uses the same generated code. Built: libprotobuf-nanopb (shared and static), the headers in include/nanopb, the CMake package, and the generator -- the Python module nanopb.generator with the commands nanopb_generator and protoc-gen-nanopb (the protoc plugin behind "protoc --nanopb_out="). The generator is Python: it needs python3 with the protobuf module (ports/python3-protobuf) and runs protoc (ports/protobuf) to parse .proto files, on the target as on any other machine.
- Not linked: the generator imports google.protobuf and starts protoc.
- nanopb_pb2.py (the generator's own options, nanopb.proto) is generated during the build by protoc, which must run on the build machine and be the release of the target's protobuf runtime (gencode is refused by an older runtime): the protobuf recipe's host protoc. nanopb_PYTHON_INSTDIR_OVERRIDE: the module goes to the target's site-packages (relative to the prefix); without it CMake asks the build machine's Python for its own directory.
- The three commands start with "#!/usr/bin/env python3"; the target's Python is $PREFIX/bin/python3. -B: protoc-gen-nanopb and nanopb_generator import the nanopb_generator.py next to them, and Python would otherwise leave a __pycache__ directory in $PREFIX/bin that no package owns.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH nanopb`.

### 5. What it installs

22 files under `/usr/local`: 2 shared-library entries, 3 programs, 4 headers.

```
/usr/local/lib/libprotobuf-nanopb.so
/usr/local/lib/libprotobuf-nanopb.so.0
/usr/local/bin/nanopb_generator
/usr/local/bin/nanopb_generator.py
/usr/local/bin/protoc-gen-nanopb
```

The complete list is `stage/<arch>/.manifest/nanopb` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa nanopb
ls dists/8.0/*/ | grep '^nanopb-'
```

This writes `nanopb-<ver>-r0.tar.gz` (run time) and `nanopb-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add nanopb
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/nanopb-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/nanopb-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_nanopb`](../../tests/src/) links nanopb the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-nanopb`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-nanopb
/usr/local/bin/qnx-port-tests/test_nanopb
```

```
== nanopb ==
  ok   ...
PASS nanopb
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_nanopb` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_nanopb`](../../tests/src/) -- a program linked against nanopb the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - Point{x=-1,y=150} encodes to 08 01 10 ac 02 (zigzag varints)
   - pb_get_encoded_size is 5; the generated maximum is 12
   - and decodes back
   - proto3 default values are not written (empty message)
   - varint 150, packed repeated uint32 {1,2,3,300}, fixed32 and sfixed64 little endian
   - a message with every field kind encodes
   - pb_get_encoded_size agrees with the bytes written
   - and decodes
   - uint32, sint64, double, float, bool and enum values
   - string and bytes (with 0x00 and 0xff)
   - submessage
   - repeated scalar
   - repeated submessage
   - fixed32 and sfixed64
   - oneof holds the submessage alternative
   - an optional field set to 0 is present after decoding
   - callback field: the decoder's callback received the string
   - a field the message does not know is skipped
   - truncated input is refused
   - a 4 byte output buffer: \"stream full\"
   - a 30 character string for a 24 byte field: \"string overflow\"
   - oneof code=77 encodes to 70 4d
   - and decodes; absent optional fields are not present
   - two delimited messages are written (the first has length 4)
   - and read back one after the other
   - ... and 8 more

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | nanopb 0.4.9.3-r0 | ❌ FAIL | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/nanopb-0.4.9.3-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | nanopb 0.4.9.3-r1 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/nanopb-0.4.9.3-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | nanopb 0.4.9.3-r0 | ❌ FAIL | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/nanopb-0.4.9.3-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | nanopb 0.4.9.3-r1 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/nanopb-0.4.9.3-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **0.4.9.3**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add nanopb=<version>`), sources in `ported/nanopb/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates nanopb`; port one with `scripts/port-update nanopb`.

<details><summary>recipe.sh</summary>

```bash
# nanopb: Protocol Buffers for small systems in plain C -- the runtime
# (pb_encode, pb_decode, pb_common: a few kilobytes, no dynamic memory unless
# asked for) and the generator that turns a .proto file into the .pb.c/.pb.h
# descriptors the runtime works from. Microcontroller firmware speaks it;
# with this the QNX side of such a link uses the same generated code.
#
# Built: libprotobuf-nanopb (shared and static), the headers in
# include/nanopb, the CMake package, and the generator -- the Python module
# nanopb.generator with the commands nanopb_generator and protoc-gen-nanopb
# (the protoc plugin behind "protoc --nanopb_out=").
# The generator is Python: it needs python3 with the protobuf module
# (ports/python3-protobuf) and runs protoc (ports/protobuf) to parse .proto
# files, on the target as on any other machine.
VERSION=0.4.9.3; GIT=https://github.com/nanopb/nanopb.git; REF=nanopb-0.4.9.3
DEPS="protobuf python3 python3-protobuf"
# Not linked: the generator imports google.protobuf and starts protoc.
RUNTIME_DEPS="python3 python3-protobuf protobuf"
BUILDSYS=cmake
source "$WS/scripts/lib/pywheel.sh"   # QNX_PYV, the target's Python version
# nanopb_pb2.py (the generator's own options, nanopb.proto) is generated
# during the build by protoc, which must run on the build machine and be the
# release of the target's protobuf runtime (gencode is refused by an older
# runtime): the protobuf recipe's host protoc.
# nanopb_PYTHON_INSTDIR_OVERRIDE: the module goes to the target's
# site-packages (relative to the prefix); without it CMake asks the build
# machine's Python for its own directory.
do_configure() {
  local protoc="$BUILD_DIR/host/protobuf/protoc"
  [ -x "$protoc" ] || { echo "host protoc missing: build the protobuf component first ($protoc)"; return 1; }
  cmake -S "$S" -B "$B" -G Ninja \
    -DCMAKE_TOOLCHAIN_FILE="$TOOLCHAIN_DIR/qnx-$QNX_ARCH.cmake" \
    -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$PREFIX" \
    -DCMAKE_POLICY_VERSION_MINIMUM=3.5 \
    -DBUILD_SHARED_LIBS=ON -DBUILD_STATIC_LIBS=ON \
    -Dnanopb_BUILD_RUNTIME=ON -Dnanopb_BUILD_GENERATOR=ON \
    -Dnanopb_PROTOC_PATH="$protoc" \
    -Dnanopb_PYTHON_INSTDIR_OVERRIDE="$PREFIX/lib/python$QNX_PYV/site-packages"
}
do_build() { cmake --build "$B" -j"$(nproc)"; }
# The three commands start with "#!/usr/bin/env python3"; the target's Python
# is $PREFIX/bin/python3. -B: protoc-gen-nanopb and nanopb_generator import
# the nanopb_generator.py next to them, and Python would otherwise leave a
# __pycache__ directory in $PREFIX/bin that no package owns.
do_install() {
  DESTDIR="$STAGE" cmake --install "$B" || return 1
  local f
  for f in nanopb_generator nanopb_generator.py protoc-gen-nanopb; do
    sed -i "1s|^#!.*|#!$PREFIX/bin/python3 -B|" "$STAGE$PREFIX/bin/$f" || return 1
  done || return 1
  # nanopb.proto imports it, and upstream's CMake files leave it out: protoc finds
  # it beside nanopb.proto (the protobuf package has the .proto files in its -dev part).
  f=generator/proto/google/protobuf/descriptor.proto
  install -Dm644 "$S/$f" "$STAGE$PREFIX/lib/python$QNX_PYV/site-packages/nanopb/$f"
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
