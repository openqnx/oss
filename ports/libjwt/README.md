# libjwt 3.8.0

> JSON Web Token (JWT, JWK/JWKS, JWE) library for C, with command line tools

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/benmcollins/libjwt.git (tag `v3.8.0`) |
| Build system | CMake |
| QNX patches | 1 |
| Build dependencies | [`jansson`](../jansson/) [`openssl`](../openssl/) |
| Run-time dependencies | [`jansson`](../jansson/) [`openssl`](../openssl/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_libjwt`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `libjwt` (programs, shared libraries, run-time data) and `libjwt-dev` (headers, pkg-config/CMake files, static libraries; needs `libjwt`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`libjwt`](https://openqnx.github.io/oss/package/x86_64/libjwt.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libjwt.html)) · [`libjwt-dev`](https://openqnx.github.io/oss/package/x86_64/libjwt-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libjwt-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add libjwt` (dependencies come along); one version: `apk add libjwt=<version>` | `apk del libjwt` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install libjwt` (dependencies first) | `oss-get remove libjwt` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`libjwt-dev` the same way, by its own name (`apk add libjwt-dev`, `oss-get install libjwt-dev`, by hand with its own file and list `libjwt-dev.list`); remove it before `libjwt`, which it needs.

```sh
# on the QNX target, as root
apk add libjwt libjwt-dev
apk add qnx-test-libjwt && /usr/local/bin/qnx-port-tests/test_libjwt    # its on-target test, from tests-8.0.6-<arch>-l
apk del libjwt libjwt-dev qnx-test-libjwt
```

By hand (B-2), from the release `packages-8.0.6-<arch>-l`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-l/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/libjwt.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/libjwt.list
rm var/lib/manual/libjwt.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild libjwt` performs exactly the same steps (2–5) in one command.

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
./scripts/qnxbuild jansson openssl
```

### 2. Get the upstream source

```bash
git clone --depth 1 -b v3.8.0 --recurse-submodules --shallow-submodules \
    https://github.com/benmcollins/libjwt.git src/libjwt
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/libjwt < ports/libjwt/patches/0001-preprocess-with-compiler-target.patch
```

**[`0001-preprocess-with-compiler-target.patch`](patches/0001-preprocess-with-compiler-target.patch)** — Pass the compiler target to the preprocessing commands.

> jwt-builder.i, jwt-checker.i, jwe-builder.i and jwe-checker.i are made by
> running "${CMAKE_C_COMPILER} -E" by hand. QNX's compiler driver, qcc, picks
> the target (x86_64 or aarch64le) with -V<target>, which CMake keeps in
> CMAKE_C_COMPILER_TARGET and adds to its own compile and link rules only:
> the hand-written commands ran qcc without a target. Add the target option
> (CMAKE_C_COMPILE_OPTIONS_TARGET, "-V" for qcc and "--target=" for clang)
> when the toolchain sets one.

Touches: `CMakeLists.txt` · Upstream status: Pending

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/libjwt -B build/$QNX_ARCH/libjwt -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DWITH_OPENSSL=ON \
      -DWITH_GNUTLS=OFF \
      -DWITH_MBEDTLS=OFF \
      -DWITH_LIBCURL=OFF \
      -DWITH_TESTS=OFF \
      -DCMAKE_DISABLE_FIND_PACKAGE_Doxygen=ON
cmake --build build/$QNX_ARCH/libjwt -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/libjwt
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- libjwt: JSON Web Tokens in C (RFC 7519): build and sign tokens, verify and check their claims, with JWK/JWKS key sets (RFC 7517) and JWE. Algorithms HS256/384/512, RS256/384/512, PS256/384/512, ES256/384/512, ES256K, EdDSA. Tools: jwt-generate, jwt-verify, jwk2key, key2jwk, jwe-encrypt, jwe-decrypt.
- jansson: the JSON of headers, claims and keys. openssl: every signature and key operation (the one crypto backend built here).
- WITH_GNUTLS is "auto detect" upstream: off, so that the library does not pick up a second crypto backend when gnutls happens to be staged. WITH_LIBCURL (fetching a JWKS from a URL inside the library) stays at upstream's default, off: an application loads the key set from a file or a buffer it fetched itself. WITH_TESTS: upstream's test suite needs the "check" library and is run on the build machine. Doxygen: when the build machine has it, upstream generates and installs man3 pages and HTML; not looked for, so that every build installs the same files.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH libjwt`.

### 5. What it installs

23 files under `/usr/local`: 3 shared-library entries, 6 programs, 2 headers.

```
/usr/local/lib/libjwt.so
/usr/local/lib/libjwt.so.14
/usr/local/lib/libjwt.so.14.5.0
/usr/local/bin/jwe-decrypt
/usr/local/bin/jwe-encrypt
/usr/local/bin/jwk2key
/usr/local/bin/jwt-generate
/usr/local/bin/jwt-verify
/usr/local/bin/key2jwk
```

The complete list is `stage/<arch>/.manifest/libjwt` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa libjwt
ls dists/8.0/*/ | grep '^libjwt-'
```

This writes `libjwt-<ver>-r0.tar.gz` (run time) and `libjwt-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add libjwt
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/libjwt-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/libjwt-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_libjwt`](../../tests/src/) links libjwt the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-libjwt`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-l`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-libjwt
/usr/local/bin/qnx-port-tests/test_libjwt
```

```
== libjwt ==
  ok   ...
PASS libjwt
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_libjwt` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_libjwt`](../../tests/src/) -- a program linked against libjwt the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - oct JWK loaded: 256-bit HMAC key
   - HS256, empty claims: the token is the externally computed one
   - an externally made HS256 token verifies
   - verified token: alg HS256
   - claim iss = \"qnx-port-test\"
   - claim n = 7 (integer)
   - claim admin = true (boolean)
   - asking for the integer as a string: type error
   - a claim that is not there: no-exist error
   - a changed payload is refused
   - a changed signature is refused
   - an \"alg\":\"none\" token is refused
   - an HS512 token is refused by a checker pinned to HS256
   - garbage is refused
   - another (generated) HMAC key does not verify it
   - RFC 7638 SHA-256 thumbprint of the key
   - algorithm names: ES384, PS256, bogus -> invalid
   - builder: four claims set; setting iss again without replace: exists
   - builder: token with claims generated
   - checker pinned to iss=issuer-a accepts it
   - claim level = 42 comes back
   - claim cfg comes back as JSON with the array [1,2,3]
   - iat was added by the builder
   - checker pinned to iss=issuer-x refuses it
   - JWKS with two keys: count 2
   - ... and 7 more

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libjwt 3.8.0-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/libjwt-3.8.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libjwt 3.8.0-r1 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/libjwt-3.8.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libjwt 3.8.0-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/libjwt-3.8.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libjwt 3.8.0-r1 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/libjwt-3.8.0-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **3.8.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add libjwt=<version>`), sources in `ported/libjwt/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates libjwt`; port one with `scripts/port-update libjwt`.

<details><summary>recipe.sh</summary>

```bash
# libjwt: JSON Web Tokens in C (RFC 7519): build and sign tokens, verify and
# check their claims, with JWK/JWKS key sets (RFC 7517) and JWE. Algorithms
# HS256/384/512, RS256/384/512, PS256/384/512, ES256/384/512, ES256K, EdDSA.
# Tools: jwt-generate, jwt-verify, jwk2key, key2jwk, jwe-encrypt, jwe-decrypt.
VERSION=3.8.0; GIT=https://github.com/benmcollins/libjwt.git; REF=v3.8.0
# jansson: the JSON of headers, claims and keys. openssl: every signature and
# key operation (the one crypto backend built here).
DEPS="jansson openssl"
# WITH_GNUTLS is "auto detect" upstream: off, so that the library does not
# pick up a second crypto backend when gnutls happens to be staged.
# WITH_LIBCURL (fetching a JWKS from a URL inside the library) stays at
# upstream's default, off: an application loads the key set from a file or a
# buffer it fetched itself.
# WITH_TESTS: upstream's test suite needs the "check" library and is run on
# the build machine.
# Doxygen: when the build machine has it, upstream generates and installs man3
# pages and HTML; not looked for, so that every build installs the same files.
CMAKE_ARGS_EXTRA=( -DWITH_OPENSSL=ON -DWITH_GNUTLS=OFF -DWITH_MBEDTLS=OFF
                   -DWITH_LIBCURL=OFF -DWITH_TESTS=OFF
                   -DCMAKE_DISABLE_FIND_PACKAGE_Doxygen=ON )
# patches/0001: the *.i files that upstream makes by running the compiler's
# preprocessor by hand get qcc's -V<target> too.
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
