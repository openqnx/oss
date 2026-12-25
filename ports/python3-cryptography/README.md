# python3-cryptography 51.0.1

> Cryptographic recipes and primitives for Python (X.509, Fernet, AEAD, keys) on OpenSSL

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://files.pythonhosted.org/packages/e5/a7/3c9b78fd33e9c264b88fb9233dba784eb3516c892386b404f93e4cb5c68b/cryptography-51.0.1.tar.gz |
| SHA-256 | `1f763c5bcb70bd3edcf94ba085ea576de3e1f8ca77703b7c06838a67762d7483` |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | [`python3`](../python3/) [`python3-maturin`](../python3-maturin/) [`rust`](../rust/) [`openssl`](../openssl/) [`python3-cffi`](../python3-cffi/) |
| Run-time dependencies | [`openssl`](../openssl/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_python3_cryptography`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `python3-cryptography`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`python3-cryptography`](https://openqnx.github.io/oss/package/x86_64/python3-cryptography.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/python3-cryptography.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add python3-cryptography` (dependencies come along); one version: `apk add python3-cryptography=<version>` | `apk del python3-cryptography` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install python3-cryptography` (dependencies first) | `oss-get remove python3-cryptography` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-python3-cryptography && /usr/local/bin/qnx-port-tests/test_python3_cryptography    # its on-target test, from tests-8.0.6-<arch>-p
apk del python3-cryptography qnx-test-python3-cryptography
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/python3-cryptography.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/python3-cryptography.list
rm var/lib/manual/python3-cryptography.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild python3-cryptography` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (19 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild python3 python3-maturin rust openssl python3-cffi
```

<details><summary>Full build chain (19)</summary>

[`bzip2`](../bzip2/) [`expat`](../expat/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libunistring`](../libunistring/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`python3`](../python3/) [`python3-cffi`](../python3-cffi/) [`python3-cparser`](../python3-cparser/) [`python3-maturin`](../python3-maturin/) [`readline`](../readline/) [`rust`](../rust/) [`sqlite`](../sqlite/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
URL=https://files.pythonhosted.org/packages/e5/a7/3c9b78fd33e9c264b88fb9233dba784eb3516c892386b404f93e4cb5c68b/cryptography-51.0.1.tar.gz
mkdir -p dist src/python3-cryptography
curl -fL -o dist/$(basename $URL) $URL
echo "1f763c5bcb70bd3edcf94ba085ea576de3e1f8ca77703b7c06838a67762d7483  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/python3-cryptography --strip-components=1
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

More QNX changes, outside the main source tree:

- [`crate-patches/`](crate-patches/) — 1 patches for Rust crates the build uses, each applied to the released crate at the version Cargo.lock pins

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/python3-cryptography; B=build/$QNX_ARCH/python3-cryptography; mkdir -p $B
```

```bash
do_patch() { qnx_pyrust_crates "$SRCROOT"; }
```

```bash
do_configure() { qnx_py_venv "cffi>=2.0.0" "setuptools>=77"; }
```

```bash
do_build() {
  OPENSSL_DIR="$STAGE$PREFIX" OPENSSL_LIB_DIR="$STAGE$PREFIX/lib" OPENSSL_INCLUDE_DIR="$STAGE$PREFIX/include" \
  OPENSSL_NO_VENDOR=1 qnx_maturin_wheel
}
```

```bash
do_install() { qnx_py_install; }
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- cryptography (pyca): recipes and primitives for Python -- Fernet, X.509 certificates, CSRs and CRLs (parsing, building, verification), PKCS#7/#12, hashes, HMAC, KDFs (HKDF, PBKDF2, Scrypt, Argon2id), symmetric ciphers and AEADs, RSA, EC, Ed25519/Ed448, X25519/X448, DH, serialisation of keys. The backend is OpenSSL, here the ported libssl/libcrypto (ports/openssl, found with OPENSSL_DIR), reached from Rust (the openssl and openssl-sys crates) and from a small cffi-generated C module that the build compiles into the same extension (src/_cffi_src, run with the venv's cffi). A PyO3 extension module (cryptography.hazmat.bindings._rust) built with maturin for the QNX target (scripts/lib/pyrust.sh); the Python package (src/cryptography) goes into the same wheel. Cargo.lock in the source distribution pins the crates.
- The extension links libssl and libcrypto; cffi is imported at run time.
- libc at 0.2.191 (the lock's), target-lexicon at 0.13.6 with crate-patches/ (see scripts/lib/pyrust.sh). The cc crate of the lock (1.12.0) knows QNX (qcc/q++ with -V, ntoARCH-ar). The QNX port of cryptography (github.com/qnx-ports/cryptography, tag qnx-50.0.0_p0) replaces libc, cc and target-lexicon, for target_os = "qnx".
- The build script runs src/_cffi_src/build_openssl.py with PYO3_PYTHON (the venv's): it needs cffi and setuptools there.
- openssl-sys reads OPENSSL_DIR (lib/ and include/ under it) rather than asking the build machine's pkg-config; the libraries are linked as shared ones. The cffi module's C is compiled with the target's Python headers, which the build script derives from PYO3_CROSS_LIB_DIR.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH python3-cryptography`.

### 5. What it installs

119 files under `/usr/local`.

The complete list is `stage/<arch>/.manifest/python3-cryptography` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa python3-cryptography
ls dists/8.0/*/ | grep '^python3-cryptography-'
```

This writes `python3-cryptography-<ver>-r0.tar.gz` (run time) and `python3-cryptography-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add python3-cryptography
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/python3-cryptography-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/python3-cryptography-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_python3_cryptography`](../../tests/src/) links python3-cryptography the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-python3-cryptography`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-p`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-python3-cryptography
/usr/local/bin/qnx-port-tests/test_python3_cryptography
```

```
== python3-cryptography ==
  ok   ...
PASS python3-cryptography
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_python3_cryptography` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_python3_cryptography`](../../tests/src/) -- a program linked against python3-cryptography the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - SHA-256('abc') (FIPS 180-2)
   - SHA-512('')
   - SHA3-256('abc') (FIPS 202)
   - BLAKE2b-512('abc') (RFC 7693)
   - HMAC-SHA256, RFC 4231 test case 2
   - HMAC verify() refuses a wrong tag
   - AES-128 block (FIPS-197 appendix C.1)
   - AES-256 block (FIPS-197 appendix C.3)
   - AES-128-GCM, test case 2 of the GCM specification (ciphertext and tag)
   - …: round trip; a changed byte or other associated data is refused
   - AES-CBC: first block of zeros under a zero key is 66e94bd4...
   - PBKDF2-HMAC-SHA256, 1 iteration
   - PBKDF2-HMAC-SHA256, 4096 iterations
   - HKDF-SHA256, RFC 5869 test case 1
   - scrypt N=1024 r=8 p=16, RFC 7914
   - Ed25519, RFC 8032 test 1: public key and signature
   - Ed25519 verify() refuses another message
   - X25519 shared secret, RFC 7748 section 6.1
   - ECDH on P-256: both sides get the same secret
   - ECDSA P-256: a signature verifies, and not for other data
   - RSA-2048 key generation
   - RSA PSS signature (256 bytes) and OAEP encryption
   - an encrypted PKCS#8 PEM loads back to the same key
   - a wrong password is refused
   - Fernet round trip, within a ttl
   - ... and 8 more

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-cryptography 51.0.1-r0 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/python3-cryptography-51.0.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-cryptography 51.0.1-r1 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/python3-cryptography-51.0.1-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-cryptography 51.0.1-r2 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/aarch64le/python3-cryptography-51.0.1-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-cryptography 51.0.1-r0 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/python3-cryptography-51.0.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-cryptography 51.0.1-r1 | ✅ PASS | 2026-12-23 | [log](../../tests/logs/8.0.6/x86_64/python3-cryptography-51.0.1-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-cryptography 51.0.1-r2 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/x86_64/python3-cryptography-51.0.1-r2.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **51.0.1**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add python3-cryptography=<version>`), sources in `ported/python3-cryptography/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates python3-cryptography`; port one with `scripts/port-update python3-cryptography`.

<details><summary>recipe.sh</summary>

```bash
# cryptography (pyca): recipes and primitives for Python -- Fernet, X.509
# certificates, CSRs and CRLs (parsing, building, verification), PKCS#7/#12,
# hashes, HMAC, KDFs (HKDF, PBKDF2, Scrypt, Argon2id), symmetric ciphers and
# AEADs, RSA, EC, Ed25519/Ed448, X25519/X448, DH, serialisation of keys.
# The backend is OpenSSL, here the ported libssl/libcrypto (ports/openssl,
# found with OPENSSL_DIR), reached from Rust (the openssl and openssl-sys
# crates) and from a small cffi-generated C module that the build compiles
# into the same extension (src/_cffi_src, run with the venv's cffi).
# A PyO3 extension module (cryptography.hazmat.bindings._rust) built with
# maturin for the QNX target (scripts/lib/pyrust.sh); the Python package
# (src/cryptography) goes into the same wheel. Cargo.lock in the source
# distribution pins the crates.
VERSION=51.0.1
TARBALL=https://files.pythonhosted.org/packages/e5/a7/3c9b78fd33e9c264b88fb9233dba784eb3516c892386b404f93e4cb5c68b/cryptography-51.0.1.tar.gz
SHA256=1f763c5bcb70bd3edcf94ba085ea576de3e1f8ca77703b7c06838a67762d7483
DEPS="python3 python3-maturin rust openssl python3-cffi"
# The extension links libssl and libcrypto; cffi is imported at run time.
RUNTIME_DEPS="python3 openssl python3-cffi"
BUILDSYS=custom
source "$WS/scripts/lib/pyrust.sh"
# libc at 0.2.191 (the lock's), target-lexicon at 0.13.6 with
# crate-patches/ (see scripts/lib/pyrust.sh). The cc crate of the lock
# (1.12.0) knows QNX (qcc/q++ with -V, ntoARCH-ar). The QNX port of
# cryptography (github.com/qnx-ports/cryptography, tag qnx-50.0.0_p0)
# replaces libc, cc and target-lexicon, for target_os = "qnx".
PYRUST_CRATES="libc|0.2.191|- target-lexicon|0.13.6|8c447be3a2abfa84b2d91680c56600bd6b2873866de27b36ec911be705e291da"
do_fetch() { qnx_py_fetch_sdist; }
do_patch() { qnx_pyrust_crates "$SRCROOT"; }
# The build script runs src/_cffi_src/build_openssl.py with PYO3_PYTHON
# (the venv's): it needs cffi and setuptools there.
do_configure() { qnx_py_venv "cffi>=2.0.0" "setuptools>=77"; }
# openssl-sys reads OPENSSL_DIR (lib/ and include/ under it) rather than
# asking the build machine's pkg-config; the libraries are linked as shared
# ones. The cffi module's C is compiled with the target's Python headers,
# which the build script derives from PYO3_CROSS_LIB_DIR.
do_build() {
  OPENSSL_DIR="$STAGE$PREFIX" OPENSSL_LIB_DIR="$STAGE$PREFIX/lib" OPENSSL_INCLUDE_DIR="$STAGE$PREFIX/include" \
  OPENSSL_NO_VENDOR=1 qnx_maturin_wheel
}
do_install() { qnx_py_install; }
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
