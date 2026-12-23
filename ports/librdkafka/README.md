# librdkafka 2.16.0

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/confluentinc/librdkafka.git (tag `v2.16.0`) |
| Build system | CMake |
| QNX patches | 1 |
| Build dependencies | [`openssl`](../openssl/) [`zlib`](../zlib/) [`zstd`](../zstd/) [`lz4`](../lz4/) [`curl`](../curl/) |
| Run-time dependencies | [`curl`](../curl/) [`lz4`](../lz4/) [`openssl`](../openssl/) [`zlib`](../zlib/) [`zstd`](../zstd/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_librdkafka`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `librdkafka` (programs, shared libraries, run-time data) and `librdkafka-dev` (headers, pkg-config/CMake files, static libraries; needs `librdkafka`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`librdkafka`](https://openqnx.github.io/oss/package/x86_64/librdkafka.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/librdkafka.html)) · [`librdkafka-dev`](https://openqnx.github.io/oss/package/x86_64/librdkafka-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/librdkafka-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add librdkafka` (dependencies come along); one version: `apk add librdkafka=<version>` | `apk del librdkafka` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install librdkafka` (dependencies first) | `oss-get remove librdkafka` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`librdkafka-dev` the same way, by its own name (`apk add librdkafka-dev`, `oss-get install librdkafka-dev`, by hand with its own file and list `librdkafka-dev.list`); remove it before `librdkafka`, which it needs.

```sh
# on the QNX target, as root
apk add librdkafka librdkafka-dev
apk add qnx-test-librdkafka && /usr/local/bin/qnx-port-tests/test_librdkafka    # its on-target test, from tests-8.0.6-<arch>-l
apk del librdkafka librdkafka-dev qnx-test-librdkafka
```

By hand (B-2), from the release `packages-8.0.6-<arch>-l`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-l/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/librdkafka.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/librdkafka.list
rm var/lib/manual/librdkafka.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild librdkafka` performs exactly the same steps (2–5) in one command.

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
./scripts/qnxbuild openssl zlib zstd lz4 curl
```

<details><summary>Full build chain (10)</summary>

[`brotli`](../brotli/) [`c-ares`](../c-ares/) [`curl`](../curl/) [`lz4`](../lz4/) [`nghttp2`](../nghttp2/) [`nghttp3`](../nghttp3/) [`ngtcp2`](../ngtcp2/) [`openssl`](../openssl/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b v2.16.0 --recurse-submodules --shallow-submodules \
    https://github.com/confluentinc/librdkafka.git src/librdkafka
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/librdkafka < ports/librdkafka/patches/0001-qnx-headers-dirent-xopen.patch
```

**[`0001-qnx-headers-dirent-xopen.patch`](patches/0001-qnx-headers-dirent-xopen.patch)** — QNX: IOV_MAX, byte order, <sys/socket.h>, dirent without d_type, _XOPEN_SOURCE

> QNX has no IOV_MAX in <limits.h> (the limit is UIO_MAXIOV in <sys/uio.h>) and no
> <endian.h>: the byte-order functions (htobe64, be64toh, htole16, ...) are declared
> in <net/netbyte.h>, used in rdendian.h and snappy_compat.h. Without the cases rd.h
> stops at "IOV_MAX not defined" and the two headers at "endian.h: No such file or
> directory". rdaddr.h needs <sys/socket.h> for AF_INET, as on the BSDs it already
> names. struct dirent has no d_type on QNX: the directory check uses stat(), as the
> Solaris case does. rdkafka_broker.c defined _XOPEN_SOURCE without a value, which
> QNX's <sys/platform.h> rejects ("This version of XOPEN_SOURCE is not supported");
> it is left alone there, as for AIX and Solaris.

Touches: `src/rd.h`, `src/rdaddr.h`, `src/rdendian.h`, `src/rdkafka.c`, `src/rdkafka_broker.c`, `src/snappy_compat.h` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/librdkafka -B build/$QNX_ARCH/librdkafka -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DBUILD_TESTING=OFF \
      -DWITH_SASL=OFF \
      -DRDKAFKA_BUILD_EXAMPLES=OFF \
      -DRDKAFKA_BUILD_TESTS=OFF
cmake --build build/$QNX_ARCH/librdkafka -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/librdkafka
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- librdkafka: <what it is, in one line>. Ported by request; see ports/librdkafka/README.md. <why it is built the way it is: options, what is left out and why>
- SASL (Cyrus) is not ported: the client is built without it (SASL PLAIN/SCRAM/OAUTHBEARER are librdkafka's own and stay). The examples and the test suite are not built.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH librdkafka`.

### 5. What it installs

15 files under `/usr/local`: 4 shared-library entries, 3 headers.

```
/usr/local/lib/librdkafka++.so
/usr/local/lib/librdkafka++.so.1
/usr/local/lib/librdkafka.so
/usr/local/lib/librdkafka.so.1
```

The complete list is `stage/<arch>/.manifest/librdkafka` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa librdkafka
ls dists/8.0/*/ | grep '^librdkafka-'
```

This writes `librdkafka-<ver>-r0.tar.gz` (run time) and `librdkafka-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add librdkafka
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/librdkafka-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/librdkafka-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_librdkafka`](../../tests/src/) links librdkafka the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-librdkafka`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-l`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-librdkafka
/usr/local/bin/qnx-port-tests/test_librdkafka
```

```
== librdkafka ==
  ok   ...
PASS librdkafka
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_librdkafka` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_librdkafka`](../../tests/src/) -- a program linked against librdkafka the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - an unknown property is refused
   - an invalid value is refused
   - a producer with a mock cluster is created
   - three messages are delivered and reported
   - error codes have their names

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | librdkafka 2.16.0-r0 | ✅ PASS | 2026-12-04 | [log](../../tests/logs/8.0.6/aarch64le/librdkafka-2.16.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | librdkafka 2.16.0-r1 | ✅ PASS | 2026-12-05 | [log](../../tests/logs/8.0.6/aarch64le/librdkafka-2.16.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | librdkafka 2.16.0-r2 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/librdkafka-2.16.0-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | librdkafka 2.16.0-r0 | ✅ PASS | 2026-12-04 | [log](../../tests/logs/8.0.6/x86_64/librdkafka-2.16.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | librdkafka 2.16.0-r1 | ✅ PASS | 2026-12-05 | [log](../../tests/logs/8.0.6/x86_64/librdkafka-2.16.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | librdkafka 2.16.0-r2 | ✅ PASS | 2026-12-23 | [log](../../tests/logs/8.0.6/x86_64/librdkafka-2.16.0-r2.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **2.16.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add librdkafka=<version>`), sources in `ported/librdkafka/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates librdkafka`; port one with `scripts/port-update librdkafka`.

<details><summary>recipe.sh</summary>

```bash
# librdkafka: <what it is, in one line>. Ported by request; see ports/librdkafka/README.md.
# <why it is built the way it is: options, what is left out and why>
VERSION=2.16.0; GIT=https://github.com/confluentinc/librdkafka.git; REF=v2.16.0
# SASL (Cyrus) is not ported: the client is built without it (SASL PLAIN/SCRAM/OAUTHBEARER
# are librdkafka's own and stay). The examples and the test suite are not built.
DEPS="openssl zlib zstd lz4 curl"
BUILDSYS=cmake
CMAKE_ARGS_EXTRA=( -DBUILD_TESTING=OFF -DWITH_SASL=OFF -DRDKAFKA_BUILD_EXAMPLES=OFF -DRDKAFKA_BUILD_TESTS=OFF )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
