# fluent-bit 5.2.2

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/fluent/fluent-bit.git (tag `v5.2.2`) |
| Build system | CMake |
| QNX patches | 2 |
| Build dependencies | [`openssl`](../openssl/) [`c-ares`](../c-ares/) [`libyaml`](../libyaml/) |
| Run-time dependencies | [`c-ares`](../c-ares/) [`libyaml`](../libyaml/) [`openssl`](../openssl/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_fluent_bit`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `fluent-bit` (programs, shared libraries, run-time data) and `fluent-bit-dev` (headers, pkg-config/CMake files, static libraries; needs `fluent-bit`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`fluent-bit`](https://openqnx.github.io/oss/package/x86_64/fluent-bit.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/fluent-bit.html)) · [`fluent-bit-dev`](https://openqnx.github.io/oss/package/x86_64/fluent-bit-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/fluent-bit-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add fluent-bit` (dependencies come along); one version: `apk add fluent-bit=<version>` | `apk del fluent-bit` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install fluent-bit` (dependencies first) | `oss-get remove fluent-bit` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`fluent-bit-dev` the same way, by its own name (`apk add fluent-bit-dev`, `oss-get install fluent-bit-dev`, by hand with its own file and list `fluent-bit-dev.list`); remove it before `fluent-bit`, which it needs.

```sh
# on the QNX target, as root
apk add fluent-bit fluent-bit-dev
apk add qnx-test-fluent-bit && /usr/local/bin/qnx-port-tests/test_fluent_bit    # its on-target test, from tests-8.0.6-<arch>
apk del fluent-bit fluent-bit-dev qnx-test-fluent-bit
```

By hand (B-2), from the release `packages-8.0.6-<arch>`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/fluent-bit.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/fluent-bit.list
rm var/lib/manual/fluent-bit.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild fluent-bit` performs exactly the same steps (2–5) in one command.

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
./scripts/qnxbuild openssl c-ares libyaml
```

### 2. Get the upstream source

```bash
git clone --depth 1 -b v5.2.2 --recurse-submodules --shallow-submodules \
    https://github.com/fluent/fluent-bit.git src/fluent-bit
```

### 3. Apply the QNX patches

2 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/fluent-bit < ports/fluent-bit/patches/0001-snappy-qnx-endian.patch
patch -p1 -d src/fluent-bit < ports/fluent-bit/patches/0002-qnx-portability.patch
```

**[`0001-snappy-qnx-endian.patch`](patches/0001-snappy-qnx-endian.patch)** — QNX has no <endian.h>. The bundled snappy only needs htole16() and le32toh(), which QNX declares in <net/netbyte.h>; include that on QNX, as the file already does <sys/endian.h> on FreeBSD and <machine/endian.h> on macOS.

Touches: `lib/snappy-fef67ac/compat.h` · Upstream status: QNX-specific

**[`0002-qnx-portability.patch`](patches/0002-qnx-portability.patch)** — QNX portability fixes in fluent-bit and its bundled chunkio and monkey: (1) no <endian.h> -- flb_endian.h and chunkio's crc32.c take QNX's <net/netbyte.h> (htole16/le32toh/be64toh ...), crc32 its byte order from the compiler; (2) flb_coro.h and flb_output.h define an empty _XOPEN_SOURCE for macOS, which QNX's <sys/platform.h> rejects ('This version of XOPEN_SOURCE is not supported') -- not on QNX; (3) QNX's struct dirent has no d_type -- chunkio's scan asks fstatat() for the entry type; (4) no <fts.h> -- chunkio's recursive delete uses nftw(), the walk it already has for Emscripten; (5) monkey includes the Linux-only <sys/syscall.h> for gettid, used only under __linux__; (6) no SO_PEERCRED / struct ucred -- the Unix-socket peer pid is reported unavailable, as on macOS and FreeBSD.

Touches: `include/fluent-bit/flb_coro.h`, `include/fluent-bit/flb_endian.h`, `include/fluent-bit/flb_output.h`, `lib/chunkio/deps/crc32/crc32.c`, `lib/chunkio/src/cio_scan.c`, `lib/chunkio/src/cio_utils.c` … · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/fluent-bit -B build/$QNX_ARCH/fluent-bit -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DBUILD_TESTING=OFF \
      -DFLB_RELEASE=Yes \
      -DFLB_DEBUG=No \
      -DFLB_EXAMPLES=No \
      -DFLB_SHARED_LIB=No \
      -DFLB_EVENT_LOOP_POLL=Yes \
      -DFLB_LUAJIT=No \
      -DFLB_WASM=No \
      -DFLB_KAFKA=No \
      -DFLB_PROXY_GO=No \
      -DFLB_ZIG=No \
      -DFLB_INOTIFY=No \
      -DFLB_BACKTRACE=No \
      -DFLB_JEMALLOC=No \
      -DFLB_USE_SIMDUTF=No \
      -DFLB_UNICODE_ENCODER=No \
      -DFLB_TLS=Yes \
      -DFLB_PREFER_SYSTEM_LIB_CARES=Yes \
      -DFLB_IN_SERIAL=No \
      -DFLB_TESTS_RUNTIME=No \
      -DFLB_TESTS_INTERNAL=No
cmake --build build/$QNX_ARCH/fluent-bit -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/fluent-bit
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- fluent-bit: log and metrics processor and forwarder (inputs: tail, syslog, TCP, HTTP, CPU/memory ...; outputs: HTTP, Elasticsearch/OpenSearch, Loki, Prometheus, file, stdout ...). Ported by request; see ports/fluent-bit/README.md.
- OpenSSL for TLS; c-ares (DNS) from its own port, which carries the QNX epoll fix the bundled copy lacks (FLB_PREFER_SYSTEM_LIB_CARES). The other libraries it uses (msgpack, monkey, nghttp2, sqlite, zstd, ...) are bundled with it and linked in statically. libyaml (YAML configuration files) is not bundled: it comes from its own port.
- FLB_EVENT_LOOP_POLL: the epoll backend needs EPOLLONESHOT-style flags QNX's epoll lacks; poll() is the portable backend. Off, as not on QNX or not needed: LuaJIT scripting (the bundled LuaJIT build runs a host buildvm), WASM, Kafka (librdkafka), Go plugins, Zig, inotify (in_tail then polls with stat()), backtraces (libbacktrace), jemalloc, the examples and the shared library (the program is the port). in_serial is off: it is written for Linux termios (CRTSCTS, B230400 and up), which QNX spells differently (IHFLOW/OHFLOW). FLB_USE_SIMDUTF=No: the bundled simdutf's x86 AVX2 kernels do not build with QNX's compiler setup; only the UTF-16 encoder needs it.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH fluent-bit`.

### 5. What it installs

216 files under `/usr/local`, 1 programs, 211 headers.

```
/usr/local/bin/fluent-bit
```

The complete list is `stage/<arch>/.manifest/fluent-bit` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa fluent-bit
ls dists/8.0/*/ | grep '^fluent-bit-'
```

This writes `fluent-bit-<ver>-r0.tar.gz` (run time) and `fluent-bit-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add fluent-bit
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/fluent-bit-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/fluent-bit-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_fluent_bit`](../../tests/src/) links fluent-bit the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-fluent-bit`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-fluent-bit
/usr/local/bin/qnx-port-tests/test_fluent_bit
```

```
== fluent-bit ==
  ok   ...
PASS fluent-bit
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_fluent_bit` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_fluent_bit`](../../tests/src/) -- a program linked against fluent-bit the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - version 5.2.2
   - --help lists the options
   - dummy input: 3 records
   - modify filter added os=QNX
   - tail + grep: the 2 ERROR lines
   - INFO lines filtered out

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | fluent-bit 5.2.1-r0 | ✅ PASS | 2026-12-07 | [log](../../tests/logs/8.0.6/aarch64le/fluent-bit-5.2.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | fluent-bit 5.2.2-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/aarch64le/fluent-bit-5.2.2-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | fluent-bit 5.2.2-r1 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/aarch64le/fluent-bit-5.2.2-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | fluent-bit 5.2.1-r0 | ✅ PASS | 2026-12-07 | [log](../../tests/logs/8.0.6/x86_64/fluent-bit-5.2.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | fluent-bit 5.2.2-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/x86_64/fluent-bit-5.2.2-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | fluent-bit 5.2.2-r1 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/x86_64/fluent-bit-5.2.2-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **5.2.2**. Kept from earlier: `5.2.1` ([recipe and patches](versions/5.2.1/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add fluent-bit=<version>`), sources in `ported/fluent-bit/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates fluent-bit`; port one with `scripts/port-update fluent-bit`.

<details><summary>recipe.sh</summary>

```bash
# fluent-bit: log and metrics processor and forwarder (inputs: tail, syslog, TCP, HTTP, CPU/memory ...; outputs: HTTP, Elasticsearch/OpenSearch, Loki, Prometheus, file, stdout ...). Ported by request; see ports/fluent-bit/README.md.
VERSION=5.2.2; GIT=https://github.com/fluent/fluent-bit.git; REF=v5.2.2
# OpenSSL for TLS; c-ares (DNS) from its own port, which carries the QNX
# epoll fix the bundled copy lacks (FLB_PREFER_SYSTEM_LIB_CARES). The other
# libraries it uses (msgpack, monkey, nghttp2, sqlite, zstd, ...) are bundled
# with it and linked in statically. libyaml (YAML configuration files) is
# not bundled: it comes from its own port.
DEPS="openssl c-ares libyaml"
BUILDSYS=cmake
# FLB_EVENT_LOOP_POLL: the epoll backend needs EPOLLONESHOT-style flags QNX's
# epoll lacks; poll() is the portable backend.
# Off, as not on QNX or not needed: LuaJIT scripting (the bundled LuaJIT
# build runs a host buildvm), WASM, Kafka (librdkafka), Go plugins, Zig,
# inotify (in_tail then polls with stat()), backtraces (libbacktrace),
# jemalloc, the examples and the shared library (the program is the port).
# in_serial is off: it is written for Linux termios (CRTSCTS, B230400 and
# up), which QNX spells differently (IHFLOW/OHFLOW).
# FLB_USE_SIMDUTF=No: the bundled simdutf's x86 AVX2 kernels do not build
# with QNX's compiler setup; only the UTF-16 encoder needs it.
CMAKE_ARGS_EXTRA=( -DBUILD_TESTING=OFF -DFLB_RELEASE=Yes -DFLB_DEBUG=No -DFLB_EXAMPLES=No -DFLB_SHARED_LIB=No
                   -DFLB_EVENT_LOOP_POLL=Yes -DFLB_LUAJIT=No -DFLB_WASM=No -DFLB_KAFKA=No -DFLB_PROXY_GO=No
                   -DFLB_ZIG=No -DFLB_INOTIFY=No -DFLB_BACKTRACE=No -DFLB_JEMALLOC=No -DFLB_USE_SIMDUTF=No
                   -DFLB_UNICODE_ENCODER=No -DFLB_TLS=Yes -DFLB_PREFER_SYSTEM_LIB_CARES=Yes -DFLB_IN_SERIAL=No -DFLB_TESTS_RUNTIME=No -DFLB_TESTS_INTERNAL=No )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
