# libksba 1.9.3

> Library to access X.509 certificates and CMS data

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://gnupg.org/ftp/gcrypt/libksba/libksba-1.9.3.tar.bz2 |
| SHA-256 | `56738cd7b2cf8f614dd3e6da5d54108b94c554d902054426ed479b92986c7217` |
| Build system | GNU Autotools |
| QNX patches | 0 |
| Build dependencies | [`libgpg-error`](../libgpg-error/) |
| Run-time dependencies | [`libgpg-error`](../libgpg-error/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_libksba`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `libksba` (programs, shared libraries, run-time data) and `libksba-dev` (headers, pkg-config/CMake files, static libraries; needs `libksba`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`libksba`](https://openqnx.github.io/oss/package/x86_64/libksba.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libksba.html)) · [`libksba-dev`](https://openqnx.github.io/oss/package/x86_64/libksba-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libksba-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add libksba` (dependencies come along); one version: `apk add libksba=<version>` | `apk del libksba` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install libksba` (dependencies first) | `oss-get remove libksba` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`libksba-dev` the same way, by its own name (`apk add libksba-dev`, `oss-get install libksba-dev`, by hand with its own file and list `libksba-dev.list`); remove it before `libksba`, which it needs.

```sh
# on the QNX target, as root
apk add libksba libksba-dev
apk add qnx-test-libksba && /usr/local/bin/qnx-port-tests/test_libksba    # its on-target test, from tests-8.0.6-<arch>-l
apk del libksba libksba-dev qnx-test-libksba
```

By hand (B-2), from the release `packages-8.0.6-<arch>-l`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-l/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/libksba.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/libksba.list
rm var/lib/manual/libksba.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild libksba` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (5 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild libgpg-error
```

<details><summary>Full build chain (5)</summary>

[`gettext`](../gettext/) [`libgpg-error`](../libgpg-error/) [`libiconv`](../libiconv/) [`libunistring`](../libunistring/) [`ncurses`](../ncurses/)
</details>

### 2. Get the upstream source

```bash
URL=https://gnupg.org/ftp/gcrypt/libksba/libksba-1.9.3.tar.bz2
mkdir -p dist src/libksba
curl -fL -o dist/$(basename $URL) $URL
echo "56738cd7b2cf8f614dd3e6da5d54108b94c554d902054426ed479b92986c7217  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/libksba --strip-components=1
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

```bash
mkdir -p build/$QNX_ARCH/libksba && cd build/$QNX_ARCH/libksba
CC="qcc -V$QCC_TARGET -D_QNX_SOURCE" CXX="q++ -V${QCC_TARGET}_cxx -D_QNX_SOURCE" \
CPP="$QNX_HOST/usr/bin/$QNX_TRIPLE-gcc -E" \
CPPFLAGS="-D_QNX_SOURCE -I$STAGE/usr/local/include -I$QNX_TARGET/usr/include" \
CFLAGS="$CPPFLAGS" CXXFLAGS="$CPPFLAGS" \
LDFLAGS="-L$STAGE/usr/local/lib -Wl,-rpath-link,$STAGE/usr/local/lib \
         -lsocket -lm -leventfd -lepoll -lsignalfd -ltimerfd -lfsnotify" \
GPGRT_CONFIG="$STAGE$PREFIX/bin/gpgrt-config" \
$OLDPWD/src/libksba/configure --host=$QNX_TRIPLE --prefix=/usr/local \
    --enable-shared \
    --disable-static \
    --disable-doc \
    --with-libgpg-error-prefix="$STAGE$PREFIX"
make -j$(nproc)
make DESTDIR=$STAGE install
cd -
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- configure probes PATH for gpgrt-config and would otherwise pick up the build host's copy, which reports the host's libgpg-error rather than ours.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH libksba`.

### 5. What it installs

6 files under `/usr/local`: 2 shared-library entries, 1 programs, 1 headers.

```
/usr/local/lib/libksba.so
/usr/local/lib/libksba.so.25
/usr/local/bin/ksba-config
```

The complete list is `stage/<arch>/.manifest/libksba` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa libksba
ls dists/8.0/*/ | grep '^libksba-'
```

This writes `libksba-<ver>-r0.tar.gz` (run time) and `libksba-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add libksba
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/libksba-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/libksba-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_libksba`](../../tests/src/) links libksba the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-libksba`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-l`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-libksba
/usr/local/bin/qnx-port-tests/test_libksba
```

```
== libksba ==
  ok   ...
PASS libksba
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_libksba` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_libksba`](../../tests/src/) -- a program linked against libksba the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - library version 1.9.3
   - ksba_cert_new
   - certificate (444 bytes DER) parsed
   - subject DN (RFC 2253)
   - issuer DN equals subject (self-signed)
   - serial number 0x1234ABCD
   - notBefore 20261031T230532
   - notAfter 20361028T230532
   - signature algorithm ecdsa-with-SHA256
   - public key is an ECC point (65-byte uncompressed q)
   - hash callback receives the exact 444-byte DER image
   - basicConstraints: CA (openssl req -x509 default)
   - OID 1.2.840.113549.1.1.11 -> DER 2a864886f70d01010b
   - DER -> OID string round trip
   - DN \"CN=Foo,O=Bar\" is valid
   - DN \"CN=Foo\" -> 16-byte DER

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | libksba 1.8.1-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/libksba-1.8.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libksba 1.8.1-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/aarch64le/libksba-1.8.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libksba 1.9.1-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/aarch64le/libksba-1.9.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libksba 1.9.1-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/aarch64le/libksba-1.9.1-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libksba 1.9.1-r2 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/libksba-1.9.1-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libksba 1.9.2-r0 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/libksba-1.9.2-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libksba 1.9.2-r1 | ✅ PASS | 2026-12-17 | [log](../../tests/logs/8.0.6/aarch64le/libksba-1.9.2-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libksba 1.9.3-r0 | ✅ PASS | 2026-12-30 | [log](../../tests/logs/8.0.6/aarch64le/libksba-1.9.3-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | libksba 1.8.1-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/libksba-1.8.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libksba 1.8.1-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/x86_64/libksba-1.8.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libksba 1.9.1-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/libksba-1.9.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libksba 1.9.1-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/libksba-1.9.1-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libksba 1.9.1-r2 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/libksba-1.9.1-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libksba 1.9.2-r0 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/libksba-1.9.2-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libksba 1.9.2-r1 | ✅ PASS | 2026-12-17 | [log](../../tests/logs/8.0.6/x86_64/libksba-1.9.2-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libksba 1.9.3-r0 | ✅ PASS | 2026-12-30 | [log](../../tests/logs/8.0.6/x86_64/libksba-1.9.3-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.9.3**. Kept from earlier: `1.8.1` ([recipe and patches](versions/1.8.1/)), `1.9.1` ([recipe and patches](versions/1.9.1/)), `1.9.2` ([recipe and patches](versions/1.9.2/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add libksba=<version>`), sources in `ported/libksba/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates libksba`; port one with `scripts/port-update libksba`.

<details><summary>recipe.sh</summary>

```bash
VERSION=1.9.3
TARBALL=https://gnupg.org/ftp/gcrypt/libksba/libksba-1.9.3.tar.bz2
SHA256=56738cd7b2cf8f614dd3e6da5d54108b94c554d902054426ed479b92986c7217
BUILDSYS=autotools
DEPS="libgpg-error"
# configure probes PATH for gpgrt-config and would otherwise pick up the build
# host's copy, which reports the host's libgpg-error rather than ours.
CONF_ENV=( GPGRT_CONFIG="$STAGE$PREFIX/bin/gpgrt-config" )
CONF_ARGS_EXTRA=( --enable-shared --disable-static --disable-doc
                  --with-libgpg-error-prefix="$STAGE$PREFIX" )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
