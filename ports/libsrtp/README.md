# libsrtp 2.8.3

> SRTP/SRTCP (RFC 3711): encryption, authentication and replay protection of RTP

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/cisco/libsrtp.git (tag `v2.8.3`) |
| Build system | Meson |
| QNX patches | 0 |
| Build dependencies | [`openssl`](../openssl/) |
| Run-time dependencies | [`openssl`](../openssl/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_libsrtp`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `libsrtp` (programs, shared libraries, run-time data) and `libsrtp-dev` (headers, pkg-config/CMake files, static libraries; needs `libsrtp`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`libsrtp`](https://openqnx.github.io/oss/package/x86_64/libsrtp.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libsrtp.html)) · [`libsrtp-dev`](https://openqnx.github.io/oss/package/x86_64/libsrtp-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libsrtp-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add libsrtp` (dependencies come along); one version: `apk add libsrtp=<version>` | `apk del libsrtp` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install libsrtp` (dependencies first) | `oss-get remove libsrtp` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`libsrtp-dev` the same way, by its own name (`apk add libsrtp-dev`, `oss-get install libsrtp-dev`, by hand with its own file and list `libsrtp-dev.list`); remove it before `libsrtp`, which it needs.

```sh
# on the QNX target, as root
apk add libsrtp libsrtp-dev
apk add qnx-test-libsrtp && /usr/local/bin/qnx-port-tests/test_libsrtp    # its on-target test, from tests-8.0.6-<arch>-l
apk del libsrtp libsrtp-dev qnx-test-libsrtp
```

By hand (B-2), from the release `packages-8.0.6-<arch>-l`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-l/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/libsrtp.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/libsrtp.list
rm var/lib/manual/libsrtp.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild libsrtp` performs exactly the same steps (2–5) in one command.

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
git clone --depth 1 -b v2.8.3 --recurse-submodules --shallow-submodules \
    https://github.com/cisco/libsrtp.git src/libsrtp
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

```bash
meson setup build/$QNX_ARCH/libsrtp src/libsrtp \
      --cross-file $QNX_MESON_DIR/meson-$QNX_ARCH.ini \
      --native-file $QNX_MESON_DIR/meson-native.ini \
      --prefix=/usr/local --buildtype=release --default-library=both \
      -Dcrypto-library=openssl \
      -Dcrypto-library-kdf=disabled \
      -Dtests=disabled \
      -Dpcap-tests=disabled \
      -Ddoc=disabled \
      -Dfuzzer=disabled
ninja -C build/$QNX_ARCH/libsrtp
DESTDIR=$STAGE ninja -C build/$QNX_ARCH/libsrtp install
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- libSRTP: the Secure Real-time Transport Protocol (RFC 3711) and SRTCP -- encryption, message authentication and replay protection of RTP/RTCP packets, with AES-CM (128/192/256), AES-GCM (RFC 7714), HMAC-SHA1 and the key derivation of RFC 3711/6188. Used by GStreamer's srtpenc/srtpdec (ports/gst-plugins-bad), webrtcbin and SIP/VoIP stacks.
- Meson, not CMake: only the Meson build installs libsrtp2.pc, which GStreamer (and most users) look the library up by.
- The OpenSSL crypto engine: AES-GCM and AES-192/256 come only with an external engine (the built-in one has AES-ICM-128/256 and HMAC-SHA1), and OpenSSL's AES uses the CPU's AES instructions. The key derivation stays libsrtp's own (RFC 3711 AES-CM PRF): crypto-library-kdf needs OpenSSL's SRTP KDF (kdf_srtp), which OpenSSL 3.5 does not have ("KDF support has been enabled, but OpenSSL does not provide it"). Tests and doxygen documentation off (the test programs are not installed). Library type: qnxbuild's --default-library=both (shared and static).

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH libsrtp`.

### 5. What it installs

8 files under `/usr/local`: 2 shared-library entries, 4 headers.

```
/usr/local/lib/libsrtp2.so
/usr/local/lib/libsrtp2.so.1
```

The complete list is `stage/<arch>/.manifest/libsrtp` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa libsrtp
ls dists/8.0/*/ | grep '^libsrtp-'
```

This writes `libsrtp-<ver>-r0.tar.gz` (run time) and `libsrtp-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add libsrtp
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/libsrtp-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/libsrtp-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_libsrtp`](../../tests/src/) links libsrtp the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-libsrtp`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-l`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-libsrtp
/usr/local/bin/qnx-port-tests/test_libsrtp
```

```
== libsrtp ==
  ok   ...
PASS libsrtp
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_libsrtp` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_libsrtp`](../../tests/src/) -- a program linked against libsrtp the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - srtp_init
   - RFC 3711 B.3: session cipher key C61E7A93...
   - RFC 3711 B.3: session salt 30CBBC08...
   - RFC 3711 B.3: session authentication key CEBE321F...
   - the packet computed here from RFC 3711 equals libsrtp's published vector
   - sessions with the default policy (AES-CM-128, HMAC-SHA1-80)
   - srtp_protect: 38 bytes, equal to the RFC 3711 computation
   - srtp_protect_rtcp: equal to the RFC 3711 computation and the published vector
   - srtp_unprotect: the plaintext back
   - the same packet again: replay_fail
   - srtp_unprotect_rtcp: the plaintext back
   - a flipped payload bit: auth_fail
   - a flipped tag bit: auth_fail
   - a packet of another SSRC: no_ctx
   - AES-GCM-128: protected RTP equals the published vector (16-byte tag)
   - AES-GCM-128: protected RTCP equals the published vector
   - AES-GCM-128: unprotect gives the plaintext back
   - AES-GCM-128: a flipped bit fails authentication
   - AES-256-CM: protected RTP equals the published vector

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libsrtp 2.8.3-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/aarch64le/libsrtp-2.8.3-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libsrtp 2.8.3-r1 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/libsrtp-2.8.3-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libsrtp 2.8.3-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/x86_64/libsrtp-2.8.3-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libsrtp 2.8.3-r1 | ✅ PASS | 2026-12-23 | [log](../../tests/logs/8.0.6/x86_64/libsrtp-2.8.3-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **2.8.3**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add libsrtp=<version>`), sources in `ported/libsrtp/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates libsrtp`; port one with `scripts/port-update libsrtp`.

<details><summary>recipe.sh</summary>

```bash
# libSRTP: the Secure Real-time Transport Protocol (RFC 3711) and SRTCP --
# encryption, message authentication and replay protection of RTP/RTCP
# packets, with AES-CM (128/192/256), AES-GCM (RFC 7714), HMAC-SHA1 and the
# key derivation of RFC 3711/6188. Used by GStreamer's srtpenc/srtpdec
# (ports/gst-plugins-bad), webrtcbin and SIP/VoIP stacks.
VERSION=2.8.3; GIT=https://github.com/cisco/libsrtp.git; REF=v2.8.3
DEPS="openssl"
# Meson, not CMake: only the Meson build installs libsrtp2.pc, which
# GStreamer (and most users) look the library up by.
BUILDSYS=meson
# The OpenSSL crypto engine: AES-GCM and AES-192/256 come only with an
# external engine (the built-in one has AES-ICM-128/256 and HMAC-SHA1), and
# OpenSSL's AES uses the CPU's AES instructions. The key derivation stays
# libsrtp's own (RFC 3711 AES-CM PRF): crypto-library-kdf needs OpenSSL's
# SRTP KDF (kdf_srtp), which OpenSSL 3.5 does not have ("KDF support has
# been enabled, but OpenSSL does not provide it").
# Tests and doxygen documentation off (the test programs are not installed).
# Library type: qnxbuild's --default-library=both (shared and static).
MESON_ARGS_EXTRA=( -Dcrypto-library=openssl -Dcrypto-library-kdf=disabled
                   -Dtests=disabled -Dpcap-tests=disabled -Ddoc=disabled -Dfuzzer=disabled )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
