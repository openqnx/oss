# perl-net-ssleay 2.00

> Net::SSLeay, Perl bindings to OpenSSL's libssl and libcrypto (XS)

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://cpan.metacpan.org/authors/id/C/CH/CHRISN/Net-SSLeay-2.00.tar.gz |
| SHA-256 | `627696f75665d85f6ad0a1b46bbe1e2aec0d4e6a194d9b7168c81f477df8923f` |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | [`perl`](../perl/) [`openssl`](../openssl/) [`zlib`](../zlib/) |
| Run-time dependencies | [`openssl`](../openssl/) [`zlib`](../zlib/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_perl_ssl`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `perl-net-ssleay` (programs, shared libraries, run-time data) and `perl-net-ssleay-dev` (headers, pkg-config/CMake files, static libraries; needs `perl-net-ssleay`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`perl-net-ssleay`](https://openqnx.github.io/oss/package/x86_64/perl-net-ssleay.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/perl-net-ssleay.html)) · [`perl-net-ssleay-dev`](https://openqnx.github.io/oss/package/x86_64/perl-net-ssleay-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/perl-net-ssleay-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add perl-net-ssleay` (dependencies come along); one version: `apk add perl-net-ssleay=<version>` | `apk del perl-net-ssleay` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install perl-net-ssleay` (dependencies first) | `oss-get remove perl-net-ssleay` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`perl-net-ssleay-dev` the same way, by its own name (`apk add perl-net-ssleay-dev`, `oss-get install perl-net-ssleay-dev`, by hand with its own file and list `perl-net-ssleay-dev.list`); remove it before `perl-net-ssleay`, which it needs.

```sh
# on the QNX target, as root
apk add perl-net-ssleay perl-net-ssleay-dev
apk add qnx-test-perl-ssl && /usr/local/bin/qnx-port-tests/test_perl_ssl    # its on-target test, from tests-8.0.6-<arch>-p
apk del perl-net-ssleay perl-net-ssleay-dev qnx-test-perl-ssl
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/perl-net-ssleay.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/perl-net-ssleay.list
rm var/lib/manual/perl-net-ssleay.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild perl-net-ssleay` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (4 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild perl openssl zlib
```

<details><summary>Full build chain (4)</summary>

[`libxcrypt`](../libxcrypt/) [`openssl`](../openssl/) [`perl`](../perl/) [`zlib`](../zlib/)
</details>

### 2. Get the upstream source

```bash
URL=https://cpan.metacpan.org/authors/id/C/CH/CHRISN/Net-SSLeay-2.00.tar.gz
mkdir -p dist src/perl-net-ssleay
curl -fL -o dist/$(basename $URL) $URL
echo "627696f75665d85f6ad0a1b46bbe1e2aec0d4e6a194d9b7168c81f477df8923f  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/perl-net-ssleay --strip-components=1
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/perl-net-ssleay; B=build/$QNX_ARCH/perl-net-ssleay; mkdir -p $B
```

```bash
do_configure() {
  local o="$B-openssl" v
  v=$(sed -n 's/^# *define OPENSSL_VERSION_TEXT *"\(.*\)"/\1/p' "$STAGE_SYSROOT$PREFIX/include/openssl/opensslv.h")
  [ -n "$v" ] || { echo "no OPENSSL_VERSION_TEXT in the staged opensslv.h"; return 1; }
  mkdir -p "$o/bin" && ln -sfn "$STAGE_SYSROOT$PREFIX/include" "$o/include" && ln -sfn "$STAGE_SYSROOT$PREFIX/lib" "$o/lib" && \
  printf '#!/bin/sh\necho "%s"\n' "$v" > "$o/bin/openssl" && chmod 755 "$o/bin/openssl" && \
  OPENSSL_PREFIX="$o" qnx_perl_xs_configure
}
```

```bash
do_build() { qnx_perl_xs_make; }
```

```bash
do_install() { qnx_perl_xs_install; }
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- perl-net-ssleay: Net::SSLeay, Perl bindings to OpenSSL's libssl and libcrypto (XS). Built against this tree's OpenSSL. Makefile.PL takes OPENSSL_PREFIX and runs <prefix>/bin/openssl version to learn the version -- a QNX program here. The prefix is a directory next to the build directory (not in it: MakeMaker's MANIFEST check walks the build tree following links, and died in the staging tree's lib/): include/ and lib/ link to the staging tree, and bin/openssl is a script that prints the staged headers' OPENSSL_VERSION_TEXT (what the target's openssl version prints).

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH perl-net-ssleay`.

### 5. What it installs

6 files under `/usr/local`.

The complete list is `stage/<arch>/.manifest/perl-net-ssleay` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa perl-net-ssleay
ls dists/8.0/*/ | grep '^perl-net-ssleay-'
```

This writes `perl-net-ssleay-<ver>-r0.tar.gz` (run time) and `perl-net-ssleay-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add perl-net-ssleay
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/perl-net-ssleay-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/perl-net-ssleay-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_perl_ssl`](../../tests/src/) links perl-net-ssleay the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-perl-ssl`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-p`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-perl-ssl
/usr/local/bin/qnx-port-tests/test_perl_ssl
```

```
== perl-net-ssleay ==
  ok   ...
PASS perl-net-ssleay
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_perl_ssl` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_perl_ssl`](../../tests/src/) -- a program linked against perl-net-ssleay the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`.

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | perl-io-socket-ssl 2.099-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/aarch64le/perl-io-socket-ssl-2.099-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | perl-net-http 6.24-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/aarch64le/perl-net-http-6.24-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | perl-net-ssleay 1.96-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/aarch64le/perl-net-ssleay-1.96-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-net-ssleay 1.96-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/aarch64le/perl-net-ssleay-1.96-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-io-socket-ssl 2.099-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/perl-io-socket-ssl-2.099-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-net-http 6.24-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/perl-net-http-6.24-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-net-ssleay 1.97_git-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/perl-net-ssleay-1.97_git-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-net-http 6.24-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/aarch64le/perl-net-http-6.24-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-net-ssleay 1.97_git-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/aarch64le/perl-net-ssleay-1.97_git-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-io-socket-ssl 2.099-r1 | ✅ PASS | 2026-12-11 | [log](../../tests/logs/8.0.6/aarch64le/perl-io-socket-ssl-2.099-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-net-ssleay 2.00-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/aarch64le/perl-net-ssleay-2.00-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-net-ssleay 2.00-r1 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/perl-net-ssleay-2.00-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-io-socket-ssl 2.099-r2 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/perl-io-socket-ssl-2.099-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-net-http 6.24-r2 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/perl-net-http-6.24-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-net-ssleay 2.00-r2 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/perl-net-ssleay-2.00-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-io-socket-ssl 2.100-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/aarch64le/perl-io-socket-ssl-2.100-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-net-http 6.24-r3 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/perl-net-http-6.24-r3.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-net-ssleay 2.00-r3 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/perl-net-ssleay-2.00-r3.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | perl-io-socket-ssl 2.099-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/x86_64/perl-io-socket-ssl-2.099-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | perl-net-http 6.24-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/x86_64/perl-net-http-6.24-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | perl-net-ssleay 1.96-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/x86_64/perl-net-ssleay-1.96-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-net-ssleay 1.96-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/x86_64/perl-net-ssleay-1.96-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-io-socket-ssl 2.099-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/perl-io-socket-ssl-2.099-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-net-http 6.24-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/perl-net-http-6.24-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-net-ssleay 1.97_git-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/perl-net-ssleay-1.97_git-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-net-http 6.24-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/perl-net-http-6.24-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-net-ssleay 1.97_git-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/perl-net-ssleay-1.97_git-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-io-socket-ssl 2.099-r1 | ✅ PASS | 2026-12-11 | [log](../../tests/logs/8.0.6/x86_64/perl-io-socket-ssl-2.099-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-net-ssleay 2.00-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/x86_64/perl-net-ssleay-2.00-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-net-ssleay 2.00-r1 | ✅ PASS | 2026-12-23 | [log](../../tests/logs/8.0.6/x86_64/perl-net-ssleay-2.00-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-io-socket-ssl 2.099-r2 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/perl-io-socket-ssl-2.099-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-net-http 6.24-r2 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/perl-net-http-6.24-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-net-ssleay 2.00-r2 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/perl-net-ssleay-2.00-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-io-socket-ssl 2.100-r0 | ✅ PASS | 2026-12-30 | [log](../../tests/logs/8.0.6/x86_64/perl-io-socket-ssl-2.100-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-net-http 6.24-r3 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/perl-net-http-6.24-r3.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-net-ssleay 2.00-r3 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/perl-net-ssleay-2.00-r3.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **2.00**. Kept from earlier: `1.96` ([recipe and patches](versions/1.96/)), `1.97_01` ([recipe and patches](versions/1.97_01/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add perl-net-ssleay=<version>`), sources in `ported/perl-net-ssleay/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates perl-net-ssleay`; port one with `scripts/port-update perl-net-ssleay`.

<details><summary>recipe.sh</summary>

```bash
# perl-net-ssleay: Net::SSLeay, Perl bindings to OpenSSL's libssl and libcrypto (XS).
# Built against this tree's OpenSSL. Makefile.PL takes OPENSSL_PREFIX and
# runs <prefix>/bin/openssl version to learn the version -- a QNX program
# here. The prefix is a directory next to the build directory (not in it:
# MakeMaker's MANIFEST check walks the build tree following links, and
# died in the staging tree's lib/): include/ and lib/ link to the staging
# tree, and bin/openssl is a script that prints the staged headers'
# OPENSSL_VERSION_TEXT (what the target's openssl version prints).
VERSION=2.00
TARBALL=https://cpan.metacpan.org/authors/id/C/CH/CHRISN/Net-SSLeay-2.00.tar.gz
SHA256=627696f75665d85f6ad0a1b46bbe1e2aec0d4e6a194d9b7168c81f477df8923f
DEPS="perl openssl zlib"
RUNTIME_DEPS="perl openssl"
BUILDSYS=custom
source "$WS/scripts/lib/perl-module.sh"
do_configure() {
  local o="$B-openssl" v
  v=$(sed -n 's/^# *define OPENSSL_VERSION_TEXT *"\(.*\)"/\1/p' "$STAGE_SYSROOT$PREFIX/include/openssl/opensslv.h")
  [ -n "$v" ] || { echo "no OPENSSL_VERSION_TEXT in the staged opensslv.h"; return 1; }
  mkdir -p "$o/bin" && ln -sfn "$STAGE_SYSROOT$PREFIX/include" "$o/include" && ln -sfn "$STAGE_SYSROOT$PREFIX/lib" "$o/lib" && \
  printf '#!/bin/sh\necho "%s"\n' "$v" > "$o/bin/openssl" && chmod 755 "$o/bin/openssl" && \
  OPENSSL_PREFIX="$o" qnx_perl_xs_configure
}
do_build() { qnx_perl_xs_make; }
do_install() { qnx_perl_xs_install; }
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
