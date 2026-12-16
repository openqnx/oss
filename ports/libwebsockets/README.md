# libwebsockets 5.1.0

> Lightweight C library for HTTP, WebSocket and MQTT clients and servers

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/warmcat/libwebsockets.git (tag `v5.1.0`) |
| Build system | CMake |
| QNX patches | 2 |
| Build dependencies | [`openssl`](../openssl/) [`zlib`](../zlib/) |
| Run-time dependencies | [`openssl`](../openssl/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_libwebsockets`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `libwebsockets` (programs, shared libraries, run-time data) and `libwebsockets-dev` (headers, pkg-config/CMake files, static libraries; needs `libwebsockets`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`libwebsockets`](https://openqnx.github.io/oss/package/x86_64/libwebsockets.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libwebsockets.html)) · [`libwebsockets-dev`](https://openqnx.github.io/oss/package/x86_64/libwebsockets-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libwebsockets-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add libwebsockets` (dependencies come along); one version: `apk add libwebsockets=<version>` | `apk del libwebsockets` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install libwebsockets` (dependencies first) | `oss-get remove libwebsockets` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`libwebsockets-dev` the same way, by its own name (`apk add libwebsockets-dev`, `oss-get install libwebsockets-dev`, by hand with its own file and list `libwebsockets-dev.list`); remove it before `libwebsockets`, which it needs.

```sh
# on the QNX target, as root
apk add libwebsockets libwebsockets-dev
apk add qnx-test-libwebsockets && /usr/local/bin/qnx-port-tests/test_libwebsockets    # its on-target test, from tests-8.0.6-<arch>-l
apk del libwebsockets libwebsockets-dev qnx-test-libwebsockets
```

By hand (B-2), from the release `packages-8.0.6-<arch>-l`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-l/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/libwebsockets.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/libwebsockets.list
rm var/lib/manual/libwebsockets.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild libwebsockets` performs exactly the same steps (2–5) in one command.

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
./scripts/qnxbuild openssl zlib
```

### 2. Get the upstream source

```bash
git clone --depth 1 -b v5.1.0 --recurse-submodules --shallow-submodules \
    https://github.com/warmcat/libwebsockets.git src/libwebsockets
```

### 3. Apply the QNX patches

2 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/libwebsockets < ports/libwebsockets/patches/0001-qnx-diskcache-no-d-type.patch
patch -p1 -d src/libwebsockets < ports/libwebsockets/patches/0002-qnx-stub-no-sa-restart.patch
```

**[`0001-qnx-diskcache-no-d-type.patch`](patches/0001-qnx-diskcache-no-d-type.patch)** — libwebsockets: QNX has no d_type in struct dirent.

> The disk cache scan (lib/misc/diskcache.c, on by default since 5.x) skips
> entries that are not regular files with dirent.d_type, which QNX does not
> have. On QNX it asks lstat() instead.

Touches: `lib/misc/diskcache.c` · Upstream status: QNX-specific

**[`0002-qnx-stub-no-sa-restart.patch`](patches/0002-qnx-stub-no-sa-restart.patch)** — libwebsockets: QNX has no SA_RESTART.

> QNX SDP 8.0.6 <signal.h> leaves SA_RESTART undefined ("not supported yet").
> The stub child's SIGTERM handler (lib/core-net/stub.c) is installed
> without it there; the handler only schedules an orderly exit.

Touches: `lib/core-net/stub.c` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/libwebsockets -B build/$QNX_ARCH/libwebsockets -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DLWS_WITH_SHARED=ON \
      -DLWS_WITH_STATIC=ON \
      -DLWS_WITHOUT_TESTAPPS=ON \
      -DLWS_WITHOUT_TEST_SERVER=ON \
      -DLWS_WITH_MINIMAL_EXAMPLES=OFF \
      # \
      -Werror: \
      SDP \
      8.0.6's \
      headers \
      define \
      LITTLE_ENDIAN, \
      which \
      # \
      the \
      unix \
      platform \
      header \
      of \
      4.x \
      defined \
      again \
      (5.x \
      checks \
      # \
      first); \
      kept \
      off \
      so \
      a \
      new \
      compiler \
      warning \
      does \
      not \
      stop \
      # \
      the \
      build \
      -DDISABLE_WERROR=ON \
      # \
      5.x \
      turns \
      HTTP/3 \
      on \
      by \
      default \
      and \
      then \
      forces \
      GnuTLS \
      # \
      (its \
      QUIC \
      path \
      does \
      not \
      use \
      OpenSSL): \
      5.1.0-r0 \
      linked \
      # \
      libgnutls \
      although \
      DEPS \
      is \
      openssl. \
      Keep \
      TLS \
      on \
      OpenSSL, \
      # \
      as \
      4.5.8 \
      had \
      it, \
      and \
      leave \
      HTTP/3 \
      off. \
      -DLWS_WITH_HTTP3=OFF \
      -DLWS_WITH_GNUTLS=OFF \
      -DLWS_OPENSSL_LIBRARIES="$STAGE$PREFIX/lib/libssl.so;$STAGE$PREFIX/lib/libcrypto.so" \
      -DLWS_OPENSSL_INCLUDE_DIRS="$STAGE$PREFIX/include"
cmake --build build/$QNX_ARCH/libwebsockets -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/libwebsockets
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- QNX patches: 0001 no d_type in struct dirent (disk cache scan), 0002 no SA_RESTART (stub child). Otherwise upstream now keeps SDP 8's standard TCP keepalive names (TCP_KEEPIDLE, ...) and defines ETHER_ADDR_LEN for QNX in libwebsockets.h -- the two changes 4.5.8 needed (kept in versions/4.5.8).

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH libwebsockets`.

### 5. What it installs

156 files under `/usr/local`: 1 shared-library entries, 133 headers.

```
/usr/local/lib/libwebsockets.so
```

The complete list is `stage/<arch>/.manifest/libwebsockets` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa libwebsockets
ls dists/8.0/*/ | grep '^libwebsockets-'
```

This writes `libwebsockets-<ver>-r0.tar.gz` (run time) and `libwebsockets-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add libwebsockets
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/libwebsockets-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/libwebsockets-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_libwebsockets`](../../tests/src/) links libwebsockets the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-libwebsockets`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-l`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-libwebsockets
/usr/local/bin/qnx-port-tests/test_libwebsockets
```

```
== libwebsockets ==
  ok   ...
