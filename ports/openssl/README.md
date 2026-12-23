# openssl 4.1.1

> Toolkit and libraries for TLS, DTLS, QUIC and general cryptography

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://github.com/openssl/openssl.git (tag `openssl-4.1.1`) |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_openssl`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `openssl` (programs, shared libraries, run-time data) and `openssl-dev` (headers, pkg-config/CMake files, static libraries; needs `openssl`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`openssl`](https://openqnx.github.io/oss/package/x86_64/openssl.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/openssl.html)) · [`openssl-dev`](https://openqnx.github.io/oss/package/x86_64/openssl-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/openssl-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add openssl` (dependencies come along); one version: `apk add openssl=<version>` | `apk del openssl` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install openssl` (dependencies first) | `oss-get remove openssl` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`openssl-dev` the same way, by its own name (`apk add openssl-dev`, `oss-get install openssl-dev`, by hand with its own file and list `openssl-dev.list`); remove it before `openssl`, which it needs.

```sh
# on the QNX target, as root
apk add openssl openssl-dev
apk add qnx-test-openssl && /usr/local/bin/qnx-port-tests/test_openssl    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del openssl openssl-dev qnx-test-openssl
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/openssl.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/openssl.list
rm var/lib/manual/openssl.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild openssl` performs exactly the same steps (2–5) in one command.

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
git clone --depth 1 -b openssl-4.1.1 --recurse-submodules --shallow-submodules \
    https://github.com/openssl/openssl.git src/openssl
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/openssl; B=build/$QNX_ARCH/openssl; mkdir -p $B
```

```bash
do_configure() {
  cp "$RECIPE_DIR/openssl/files/50-qnx.conf" "$S/Configurations/50-qnx.conf"
  cd "$B"
  # no-asm: the perlasm backends emit GNU-as syntax that qcc's assembler driver
  # does not accept for every module; correctness first, revisit for perf later.
  perl "$S/Configure" "qnx-$QNX_ARCH" \
      --prefix="$PREFIX" --openssldir="$PREFIX/ssl" \
      --libdir=lib \
      shared no-asm no-tests no-docs no-apps threads \
      -D_QNX_SOURCE
}
```

```bash
do_build()   { make -C "$B" -j"$(nproc)"; }
```

```bash
do_install() { make -C "$B" DESTDIR="$STAGE" install_sw; }
```

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH openssl`.

### 5. What it installs

156 files under `/usr/local`: 4 shared-library entries, 144 headers.

```
/usr/local/lib/libcrypto.so
/usr/local/lib/libcrypto.so.4
/usr/local/lib/libssl.so
/usr/local/lib/libssl.so.4
```

The complete list is `stage/<arch>/.manifest/openssl` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa openssl
ls dists/8.0/*/ | grep '^openssl-'
```

This writes `openssl-<ver>-r0.tar.gz` (run time) and `openssl-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add openssl
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/openssl-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/openssl-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_openssl`](../../tests/src/) links openssl the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-openssl`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-openssl
/usr/local/bin/qnx-port-tests/test_openssl
```

```
== openssl ==
  ok   ...
PASS openssl
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_openssl` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_openssl`](../../tests/src/) -- a program linked against openssl the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - run-time libcrypto major == header OPENSSL_VERSION_MAJOR
   - EVP_MD_CTX_new
   - sha256 init
   - sha256 update
   - sha256 final
   - sha256(\"abc\") matches known vector
   - HMAC-SHA256 matches RFC 4231 case 2
   - AES-128 matches FIPS-197 C.1
   - RAND_bytes
   - SSL_CTX_new(TLS_method())
   - SSL_CTX_set_min_proto_version(TLS1_2_VERSION)

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64 virt (mkqnximage image + SDP runtime libraries) | bundle | – | ✅ PASS | 2026-10-30 | – |
| aarch64le | QEMU aarch64 virt, vanilla mkqnximage image | apk:local-dists | openssl 3.5.1-r0 | ✅ PASS | 2026-10-30 | [log](../../tests/logs/aarch64le/openssl-3.5.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | openssl 3.5.1-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/openssl-3.5.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | openssl 3.5.1-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/aarch64le/openssl-3.5.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | openssl 3.5.1-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/aarch64le/openssl-3.5.1-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | openssl 3.5.10-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/aarch64le/openssl-3.5.10-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | openssl 4.1.1-r0 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/openssl-4.1.1-r0.log) |
| x86_64 | QEMU x86_64 (mkqnximage image + SDP runtime libraries) | bundle | – | ✅ PASS | 2026-10-30 | – |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | – | ✅ PASS | 2026-10-30 | – |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | openssl 3.5.1-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/openssl-3.5.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | openssl 3.5.1-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/openssl-3.5.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | openssl 3.5.1-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/openssl-3.5.1-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | openssl 3.5.10-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/x86_64/openssl-3.5.10-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | openssl 4.1.1-r0 | ✅ PASS | 2026-12-23 | [log](../../tests/logs/8.0.6/x86_64/openssl-4.1.1-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **4.1.1**. Kept from earlier: `3.5.1` ([recipe and patches](versions/3.5.1/)), `3.5.10` ([recipe and patches](versions/3.5.10/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add openssl=<version>`), sources in `ported/openssl/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates openssl`; port one with `scripts/port-update openssl`.

<details><summary>recipe.sh</summary>

```bash
VERSION=4.1.1; GIT=https://github.com/openssl/openssl.git; REF=openssl-4.1.1
BUILDSYS=custom

do_configure() {
  cp "$RECIPE_DIR/openssl/files/50-qnx.conf" "$S/Configurations/50-qnx.conf"
  cd "$B"
  # no-asm: the perlasm backends emit GNU-as syntax that qcc's assembler driver
  # does not accept for every module; correctness first, revisit for perf later.
  perl "$S/Configure" "qnx-$QNX_ARCH" \
      --prefix="$PREFIX" --openssldir="$PREFIX/ssl" \
      --libdir=lib \
      shared no-asm no-tests no-docs no-apps threads \
      -D_QNX_SOURCE
}
do_build()   { make -C "$B" -j"$(nproc)"; }
do_install() { make -C "$B" DESTDIR="$STAGE" install_sw; }
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
