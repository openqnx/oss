# ngtcp2 1.27.1

> QUIC protocol library in C, with an OpenSSL crypto backend

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/ngtcp2/ngtcp2.git (tag `v1.27.1`) |
| Build system | CMake |
| QNX patches | 0 |
| Build dependencies | [`openssl`](../openssl/) |
| Run-time dependencies | [`openssl`](../openssl/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_ngtcp2`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `ngtcp2` (programs, shared libraries, run-time data) and `ngtcp2-dev` (headers, pkg-config/CMake files, static libraries; needs `ngtcp2`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`ngtcp2`](https://openqnx.github.io/oss/package/x86_64/ngtcp2.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/ngtcp2.html)) · [`ngtcp2-dev`](https://openqnx.github.io/oss/package/x86_64/ngtcp2-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/ngtcp2-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add ngtcp2` (dependencies come along); one version: `apk add ngtcp2=<version>` | `apk del ngtcp2` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install ngtcp2` (dependencies first) | `oss-get remove ngtcp2` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`ngtcp2-dev` the same way, by its own name (`apk add ngtcp2-dev`, `oss-get install ngtcp2-dev`, by hand with its own file and list `ngtcp2-dev.list`); remove it before `ngtcp2`, which it needs.

```sh
# on the QNX target, as root
apk add ngtcp2 ngtcp2-dev
apk add qnx-test-ngtcp2 && /usr/local/bin/qnx-port-tests/test_ngtcp2    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del ngtcp2 ngtcp2-dev qnx-test-ngtcp2
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/ngtcp2.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/ngtcp2.list
rm var/lib/manual/ngtcp2.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild ngtcp2` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (1 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild openssl
```

### 2. Get the upstream source

```bash
git clone --depth 1 -b v1.27.1 --recurse-submodules --shallow-submodules \
    https://github.com/ngtcp2/ngtcp2.git src/ngtcp2
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/ngtcp2 -B build/$QNX_ARCH/ngtcp2 -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DENABLE_LIB_ONLY=ON \
      -DENABLE_SHARED_LIB=ON \
      -DENABLE_STATIC_LIB=OFF \
      -DBUILD_TESTING=OFF \
      -DCMAKE_POSITION_INDEPENDENT_CODE=ON \
      -DENABLE_OPENSSL=ON \
      -DOPENSSL_ROOT_DIR="$STAGE$PREFIX" \
      -DENABLE_GNUTLS=OFF \
      -DENABLE_WOLFSSL=OFF \
      -DENABLE_BORINGSSL=OFF \
      -DENABLE_PICOTLS=OFF \
      -DENABLE_JEMALLOC=OFF
cmake --build build/$QNX_ARCH/ngtcp2 -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/ngtcp2
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- ngtcp2: QUIC protocol library in C (RFC 9000/9001/9002), with its TLS glue library libngtcp2_crypto_ossl for OpenSSL 3.5's own QUIC TLS API; together with nghttp3 the base of HTTP/3 in curl. Libraries only.
- Crypto backend: this workspace's OpenSSL (3.5), which has the QUIC TLS callbacks (SSL_set_quic_tls_cbs) ngtcp2's "ossl" backend uses: it builds libngtcp2_crypto_ossl. The staging tree comes before the SDP, whose OpenSSL 3.0 has no QUIC API (configure would stop there). GnuTLS, wolfSSL, BoringSSL and picotls backends are off: one TLS stack, the one curl uses. ENABLE_LIB_ONLY: no examples (they need libev and nghttp3 and are demo servers/clients) and no unit tests; the on-target test is tests/src/test_ngtcp2.c. Shared libraries only, as nghttp2.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH ngtcp2`.

### 5. What it installs

17 files under `/usr/local`: 6 shared-library entries, 4 headers.

```
/usr/local/lib/libngtcp2.so
/usr/local/lib/libngtcp2.so.16
/usr/local/lib/libngtcp2.so.16.13.1
/usr/local/lib/libngtcp2_crypto_ossl.so
/usr/local/lib/libngtcp2_crypto_ossl.so.0
/usr/local/lib/libngtcp2_crypto_ossl.so.0.3.3
```

The complete list is `stage/<arch>/.manifest/ngtcp2` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa ngtcp2
ls dists/8.0/*/ | grep '^ngtcp2-'
```

This writes `ngtcp2-<ver>-r0.tar.gz` (run time) and `ngtcp2-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add ngtcp2
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/ngtcp2-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/ngtcp2-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_ngtcp2`](../../tests/src/) links ngtcp2 the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-ngtcp2`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-ngtcp2
/usr/local/bin/qnx-port-tests/test_ngtcp2
```

```
== ngtcp2 ==
  ok   ...
PASS ngtcp2
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_ngtcp2` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_ngtcp2`](../../tests/src/) -- a program linked against ngtcp2 the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - ngtcp2_version >= 1.27.0
   - QUIC v1 and v2 supported, a GREASE version not
   - long header: version 1, DCID 8394c8f03e515708, empty SCID
   - short header: 8-byte DCID
   - Version Negotiation packet bytes
   - ngtcp2_crypto_ossl_init
   - initial_secret (RFC 9001 A.1)
   - client_initial_secret
   - server_initial_secret
   - client key, iv, hp
   - self-signed P-256 certificate
   - TLS contexts
   - ngtcp2_conn_client_new
   - ngtcp2_crypto_ossl client session
   - QUIC handshake completed on both sides
   - ALPN qnx-test negotiated
   - client verified the server certificate
   - TLS 1.3
   - client opens bidirectional stream 0
   - client writes the stream data with FIN
   - server received it, with FIN
   - client received the server's answer on stream 0, with FIN
   - acknowledgements exchanged

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ngtcp2 1.27.0-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/aarch64le/ngtcp2-1.27.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ngtcp2 1.27.0-r1 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/ngtcp2-1.27.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ngtcp2 1.27.1-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/ngtcp2-1.27.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ngtcp2 1.27.0-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/x86_64/ngtcp2-1.27.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ngtcp2 1.27.0-r1 | ✅ PASS | 2026-12-23 | [log](../../tests/logs/8.0.6/x86_64/ngtcp2-1.27.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ngtcp2 1.27.1-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/ngtcp2-1.27.1-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.27.1**. Kept from earlier: `1.27.0` ([recipe and patches](versions/1.27.0/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add ngtcp2=<version>`), sources in `ported/ngtcp2/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates ngtcp2`; port one with `scripts/port-update ngtcp2`.

<details><summary>recipe.sh</summary>

```bash
# ngtcp2: QUIC protocol library in C (RFC 9000/9001/9002), with its TLS glue
# library libngtcp2_crypto_ossl for OpenSSL 3.5's own QUIC TLS API; together
# with nghttp3 the base of HTTP/3 in curl. Libraries only.
VERSION=1.27.1; GIT=https://github.com/ngtcp2/ngtcp2.git; REF=v1.27.1
DEPS="openssl"
# Crypto backend: this workspace's OpenSSL (3.5), which has the QUIC TLS
# callbacks (SSL_set_quic_tls_cbs) ngtcp2's "ossl" backend uses: it builds
# libngtcp2_crypto_ossl. The staging tree comes before the SDP, whose OpenSSL
# 3.0 has no QUIC API (configure would stop there). GnuTLS, wolfSSL,
# BoringSSL and picotls backends are off: one TLS stack, the one curl uses.
# ENABLE_LIB_ONLY: no examples (they need libev and nghttp3 and are demo
# servers/clients) and no unit tests; the on-target test is
# tests/src/test_ngtcp2.c. Shared libraries only, as nghttp2.
CMAKE_ARGS_EXTRA=( -DENABLE_LIB_ONLY=ON -DENABLE_SHARED_LIB=ON -DENABLE_STATIC_LIB=OFF
                   -DBUILD_TESTING=OFF -DCMAKE_POSITION_INDEPENDENT_CODE=ON
                   -DENABLE_OPENSSL=ON -DOPENSSL_ROOT_DIR="$STAGE$PREFIX"
                   -DENABLE_GNUTLS=OFF -DENABLE_WOLFSSL=OFF -DENABLE_BORINGSSL=OFF
                   -DENABLE_PICOTLS=OFF -DENABLE_JEMALLOC=OFF )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
