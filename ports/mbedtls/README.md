# mbedtls 4.3.0

> Small C library for cryptography, X.509 and TLS/DTLS

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://github.com/Mbed-TLS/mbedtls/releases/download/mbedtls-4.3.0/mbedtls-4.3.0.tar.bz2 |
| SHA-256 | `1c87cba094cb40f097ebe0eba440a74939b71dab4e1d0d566bc90749ff381d18` |
| Build system | CMake |
| QNX patches | 1 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_mbedtls`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `mbedtls` (programs, shared libraries, run-time data) and `mbedtls-dev` (headers, pkg-config/CMake files, static libraries; needs `mbedtls`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`mbedtls`](https://openqnx.github.io/oss/package/x86_64/mbedtls.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/mbedtls.html)) · [`mbedtls-dev`](https://openqnx.github.io/oss/package/x86_64/mbedtls-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/mbedtls-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add mbedtls` (dependencies come along); one version: `apk add mbedtls=<version>` | `apk del mbedtls` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install mbedtls` (dependencies first) | `oss-get remove mbedtls` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`mbedtls-dev` the same way, by its own name (`apk add mbedtls-dev`, `oss-get install mbedtls-dev`, by hand with its own file and list `mbedtls-dev.list`); remove it before `mbedtls`, which it needs.

```sh
# on the QNX target, as root
apk add mbedtls mbedtls-dev
apk add qnx-test-mbedtls && /usr/local/bin/qnx-port-tests/test_mbedtls    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del mbedtls mbedtls-dev qnx-test-mbedtls
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/mbedtls.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/mbedtls.list
rm var/lib/manual/mbedtls.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild mbedtls` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

No other component has to be built first.

### 2. Get the upstream source

```bash
URL=https://github.com/Mbed-TLS/mbedtls/releases/download/mbedtls-4.3.0/mbedtls-4.3.0.tar.bz2
mkdir -p dist src/mbedtls
curl -fL -o dist/$(basename $URL) $URL
echo "1c87cba094cb40f097ebe0eba440a74939b71dab4e1d0d566bc90749ff381d18  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/mbedtls --strip-components=1
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/mbedtls < ports/mbedtls/patches/0001-qnx-aesce-runtime-detection.patch
```

**[`0001-qnx-aesce-runtime-detection.patch`](patches/0001-qnx-aesce-runtime-detection.patch)** — Detect the Armv8 AES/PMULL extensions on QNX from the system page

> TF-PSA-Crypto 1.x (mbedtls 4.3.0) builds the AESCE code (MBEDTLS_AESCE_C,
> on by default) for every Armv8-A target, but detects the CPU feature at run
> time on Linux only (getauxval). On any other system it assumes the
> extensions are there (aesce.h: MBEDTLS_AESCE_HAS_SUPPORT() 1), so on a core
> without them -- the Raspberry Pi 4's Cortex-A72 (BCM2711) -- the first AES
> or GCM operation executes AESE/PMULL and dies with SIGILL (test_mbedtls
> ended with rc=132). QNX's startup records the crypto
> extensions in the system page (SYSPAGE_ENTRY(cpuinfo)->flags,
> AARCH64_CPU_FLAG_AES/_PMULL), readable by every process without a kernel
> call (as ports/boringssl patch 0002 does): use them, and fall back to the
> portable C code when they are missing. Cores with the extensions (Pi 5,
> QEMU -cpu max) keep the hardware path.

Touches: `tf-psa-crypto/drivers/builtin/src/aesce.c`, `tf-psa-crypto/drivers/builtin/src/aesce.h` · Upstream status: Pending

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/mbedtls; B=build/$QNX_ARCH/mbedtls; mkdir -p $B
```

```bash
do_install() {
  DESTDIR="$STAGE" cmake --install "$B" || return 1
  # Upstream installs libmbedcrypto.so.<version> and libmbedcrypto.a, the
  # historical names, as byte copies of libtfpsacrypto -- the shared one
  # keeps the soname libtfpsacrypto.so.2. A program that reaches the library
  # by both names (dlopen of libmbedcrypto.so.18 next to a DT_NEEDED
  # libtfpsacrypto.so.2) could map two copies, each with its own PSA key
  # store and RNG state: make the old names links to the one library.
  local l="$STAGE$PREFIX/lib" t
  t=$(cd "$l" && ls libtfpsacrypto.so.*.*.* | head -n 1)
  [ -n "$t" ] && [ -f "$l/libmbedcrypto.so.$VERSION" ] && ln -sf "$t" "$l/libmbedcrypto.so.$VERSION"
  [ -f "$l/libmbedcrypto.a" ] && ln -sf libtfpsacrypto.a "$l/libmbedcrypto.a"
  return 0
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- mbedtls 4.x: TLS and X.509 (libmbedtls, libmbedx509) on top of TF-PSA-Crypto 1.x (libtfpsacrypto, the PSA Crypto API), which the release tarball carries in tf-psa-crypto/ and builds in the same tree. The legacy crypto API of 3.x is gone: applications use psa/crypto.h.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH mbedtls`.

### 5. What it installs

137 files under `/usr/local`: 12 shared-library entries, 109 headers.

```
/usr/local/lib/libmbedcrypto.so
/usr/local/lib/libmbedcrypto.so.18
/usr/local/lib/libmbedcrypto.so.4.3.0
/usr/local/lib/libmbedtls.so
/usr/local/lib/libmbedtls.so.24
/usr/local/lib/libmbedtls.so.4.3.0
/usr/local/lib/libmbedx509.so
/usr/local/lib/libmbedx509.so.4.3.0
/usr/local/lib/libmbedx509.so.9
/usr/local/lib/libtfpsacrypto.so
/usr/local/lib/libtfpsacrypto.so.1.3.0
/usr/local/lib/libtfpsacrypto.so.2
```

