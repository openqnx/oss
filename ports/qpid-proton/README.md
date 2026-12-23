# qpid-proton 0.41.1

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/apache/qpid-proton.git (tag `0.41.1`) |
| Build system | CMake |
| QNX patches | 0 |
| Build dependencies | [`libuv`](../libuv/) [`openssl`](../openssl/) |
| Run-time dependencies | [`jsoncpp`](../jsoncpp/) [`libuv`](../libuv/) [`openssl`](../openssl/) [`opentelemetry-cpp`](../opentelemetry-cpp/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_qpid_proton`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `qpid-proton` (programs, shared libraries, run-time data) and `qpid-proton-dev` (headers, pkg-config/CMake files, static libraries; needs `qpid-proton`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`qpid-proton`](https://openqnx.github.io/oss/package/x86_64/qpid-proton.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/qpid-proton.html)) · [`qpid-proton-dev`](https://openqnx.github.io/oss/package/x86_64/qpid-proton-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/qpid-proton-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add qpid-proton` (dependencies come along); one version: `apk add qpid-proton=<version>` | `apk del qpid-proton` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install qpid-proton` (dependencies first) | `oss-get remove qpid-proton` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`qpid-proton-dev` the same way, by its own name (`apk add qpid-proton-dev`, `oss-get install qpid-proton-dev`, by hand with its own file and list `qpid-proton-dev.list`); remove it before `qpid-proton`, which it needs.

```sh
# on the QNX target, as root
apk add qpid-proton qpid-proton-dev
apk add qnx-test-qpid-proton && /usr/local/bin/qnx-port-tests/test_qpid_proton    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del qpid-proton qpid-proton-dev qnx-test-qpid-proton
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/qpid-proton.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/qpid-proton.list
rm var/lib/manual/qpid-proton.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild qpid-proton` performs exactly the same steps (2–5) in one command.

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
./scripts/qnxbuild libuv openssl
```

### 2. Get the upstream source

```bash
git clone --depth 1 -b 0.41.1 --recurse-submodules --shallow-submodules \
    https://github.com/apache/qpid-proton.git src/qpid-proton
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/qpid-proton -B build/$QNX_ARCH/qpid-proton -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DBUILD_TESTING=OFF \
      -DENABLE_LINKTIME_OPTIMIZATION=OFF \
      -DPROACTOR=libuv \
      -DSSL_IMPL=openssl \
      -DSASL_IMPL=none \
      -DBUILD_BINDINGS=cpp \
      -DBUILD_EXAMPLES=OFF \
      -DENABLE_WARNING_ERROR=OFF \
      -DENABLE_FUZZ_TESTING=OFF \
      -DENABLE_BENCHMARKS=OFF
cmake --build build/$QNX_ARCH/qpid-proton -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/qpid-proton
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- qpid-proton: AMQP 1.0 messaging library (C core and C++ API) with the proactor I/O framework. Ported by request; see ports/qpid-proton/README.md.
- libuv: the proactor (connections, timers, listeners). Proton's epoll proactor rearms every event with EPOLLONESHOT, which QNX's epoll does not implement; the libuv proactor is the portable one. OpenSSL: TLS for AMQPS.
- ENABLE_LINKTIME_OPTIMIZATION=OFF: on by default, and CMake refuses it for qcc ("doesn't support IPO for current compiler"). Only the C++ binding (no Python, Ruby or Go); no Cyrus SASL (not ported), Proton's built-in ANONYMOUS/PLAIN/EXTERNAL mechanisms remain. The command line tools are kept, the examples are not installed.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH qpid-proton`.

### 5. What it installs

239 files under `/usr/local`: 12 shared-library entries, 111 headers.

```
/usr/local/lib/libqpid-proton-core.so
/usr/local/lib/libqpid-proton-core.so.10
/usr/local/lib/libqpid-proton-core.so.10.16.0
/usr/local/lib/libqpid-proton-cpp.so
/usr/local/lib/libqpid-proton-cpp.so.12
/usr/local/lib/libqpid-proton-cpp.so.12.14.0
/usr/local/lib/libqpid-proton-proactor.so
/usr/local/lib/libqpid-proton-proactor.so.1
/usr/local/lib/libqpid-proton-proactor.so.1.11.0
/usr/local/lib/libqpid-proton.so
/usr/local/lib/libqpid-proton.so.11
/usr/local/lib/libqpid-proton.so.11.19.0
```

The complete list is `stage/<arch>/.manifest/qpid-proton` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa qpid-proton
ls dists/8.0/*/ | grep '^qpid-proton-'
```

This writes `qpid-proton-<ver>-r0.tar.gz` (run time) and `qpid-proton-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add qpid-proton
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/qpid-proton-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/qpid-proton-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_qpid_proton`](../../tests/src/) links qpid-proton the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-qpid-proton`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-qpid-proton
/usr/local/bin/qnx-port-tests/test_qpid_proton
```

```
== qpid-proton ==
  ok   ...
PASS qpid-proton
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_qpid_proton` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_qpid_proton`](../../tests/src/) -- a program linked against qpid-proton the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - pn_message_encode
   - pn_message_decode
   - body double 21.5
   - subject
   - application property unit=C
   - a free loopback port
   - message sent
   - message received with body, subject, property
   - delivery accepted

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | qpid-proton 0.41.1-r0 | ✅ PASS | 2026-12-07 | [log](../../tests/logs/8.0.6/aarch64le/qpid-proton-0.41.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | qpid-proton 0.41.1-r1 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/qpid-proton-0.41.1-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | qpid-proton 0.41.1-r0 | ✅ PASS | 2026-12-07 | [log](../../tests/logs/8.0.6/x86_64/qpid-proton-0.41.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | qpid-proton 0.41.1-r1 | ✅ PASS | 2026-12-23 | [log](../../tests/logs/8.0.6/x86_64/qpid-proton-0.41.1-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **0.41.1**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add qpid-proton=<version>`), sources in `ported/qpid-proton/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates qpid-proton`; port one with `scripts/port-update qpid-proton`.

<details><summary>recipe.sh</summary>

```bash
# qpid-proton: AMQP 1.0 messaging library (C core and C++ API) with the proactor I/O framework. Ported by request; see ports/qpid-proton/README.md.
VERSION=0.41.1; GIT=https://github.com/apache/qpid-proton.git; REF=0.41.1
# libuv: the proactor (connections, timers, listeners). Proton's epoll proactor
# rearms every event with EPOLLONESHOT, which QNX's epoll does not implement;
# the libuv proactor is the portable one. OpenSSL: TLS for AMQPS.
DEPS="libuv openssl"
BUILDSYS=cmake
# ENABLE_LINKTIME_OPTIMIZATION=OFF: on by default, and CMake refuses it for qcc
# ("doesn't support IPO for current compiler").
# Only the C++ binding (no Python, Ruby or Go); no Cyrus SASL (not ported),
# Proton's built-in ANONYMOUS/PLAIN/EXTERNAL mechanisms remain. The command
# line tools are kept, the examples are not installed.
CMAKE_ARGS_EXTRA=( -DBUILD_TESTING=OFF -DENABLE_LINKTIME_OPTIMIZATION=OFF -DPROACTOR=libuv
                   -DSSL_IMPL=openssl -DSASL_IMPL=none -DBUILD_BINDINGS=cpp -DBUILD_EXAMPLES=OFF
                   -DENABLE_WARNING_ERROR=OFF -DENABLE_FUZZ_TESTING=OFF -DENABLE_BENCHMARKS=OFF )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