PASS libwebsockets
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_libwebsockets` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_libwebsockets`](../../tests/src/) -- a program linked against libwebsockets the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - lws_create_context
   - lws_service pass
   - lws_context_destroy

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64 virt (mkqnximage image + SDP runtime libraries) | bundle | – | ✅ PASS | 2026-10-30 | – |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | libwebsockets 4.3.5-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/libwebsockets-4.3.5-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libwebsockets 4.3.5-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/aarch64le/libwebsockets-4.3.5-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libwebsockets 4.3.5-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/aarch64le/libwebsockets-4.3.5-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libwebsockets 4.5.8-r0 | ✅ PASS | 2026-12-08 | [log](../../tests/logs/8.0.6/aarch64le/libwebsockets-4.5.8-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libwebsockets 5.1.0-r0 | ❌ FAIL | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/libwebsockets-5.1.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libwebsockets 5.1.0-r1 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/libwebsockets-5.1.0-r1.log) |
| x86_64 | QEMU x86_64 (mkqnximage image + SDP runtime libraries) | bundle | – | ✅ PASS | 2026-10-30 | – |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | libwebsockets 4.3.5-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/libwebsockets-4.3.5-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libwebsockets 4.3.5-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/libwebsockets-4.3.5-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libwebsockets 4.3.5-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/libwebsockets-4.3.5-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libwebsockets 4.5.8-r0 | ✅ PASS | 2026-12-08 | [log](../../tests/logs/8.0.6/x86_64/libwebsockets-4.5.8-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libwebsockets 5.1.0-r0 | ❌ FAIL | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/libwebsockets-5.1.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libwebsockets 5.1.0-r1 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/libwebsockets-5.1.0-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **5.1.0**. Kept from earlier: `4.3.5` ([recipe and patches](versions/4.3.5/)), `4.5.8` ([recipe and patches](versions/4.5.8/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add libwebsockets=<version>`), sources in `ported/libwebsockets/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates libwebsockets`; port one with `scripts/port-update libwebsockets`.

<details><summary>recipe.sh</summary>

```bash
VERSION=5.1.0; GIT=https://github.com/warmcat/libwebsockets.git; REF=v5.1.0
# QNX patches: 0001 no d_type in struct dirent (disk cache scan), 0002 no SA_RESTART (stub child). Otherwise upstream now keeps SDP 8's standard TCP keepalive
# names (TCP_KEEPIDLE, ...) and defines ETHER_ADDR_LEN for QNX in
# libwebsockets.h -- the two changes 4.5.8 needed (kept in versions/4.5.8).
DEPS="openssl zlib"
CMAKE_ARGS_EXTRA=( -DLWS_WITH_SHARED=ON -DLWS_WITH_STATIC=ON
                   -DLWS_WITHOUT_TESTAPPS=ON -DLWS_WITHOUT_TEST_SERVER=ON
                   -DLWS_WITH_MINIMAL_EXAMPLES=OFF
                   # -Werror: SDP 8.0.6's headers define LITTLE_ENDIAN, which
                   # the unix platform header of 4.x defined again (5.x checks
                   # first); kept off so a new compiler warning does not stop
                   # the build
                   -DDISABLE_WERROR=ON
                   # 5.x turns HTTP/3 on by default and then forces GnuTLS
                   # (its QUIC path does not use OpenSSL): 5.1.0-r0 linked
                   # libgnutls although DEPS is openssl. Keep TLS on OpenSSL,
                   # as 4.5.8 had it, and leave HTTP/3 off.
                   -DLWS_WITH_HTTP3=OFF -DLWS_WITH_GNUTLS=OFF
                   -DLWS_OPENSSL_LIBRARIES="$STAGE$PREFIX/lib/libssl.so;$STAGE$PREFIX/lib/libcrypto.so"
                   -DLWS_OPENSSL_INCLUDE_DIRS="$STAGE$PREFIX/include" )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