The complete list is `stage/<arch>/.manifest/mbedtls` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa mbedtls
ls dists/8.0/*/ | grep '^mbedtls-'
```

This writes `mbedtls-<ver>-r0.tar.gz` (run time) and `mbedtls-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add mbedtls
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/mbedtls-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/mbedtls-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_mbedtls`](../../tests/src/) links mbedtls the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-mbedtls`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-mbedtls
/usr/local/bin/qnx-port-tests/test_mbedtls
```

```
== mbedtls ==
  ok   ...
PASS mbedtls
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_mbedtls` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_mbedtls`](../../tests/src/) -- a program linked against mbedtls the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - mbedtls_sha256
   - sha256(\"abc\") matches known vector
   - mbedtls_version_get_number() is 4.x or later
   - psa_crypto_init
   - PSA SHA-256(\"abc\") matches FIPS 180-2
   - PSA SHA-512(\"abc\") matches FIPS 180-2
   - PSA multi-part SHA-256 equals the one-shot digest
   - PSA HMAC-SHA-256 matches RFC 4231 case 2
   - PSA HMAC verify rejects a changed tag
   - PSA AES-128-ECB matches FIPS 197
   - PSA AES-128-ECB decrypts back
   - PSA AES-128-GCM ciphertext and tag match the GCM spec
   - PSA AES-128-GCM decrypts back
   - PSA AES-128-GCM rejects a changed tag
   - PSA deterministic ECDSA P-256 matches RFC 6979
   - PSA ECDSA verify accepts the message and rejects a changed one
   - psa_generate_random gives distinct non-zero output
   - mbedtls_x509_crt_parse (PEM)
   - certificate subject
   - certificate serial 0x1234
   - certificate notAfter 2126-11-26
   - certificate DER SHA-256 fingerprint
   - self-signed certificate verifies against itself (name qnx-test.local)
   - verification flags a wrong host name
   - generate a P-256 key pair and copy it into a PK context
   - ... and 1 more

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64 virt (mkqnximage image + SDP runtime libraries) | bundle | – | ✅ PASS | 2026-10-30 | – |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | mbedtls 3.6.2-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/mbedtls-3.6.2-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mbedtls 3.6.2-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/aarch64le/mbedtls-3.6.2-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mbedtls 3.6.2-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/aarch64le/mbedtls-3.6.2-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mbedtls 4.3.0-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/aarch64le/mbedtls-4.3.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mbedtls 4.3.0-r1 | ✅ PASS | 2026-12-22 | [log](../../tests/logs/8.0.6/aarch64le/mbedtls-4.3.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mbedtls 4.3.0-r2 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/mbedtls-4.3.0-r2.log) |
| x86_64 | QEMU x86_64 (mkqnximage image + SDP runtime libraries) | bundle | – | ✅ PASS | 2026-10-30 | – |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | mbedtls 3.6.2-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/mbedtls-3.6.2-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mbedtls 3.6.2-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/mbedtls-3.6.2-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mbedtls 3.6.2-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/mbedtls-3.6.2-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mbedtls 4.3.0-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/x86_64/mbedtls-4.3.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mbedtls 4.3.0-r1 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/mbedtls-4.3.0-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **4.3.0**. Kept from earlier: `3.6.2` ([recipe and patches](versions/3.6.2/)), `3.6.8` ([recipe and patches](versions/3.6.8/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add mbedtls=<version>`), sources in `ported/mbedtls/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates mbedtls`; port one with `scripts/port-update mbedtls`.

<details><summary>recipe.sh</summary>

```bash
# mbedtls 4.x: TLS and X.509 (libmbedtls, libmbedx509) on top of
# TF-PSA-Crypto 1.x (libtfpsacrypto, the PSA Crypto API), which the release
# tarball carries in tf-psa-crypto/ and builds in the same tree. The legacy
# crypto API of 3.x is gone: applications use psa/crypto.h.
VERSION=4.3.0
TARBALL=https://github.com/Mbed-TLS/mbedtls/releases/download/mbedtls-4.3.0/mbedtls-4.3.0.tar.bz2
SHA256=1c87cba094cb40f097ebe0eba440a74939b71dab4e1d0d566bc90749ff381d18
CMAKE_ARGS_EXTRA=( -DUSE_SHARED_MBEDTLS_LIBRARY=ON -DUSE_STATIC_MBEDTLS_LIBRARY=ON
                   -DENABLE_TESTING=OFF -DENABLE_PROGRAMS=OFF
                   -DCMAKE_POSITION_INDEPENDENT_CODE=ON )
do_install() {
  DESTDIR="$STAGE" cmake --install "$B" || return 1
  # Upstream installs libmbedcrypto.so.<version> and libmbedcrypto.a, the
  # historical names, as byte copies of libtfpsacrypto -- the shared one
  # keeps the soname libtfpsacrypto.so.2. A program that reaches the library
  # by both names (dlopen of libmbedcrypto.so.18 next to a DT_NEEDED
  # libtfpsacrypto.so.2) could map two copies, each with its own PSA key
  # store and RNG state: make the old names links to the one library.
  local l="$STAGE$PREFIX/lib" t
  t=$(cd "$l" && ls libtfpsacrypto.so.*.*.* | head -n 1)
  [ -n "$t" ] && [ -f "$l/libmbedcrypto.so.$VERSION" ] && ln -sf "$t" "$l/libmbedcrypto.so.$VERSION"
  [ -f "$l/libmbedcrypto.a" ] && ln -sf libtfpsacrypto.a "$l/libmbedcrypto.a"
  return 0
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
