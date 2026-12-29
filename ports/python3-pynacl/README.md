# python3-pynacl 1.6.2

> Python binding to libsodium (boxes, signatures, hashing, password hashing)

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://files.pythonhosted.org/packages/d9/9a/4019b524b03a13438637b11538c82781a5eda427394380381af8f04f467a/pynacl-1.6.2.tar.gz |
| SHA-256 | `018494d6d696ae03c7e656e5e74cdfd8ea1326962cc401bcf018f1ed8436811c` |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | [`python3`](../python3/) [`libsodium`](../libsodium/) [`python3-cffi`](../python3-cffi/) |
| Run-time dependencies | [`libsodium`](../libsodium/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_python3_pynacl`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `python3-pynacl`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`python3-pynacl`](https://openqnx.github.io/oss/package/x86_64/python3-pynacl.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/python3-pynacl.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add python3-pynacl` (dependencies come along); one version: `apk add python3-pynacl=<version>` | `apk del python3-pynacl` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install python3-pynacl` (dependencies first) | `oss-get remove python3-pynacl` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-python3-pynacl && /usr/local/bin/qnx-port-tests/test_python3_pynacl    # its on-target test, from tests-8.0.6-<arch>-p
apk del python3-pynacl qnx-test-python3-pynacl
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/python3-pynacl.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/python3-pynacl.list
rm var/lib/manual/python3-pynacl.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild python3-pynacl` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (18 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild python3 libsodium python3-cffi
```

<details><summary>Full build chain (18)</summary>

[`bzip2`](../bzip2/) [`expat`](../expat/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libsodium`](../libsodium/) [`libunistring`](../libunistring/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`python3`](../python3/) [`python3-cffi`](../python3-cffi/) [`python3-cparser`](../python3-cparser/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
URL=https://files.pythonhosted.org/packages/d9/9a/4019b524b03a13438637b11538c82781a5eda427394380381af8f04f467a/pynacl-1.6.2.tar.gz
mkdir -p dist src/python3-pynacl
curl -fL -o dist/$(basename $URL) $URL
echo "018494d6d696ae03c7e656e5e74cdfd8ea1326962cc401bcf018f1ed8436811c  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/python3-pynacl --strip-components=1
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/python3-pynacl; B=build/$QNX_ARCH/python3-pynacl; mkdir -p $B
```

```bash
do_configure() { qnx_py_venv "setuptools>=77" "cffi>=2.0.0"; }
```

```bash
do_build() {
  rm -rf "$S/build"   # setuptools' build tree is in the source: no stale objects
  SODIUM_INSTALL=system \
  CFLAGS="-O2 -D_QNX_SOURCE -I$STAGE$PREFIX/include/python$QNX_PYV $QNX_PREFIX_MAP_FLAGS -I$STAGE$PREFIX/include" \
  LDFLAGS="-L$STAGE$PREFIX/lib" qnx_py_wheel
}
```

```bash
do_install() { qnx_py_install; }
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- PyNaCl: Python binding to libsodium -- public-key boxes (Curve25519, XSalsa20-Poly1305), sealed boxes, secret boxes and AEADs (XChaCha20-Poly1305, ...), Ed25519 signatures, BLAKE2b/SHA-256/SHA-512 and SipHash, password hashing (Argon2id/Argon2i, scrypt), key exchange and the low level nacl.bindings. paramiko uses it for Ed25519 keys. The extension (nacl._sodium) is generated by cffi on the build machine (the venv's cffi, API mode) and cross compiled like cffi itself (scripts/lib/pywheel.sh). SODIUM_INSTALL=system: it links the ported libsodium (ports/libsodium, libsodium.so) instead of configuring and building the copy bundled in the source distribution (1.0.20, statically linked by default).
- The extension links libsodium; cffi is imported at run time (Requires-Dist: cffi >= 2.0.0).

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH python3-pynacl`.

### 5. What it installs

38 files under `/usr/local`.

The complete list is `stage/<arch>/.manifest/python3-pynacl` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa python3-pynacl
ls dists/8.0/*/ | grep '^python3-pynacl-'
```

This writes `python3-pynacl-<ver>-r0.tar.gz` (run time), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add python3-pynacl
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/python3-pynacl-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/python3-pynacl-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_python3_pynacl`](../../tests/src/) links python3-pynacl the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-python3-pynacl`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-p`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-python3-pynacl
/usr/local/bin/qnx-port-tests/test_python3_pynacl
```

```
== python3-pynacl ==
  ok   ...
PASS python3-pynacl
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_python3_pynacl` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_python3_pynacl`](../../tests/src/) -- a program linked against python3-pynacl the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - ffi
   - the installed distribution has the module's version
   - libsodium is a full build (Ed25519 arithmetic, scrypt, SipHash-x: not the minimal one)
   - Ed25519 RFC 8032 test 1: public key
   - Ed25519 RFC 8032 test 1: signature of the empty message
   - verify: detached signature and signed message
   - a changed signature, a changed message and the wrong key raise BadSignatureError
   - generated keys differ; sign and verify with the Base64 encoder
   - Ed25519 keys converted to Curve25519: private and public agree
   - signatures are deterministic; keys compare equal
   - X25519 RFC 7748 6.1: both public keys
   - X25519 RFC 7748 6.1: the shared secret, from both sides
   - Box: the precomputed key of the NaCl test vector
   - Box.encrypt: the NaCl box ciphertext (131 bytes of plaintext)
   - Box.decrypt from the other side
   - SecretBox with that key gives the same ciphertext (XSalsa20-Poly1305)
   - a changed ciphertext, nonce or key: CryptoError
   - encrypt without a nonce picks a random one each time
   - SealedBox: only the recipient's private key opens it
   - wrong key and nonce lengths are errors
   - key exchange (kx): client and server derive the same pair of session keys
   - XChaCha20-Poly1305: decrypt
   - a different AAD fails authentication
   - nacl.secret.Aead is XChaCha20-Poly1305: same vector, AAD checked
   - secretstream: a chunk out of order is refused
   - ... and 18 more

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-pynacl 1.6.2-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/python3-pynacl-1.6.2-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-pynacl 1.6.2-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/python3-pynacl-1.6.2-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.6.2**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add python3-pynacl=<version>`), sources in `ported/python3-pynacl/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates python3-pynacl`; port one with `scripts/port-update python3-pynacl`.

<details><summary>recipe.sh</summary>

```bash
# PyNaCl: Python binding to libsodium -- public-key boxes (Curve25519,
# XSalsa20-Poly1305), sealed boxes, secret boxes and AEADs
# (XChaCha20-Poly1305, ...), Ed25519 signatures, BLAKE2b/SHA-256/SHA-512
# and SipHash, password hashing (Argon2id/Argon2i, scrypt), key exchange
# and the low level nacl.bindings. paramiko uses it for Ed25519 keys.
# The extension (nacl._sodium) is generated by cffi on the build machine
# (the venv's cffi, API mode) and cross compiled like cffi itself
# (scripts/lib/pywheel.sh). SODIUM_INSTALL=system: it links the ported
# libsodium (ports/libsodium, libsodium.so) instead of configuring and
# building the copy bundled in the source distribution (1.0.20, statically
# linked by default).
VERSION=1.6.2
TARBALL=https://files.pythonhosted.org/packages/d9/9a/4019b524b03a13438637b11538c82781a5eda427394380381af8f04f467a/pynacl-1.6.2.tar.gz
SHA256=018494d6d696ae03c7e656e5e74cdfd8ea1326962cc401bcf018f1ed8436811c
DEPS="python3 libsodium python3-cffi"
# The extension links libsodium; cffi is imported at run time
# (Requires-Dist: cffi >= 2.0.0).
RUNTIME_DEPS="python3 libsodium python3-cffi"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_sdist; }
do_configure() { qnx_py_venv "setuptools>=77" "cffi>=2.0.0"; }
do_build() {
  rm -rf "$S/build"   # setuptools' build tree is in the source: no stale objects
  SODIUM_INSTALL=system \
  CFLAGS="-O2 -D_QNX_SOURCE -I$STAGE$PREFIX/include/python$QNX_PYV $QNX_PREFIX_MAP_FLAGS -I$STAGE$PREFIX/include" \
  LDFLAGS="-L$STAGE$PREFIX/lib" qnx_py_wheel
}
do_install() { qnx_py_install; }
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
