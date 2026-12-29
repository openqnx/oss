# thrift 0.25.0

> Cross-language RPC and serialization framework: C++ library and compiler

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/apache/thrift.git (tag `v0.25.0`) |
| Build system | CMake |
| QNX patches | 0 |
| Build dependencies | [`boost`](../boost/) [`openssl`](../openssl/) [`zlib`](../zlib/) [`libevent`](../libevent/) |
| Run-time dependencies | [`libevent`](../libevent/) [`openssl`](../openssl/) [`zlib`](../zlib/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_thrift`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `thrift` (programs, shared libraries, run-time data) and `thrift-dev` (headers, pkg-config/CMake files, static libraries; needs `thrift`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`thrift`](https://openqnx.github.io/oss/package/x86_64/thrift.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/thrift.html)) · [`thrift-dev`](https://openqnx.github.io/oss/package/x86_64/thrift-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/thrift-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add thrift` (dependencies come along); one version: `apk add thrift=<version>` | `apk del thrift` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install thrift` (dependencies first) | `oss-get remove thrift` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`thrift-dev` the same way, by its own name (`apk add thrift-dev`, `oss-get install thrift-dev`, by hand with its own file and list `thrift-dev.list`); remove it before `thrift`, which it needs.

```sh
# on the QNX target, as root
apk add thrift thrift-dev
apk add qnx-test-thrift && /usr/local/bin/qnx-port-tests/test_thrift    # its on-target test, from tests-8.0.6-<arch>-s-z
apk del thrift thrift-dev qnx-test-thrift
```

By hand (B-2), from the release `packages-8.0.6-<arch>-s-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-s-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/thrift.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/thrift.list
rm var/lib/manual/thrift.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild thrift` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (10 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild boost openssl zlib libevent
```

<details><summary>Full build chain (10)</summary>

[`boost`](../boost/) [`bzip2`](../bzip2/) [`gettext`](../gettext/) [`libevent`](../libevent/) [`libiconv`](../libiconv/) [`libunistring`](../libunistring/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`xz`](../xz/) [`zlib`](../zlib/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b v0.25.0 --recurse-submodules --shallow-submodules \
    https://github.com/apache/thrift.git src/thrift
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/thrift -B build/$QNX_ARCH/thrift -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DBISON_EXECUTABLE=/usr/bin/bison \
      -DBUILD_SHARED_LIBS=ON \
      -DBUILD_COMPILER=ON \
      -DBUILD_LIBRARIES=ON \
      -DBUILD_TESTING=OFF \
      -DBUILD_TUTORIALS=OFF \
      -DWITH_CPP=ON \
      -DWITH_ZLIB=ON \
      -DWITH_LIBEVENT=ON \
      -DWITH_OPENSSL=ON \
      -DWITH_C_GLIB=OFF \
      -DWITH_JAVA=OFF \
      -DWITH_JAVASCRIPT=OFF \
      -DWITH_NODEJS=OFF \
      -DWITH_PYTHON=OFF \
      -DWITH_QT5=OFF
cmake --build build/$QNX_ARCH/thrift -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/thrift
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- Apache Thrift: an interface definition language and RPC framework -- the compiler (thrift) turns a .thrift file into client, server and data type code, and the C++ run-time library (libthrift) carries the protocols (binary, compact, JSON), the transports (socket, TLS, framed, buffered, zlib, memory, file) and the servers the generated code uses. Apache Parquet's file metadata is Thrift's compact protocol, which is what Apache Arrow links libthrift for. The C++ library with its zlib (libthriftz) and libevent (libthriftnb: the non-blocking server) companions and the compiler, which generates the code for every language it knows; the other languages' run-time libraries are not built.
- The compiler's CMake file passes --file-prefix-map to bison, an option of bison 3.7 and later; the SDP's host tools, first in the search path, have bison 3.4. The build machine's own bison is named instead.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH thrift`.

### 5. What it installs

118 files under `/usr/local`: 6 shared-library entries, 1 programs, 99 headers.

```
/usr/local/lib/libthrift.so
/usr/local/lib/libthrift.so.0.25.0
/usr/local/lib/libthriftnb.so
/usr/local/lib/libthriftnb.so.0.25.0
/usr/local/lib/libthriftz.so
/usr/local/lib/libthriftz.so.0.25.0
/usr/local/bin/thrift
```

The complete list is `stage/<arch>/.manifest/thrift` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa thrift
ls dists/8.0/*/ | grep '^thrift-'
```

This writes `thrift-<ver>-r0.tar.gz` (run time) and `thrift-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add thrift
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/thrift-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/thrift-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_thrift`](../../tests/src/) links thrift the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-thrift`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-s-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-thrift
/usr/local/bin/qnx-port-tests/test_thrift
```

```
== thrift ==
  ok   ...
PASS thrift
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_thrift` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_thrift`](../../tests/src/) -- a program linked against thrift the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - version 0.25.0
   - binary protocol: i32, i64, i16, byte, bool, double and string bytes
   - binary protocol: the values read back
   - binary protocol: strict message header of call ping, sequence 7
   - binary protocol: the message header reads back
   - compact protocol: zigzag varints 1, -1, 300, -2147483649 and a string
   - compact protocol: field headers with deltas, a boolean in the header, a long form id
   - compact protocol: message header of reply add, sequence 3
   - JSON protocol: {\"1\":{\"i32\":42},\"2\":{\"str\":\"a\\\"b\"}}
   - a struct of 9 fields (all basic types, a list, a map) survives the binary protocol
   - ... the compact protocol
   - ... the JSON protocol
   - compact is the smallest encoding, JSON the largest
   - a truncated buffer: TTransportException END_OF_FILE
   - a message with protocol version 2: TProtocolException BAD_VERSION
   - framed transport: each flush is a 4-byte length and the data
   - framed transport: the frames read back
   - zlib transport: 440000 bytes come back, checksum verified
   - zlib transport: repetitive data shrinks by more than 50 times
   - a server socket listens on a port the system chose
   - a call add(1200, 34) over TSocket/TServerSocket: reply 1234, sequence 41
   - the server sees the client close the connection
   - a read on a silent connection: TTransportException TIMED_OUT after 300 ms
   - connecting to the closed port: TTransportException NOT_OPEN
   - the compiler bin/thrift is installed
   - ... and 4 more

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | thrift 0.25.0-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/thrift-0.25.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | thrift 0.25.0-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/thrift-0.25.0-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **0.25.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add thrift=<version>`), sources in `ported/thrift/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates thrift`; port one with `scripts/port-update thrift`.

<details><summary>recipe.sh</summary>

```bash
# Apache Thrift: an interface definition language and RPC framework -- the
# compiler (thrift) turns a .thrift file into client, server and data type
# code, and the C++ run-time library (libthrift) carries the protocols
# (binary, compact, JSON), the transports (socket, TLS, framed, buffered,
# zlib, memory, file) and the servers the generated code uses. Apache
# Parquet's file metadata is Thrift's compact protocol, which is what Apache
# Arrow links libthrift for.
# The C++ library with its zlib (libthriftz) and libevent (libthriftnb:
# the non-blocking server) companions and the compiler, which generates the
# code for every language it knows; the other languages' run-time libraries
# are not built.
VERSION=0.25.0; GIT=https://github.com/apache/thrift.git; REF=v0.25.0
DEPS="boost openssl zlib libevent"
# The compiler's CMake file passes --file-prefix-map to bison, an option of
# bison 3.7 and later; the SDP's host tools, first in the search path, have
# bison 3.4. The build machine's own bison is named instead.
CMAKE_ARGS_EXTRA=(
  -DBISON_EXECUTABLE=/usr/bin/bison
  -DBUILD_SHARED_LIBS=ON
  -DBUILD_COMPILER=ON -DBUILD_LIBRARIES=ON
  # The tests and tutorials run the compiler that is being built.
  -DBUILD_TESTING=OFF -DBUILD_TUTORIALS=OFF
  -DWITH_CPP=ON -DWITH_ZLIB=ON -DWITH_LIBEVENT=ON -DWITH_OPENSSL=ON
  -DWITH_C_GLIB=OFF -DWITH_JAVA=OFF -DWITH_JAVASCRIPT=OFF -DWITH_NODEJS=OFF
  -DWITH_PYTHON=OFF -DWITH_QT5=OFF
)
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
