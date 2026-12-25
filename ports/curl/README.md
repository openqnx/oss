# curl 8.24.0

> Command line tool and library for transferring data with URLs

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/curl/curl.git (tag `curl-8_24_0`) |
| Build system | CMake |
| QNX patches | 1 |
| Build dependencies | [`openssl`](../openssl/) [`zlib`](../zlib/) [`nghttp2`](../nghttp2/) [`c-ares`](../c-ares/) [`brotli`](../brotli/) [`zstd`](../zstd/) [`nghttp3`](../nghttp3/) [`ngtcp2`](../ngtcp2/) |
| Run-time dependencies | [`brotli`](../brotli/) [`c-ares`](../c-ares/) [`libidn2`](../libidn2/) [`nghttp2`](../nghttp2/) [`nghttp3`](../nghttp3/) [`ngtcp2`](../ngtcp2/) [`openssl`](../openssl/) [`zlib`](../zlib/) [`zstd`](../zstd/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_curl`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `curl` (programs, shared libraries, run-time data) and `curl-dev` (headers, pkg-config/CMake files, static libraries; needs `curl`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`curl`](https://openqnx.github.io/oss/package/x86_64/curl.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/curl.html)) · [`curl-dev`](https://openqnx.github.io/oss/package/x86_64/curl-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/curl-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add curl` (dependencies come along); one version: `apk add curl=<version>` | `apk del curl` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install curl` (dependencies first) | `oss-get remove curl` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`curl-dev` the same way, by its own name (`apk add curl-dev`, `oss-get install curl-dev`, by hand with its own file and list `curl-dev.list`); remove it before `curl`, which it needs.

```sh
# on the QNX target, as root
apk add curl curl-dev
apk add qnx-test-curl && /usr/local/bin/qnx-port-tests/test_curl    # its on-target test, from tests-8.0.6-<arch>
apk del curl curl-dev qnx-test-curl
```

By hand (B-2), from the release `packages-8.0.6-<arch>`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/curl.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/curl.list
rm var/lib/manual/curl.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild curl` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (8 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild openssl zlib nghttp2 c-ares brotli zstd nghttp3 ngtcp2
```

### 2. Get the upstream source

```bash
git clone --depth 1 -b curl-8_24_0 --recurse-submodules --shallow-submodules \
    https://github.com/curl/curl.git src/curl
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/curl < ports/curl/patches/0001-qnx-iov-max.patch
```

**[`0001-qnx-iov-max.patch`](patches/0001-qnx-iov-max.patch)** — Define IOV_MAX from UIO_MAXIOV on QNX for the HTTP/3 code.

> The HTTP/3 code (lib/vquic/vquic.c) bounds its recvmmsg()/recvmsg() batches
> by IOV_MAX. QNX's <limits.h> defines _XOPEN_IOV_MAX but then deliberately
> undefines IOV_MAX, so the build stops with "'IOV_MAX' undeclared" as soon
> as HTTP/3 (ngtcp2) is enabled. QNX's own limit on the number of iovecs is
> UIO_MAXIOV (1024) in <sys/uio.h>; use it, as ports/tmux does. Here it only
> caps the batch size together with the much smaller MMSG_NUM, so the value
> changes nothing in practice beyond making the code compile.

Touches: `lib/vquic/vquic.c` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/curl -B build/$QNX_ARCH/curl -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DBUILD_SHARED_LIBS=ON \
      -DBUILD_CURL_EXE=ON \
      -DBUILD_TESTING=OFF \
      -DCURL_USE_OPENSSL=ON \
      -DOPENSSL_ROOT_DIR="$STAGE$PREFIX" \
      -DUSE_NGHTTP2=ON \
      -DUSE_NGTCP2=ON \
      -DENABLE_ARES=ON \
      -DCURL_BROTLI=ON \
      -DCURL_ZSTD=ON \
      -DCURL_USE_LIBPSL=OFF \
      -DCURL_USE_LIBSSH2=OFF \
      -DCURL_DISABLE_LDAP=ON \
      -DCMAKE_POSITION_INDEPENDENT_CODE=ON \
      -DHAVE_SENDMMSG=0
cmake --build build/$QNX_ARCH/curl -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/curl
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- HTTP/3: ngtcp2 for QUIC, nghttp3 for HTTP/3 framing and QPACK. The OpenSSL here is 3.5 (ports/openssl), whose own QUIC TLS API (SSL_set_quic_tls_cbs) ngtcp2 drives through libngtcp2_crypto_ossl -- the path curl's CMake takes for OpenSSL >= 3.5 (it then requires ngtcp2 >= 1.12). The SDP's OpenSSL 3.0 has no QUIC API; OPENSSL_ROOT_DIR below keeps it out. The HTTP/3 proxy (USE_PROXY_HTTP3) is upstream-experimental and stays off. LDAP stays off as before: CMake enables it on its own as soon as openldap is in staging, which would add an undeclared libldap/liblber run-time dependency without anyone asking for ldap:// in curl. wcurl (a shell script curl installs) calls tr and fold, which a QNX target does not have, so coreutils is a run-time dependency.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH curl`.

### 5. What it installs

571 files under `/usr/local`: 1 shared-library entries, 3 programs, 12 headers.

```
/usr/local/lib/libcurl.so
/usr/local/bin/curl
/usr/local/bin/curl-config
/usr/local/bin/wcurl
```

The complete list is `stage/<arch>/.manifest/curl` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa curl
ls dists/8.0/*/ | grep '^curl-'
```

This writes `curl-<ver>-r0.tar.gz` (run time) and `curl-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add curl
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/curl-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/curl-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_curl`](../../tests/src/) links curl the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-curl`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-curl
/usr/local/bin/qnx-port-tests/test_curl
```

```
== curl ==
  ok   ...
PASS curl
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_curl` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_curl`](../../tests/src/) -- a program linked against curl the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - curl_version_info
   - built with TLS support
   - TLS backend named
   - CURL_VERSION_HTTP3 feature bit
   - \"HTTP3\" in feature_names
   - QUIC stack is ngtcp2 + nghttp3
   - OpenSSL 3 or later as the backend (QUIC TLS API)
   - curl_url_set parses a URL
   - host extracted
   - curl_global_init
   - bind loopback
   - curl_easy_perform over loopback
   - HTTP 200 received
   - response body matches
   - bind UDP loopback
   - CURLOPT_HTTP_VERSION = CURL_HTTP_VERSION_3ONLY accepted
   - first datagram padded to >= 1200 bytes (QUIC client Initial)
   - long header with fixed bit, packet type Initial
   - QUIC version 1 (0x00000001)
   - destination connection ID 8..20 bytes
   - Version Negotiation answer sent
   - version negotiation failure ends the attempt with a connect error
   - ended by the reply, before the connect timeout
   - curl -V runs
   - curl -V version line names ngtcp2 and nghttp3
   - ... and 2 more

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64 virt (mkqnximage image + SDP runtime libraries) | bundle | – | ✅ PASS | 2026-10-30 | – |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | curl 8.11.1-r0 | ✅ PASS | 2026-10-31 | [log](../../tests/logs/aarch64le/curl-8.11.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | curl 8.11.1-r1 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/curl-8.11.1-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | curl 8.11.1-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/aarch64le/curl-8.11.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | curl 8.23.0-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/aarch64le/curl-8.23.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | curl 8.23.0-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/aarch64le/curl-8.23.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | curl 8.23.0-r2 | ✅ PASS | 2026-12-11 | [log](../../tests/logs/8.0.6/aarch64le/curl-8.23.0-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | curl 8.24.0-r0 | ✅ PASS | 2026-12-17 | [log](../../tests/logs/8.0.6/aarch64le/curl-8.24.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | curl 8.24.0-r1 | ❌ FAIL | 2026-12-21 | [log](../../tests/logs/8.0.6/aarch64le/curl-8.24.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | curl 8.24.0-r2 | ✅ PASS | 2026-12-22 | [log](../../tests/logs/8.0.6/aarch64le/curl-8.24.0-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | curl 8.24.0-r3 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/curl-8.24.0-r3.log) |
| x86_64 | QEMU x86_64 (mkqnximage image + SDP runtime libraries) | bundle | – | ✅ PASS | 2026-10-30 | – |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | curl 8.11.1-r0 | ✅ PASS | 2026-10-31 | [log](../../tests/logs/x86_64/curl-8.11.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | curl 8.11.1-r1 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/curl-8.11.1-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | curl 8.11.1-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/x86_64/curl-8.11.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | curl 8.23.0-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/curl-8.23.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | curl 8.23.0-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/curl-8.23.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | curl 8.23.0-r2 | ✅ PASS | 2026-12-11 | [log](../../tests/logs/8.0.6/x86_64/curl-8.23.0-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | curl 8.24.0-r0 | ✅ PASS | 2026-12-17 | [log](../../tests/logs/8.0.6/x86_64/curl-8.24.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | curl 8.24.0-r1 | ❌ FAIL | 2026-12-21 | [log](../../tests/logs/8.0.6/x86_64/curl-8.24.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | curl 8.24.0-r2 | ✅ PASS | 2026-12-22 | [log](../../tests/logs/8.0.6/x86_64/curl-8.24.0-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | curl 8.24.0-r3 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/x86_64/curl-8.24.0-r3.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **8.24.0**. Kept from earlier: `8.11.1` ([recipe and patches](versions/8.11.1/)), `8.23.0` ([recipe and patches](versions/8.23.0/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add curl=<version>`), sources in `ported/curl/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates curl`; port one with `scripts/port-update curl`.

<details><summary>recipe.sh</summary>

```bash
VERSION=8.24.0; GIT=https://github.com/curl/curl.git; REF=curl-8_24_0
DEPS="openssl zlib nghttp2 c-ares brotli zstd nghttp3 ngtcp2"
# HTTP/3: ngtcp2 for QUIC, nghttp3 for HTTP/3 framing and QPACK.
# The OpenSSL here is 3.5 (ports/openssl), whose own QUIC TLS API
# (SSL_set_quic_tls_cbs) ngtcp2 drives through libngtcp2_crypto_ossl -- the
# path curl's CMake takes for OpenSSL >= 3.5 (it then requires ngtcp2 >= 1.12).
# The SDP's OpenSSL 3.0 has no QUIC API; OPENSSL_ROOT_DIR below keeps it out.
# The HTTP/3 proxy (USE_PROXY_HTTP3) is upstream-experimental and stays off.
# LDAP stays off as before: CMake enables it on its own as soon as openldap is
# in staging, which would add an undeclared libldap/liblber
# run-time dependency without anyone asking for ldap:// in curl.
# wcurl (a shell script curl installs) calls tr and fold, which a QNX target does not have,
# so coreutils is a run-time dependency.
RUNTIME_DEPS="coreutils"
CMAKE_ARGS_EXTRA=( -DBUILD_SHARED_LIBS=ON -DBUILD_CURL_EXE=ON -DBUILD_TESTING=OFF
                   -DCURL_USE_OPENSSL=ON -DOPENSSL_ROOT_DIR="$STAGE$PREFIX"
                   -DUSE_NGHTTP2=ON -DUSE_NGTCP2=ON -DENABLE_ARES=ON
                   -DCURL_BROTLI=ON -DCURL_ZSTD=ON
                   -DCURL_USE_LIBPSL=OFF -DCURL_USE_LIBSSH2=OFF
                   -DCURL_DISABLE_LDAP=ON
                   -DCMAKE_POSITION_INDEPENDENT_CODE=ON
                   -DHAVE_SENDMMSG=0 )
# HAVE_SENDMMSG=0: lib/vquic reads QUIC datagrams with recvmmsg() whenever
# sendmmsg() exists; on QNX that path lost the server's reply (a
# Version Negotiation answer never reached ngtcp2, the attempt ran into the
# connect time-out on every target). Without it curl uses recvmsg(), its
# generic path; sending already uses sendmsg(). (chrony's QNX port avoids
# recvmmsg() the same way.)
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
