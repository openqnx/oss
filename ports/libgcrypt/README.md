# libgcrypt 1.12.5

> GNU general purpose cryptographic library

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://gnupg.org/ftp/gcrypt/libgcrypt/libgcrypt-1.12.5.tar.bz2 |
| SHA-256 | `e44f3071bd66b6b06b7982af42bef28001984f7ea240f9fa74b575202686cbdd` |
| Build system | GNU Autotools |
| QNX patches | 0 |
| Build dependencies | [`libgpg-error`](../libgpg-error/) |
| Run-time dependencies | [`libgpg-error`](../libgpg-error/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_libgcrypt`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `libgcrypt` (programs, shared libraries, run-time data) and `libgcrypt-dev` (headers, pkg-config/CMake files, static libraries; needs `libgcrypt`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`libgcrypt`](https://openqnx.github.io/oss/package/x86_64/libgcrypt.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libgcrypt.html)) · [`libgcrypt-dev`](https://openqnx.github.io/oss/package/x86_64/libgcrypt-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libgcrypt-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add libgcrypt` (dependencies come along); one version: `apk add libgcrypt=<version>` | `apk del libgcrypt` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install libgcrypt` (dependencies first) | `oss-get remove libgcrypt` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`libgcrypt-dev` the same way, by its own name (`apk add libgcrypt-dev`, `oss-get install libgcrypt-dev`, by hand with its own file and list `libgcrypt-dev.list`); remove it before `libgcrypt`, which it needs.

```sh
# on the QNX target, as root
apk add libgcrypt libgcrypt-dev
apk add qnx-test-libgcrypt && /usr/local/bin/qnx-port-tests/test_libgcrypt    # its on-target test, from tests-8.0.6-<arch>-l
apk del libgcrypt libgcrypt-dev qnx-test-libgcrypt
```

By hand (B-2), from the release `packages-8.0.6-<arch>-l`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-l/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/libgcrypt.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/libgcrypt.list
rm var/lib/manual/libgcrypt.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild libgcrypt` performs exactly the same steps (2–5) in one command.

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
URL=https://gnupg.org/ftp/gcrypt/libgcrypt/libgcrypt-1.12.5.tar.bz2
mkdir -p dist src/libgcrypt
curl -fL -o dist/$(basename $URL) $URL
echo "e44f3071bd66b6b06b7982af42bef28001984f7ea240f9fa74b575202686cbdd  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/libgcrypt --strip-components=1
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

```bash
mkdir -p build/$QNX_ARCH/libgcrypt && cd build/$QNX_ARCH/libgcrypt
CC="qcc -V$QCC_TARGET -D_QNX_SOURCE" CXX="q++ -V${QCC_TARGET}_cxx -D_QNX_SOURCE" \
CPP="$QNX_HOST/usr/bin/$QNX_TRIPLE-gcc -E" \
CPPFLAGS="-D_QNX_SOURCE -I$STAGE/usr/local/include -I$QNX_TARGET/usr/include" \
CFLAGS="$CPPFLAGS" CXXFLAGS="$CPPFLAGS" \
LDFLAGS="-L$STAGE/usr/local/lib -Wl,-rpath-link,$STAGE/usr/local/lib \
         -lsocket -lm -leventfd -lepoll -lsignalfd -ltimerfd -lfsnotify" \
GPGRT_CONFIG="$STAGE$PREFIX/bin/gpgrt-config" \
$OLDPWD/src/libgcrypt/configure --host=$QNX_TRIPLE --prefix=/usr/local \
    --enable-shared \
    --disable-static \
    --disable-doc \
    --disable-tests \
    --with-libgpg-error-prefix="$STAGE$PREFIX"
make -j$(nproc)
make DESTDIR=$STAGE install
cd -
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- configure probes PATH for gpgrt-config and would otherwise pick up the build host's copy, which reports the host's libgpg-error rather than ours.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH libgcrypt`.

### 5. What it installs

9 files under `/usr/local`: 2 shared-library entries, 4 programs, 1 headers.

```
/usr/local/lib/libgcrypt.so
/usr/local/lib/libgcrypt.so.29
/usr/local/bin/dumpsexp
/usr/local/bin/hmac256
/usr/local/bin/libgcrypt-config
/usr/local/bin/mpicalc
```

The complete list is `stage/<arch>/.manifest/libgcrypt` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa libgcrypt
ls dists/8.0/*/ | grep '^libgcrypt-'
```

This writes `libgcrypt-<ver>-r0.tar.gz` (run time) and `libgcrypt-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add libgcrypt
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/libgcrypt-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/libgcrypt-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_libgcrypt`](../../tests/src/) links libgcrypt the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-libgcrypt`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-l`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-libgcrypt
/usr/local/bin/qnx-port-tests/test_libgcrypt
```

```
== libgcrypt ==
  ok   ...
PASS libgcrypt
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_libgcrypt` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_libgcrypt`](../../tests/src/) -- a program linked against libgcrypt the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - gcry_check_version matches the headers
   - initialisation finished
   - SHA-256(\"abc\") matches FIPS 180-2
   - gcry_cipher_open AES-128-CBC
   - encrypt
   - decrypt
   - AES-128-CBC round trip
   - two random draws differ

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64 virt (mkqnximage image + SDP runtime libraries) | bundle | – | ✅ PASS | 2026-10-30 | – |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | libgcrypt 1.11.0-r0 | ✅ PASS | 2026-10-31 | [log](../../tests/logs/aarch64le/libgcrypt-1.11.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | libgcrypt 1.11.0-r1 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/libgcrypt-1.11.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libgcrypt 1.11.0-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/aarch64le/libgcrypt-1.11.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libgcrypt 1.12.4-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/aarch64le/libgcrypt-1.12.4-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libgcrypt 1.12.4-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/aarch64le/libgcrypt-1.12.4-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libgcrypt 1.12.4-r2 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/libgcrypt-1.12.4-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libgcrypt 1.12.5-r0 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/libgcrypt-1.12.5-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libgcrypt 1.12.5-r1 | ✅ PASS | 2026-12-17 | [log](../../tests/logs/8.0.6/aarch64le/libgcrypt-1.12.5-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libgcrypt 1.12.5-r2 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/libgcrypt-1.12.5-r2.log) |
| x86_64 | QEMU x86_64 (mkqnximage image + SDP runtime libraries) | bundle | – | ✅ PASS | 2026-10-30 | – |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | libgcrypt 1.11.0-r0 | ✅ PASS | 2026-10-31 | [log](../../tests/logs/x86_64/libgcrypt-1.11.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | libgcrypt 1.11.0-r1 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/libgcrypt-1.11.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libgcrypt 1.11.0-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/x86_64/libgcrypt-1.11.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libgcrypt 1.12.4-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/libgcrypt-1.12.4-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libgcrypt 1.12.4-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/libgcrypt-1.12.4-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libgcrypt 1.12.4-r2 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/libgcrypt-1.12.4-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libgcrypt 1.12.5-r0 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/libgcrypt-1.12.5-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libgcrypt 1.12.5-r1 | ✅ PASS | 2026-12-17 | [log](../../tests/logs/8.0.6/x86_64/libgcrypt-1.12.5-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libgcrypt 1.12.5-r2 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/libgcrypt-1.12.5-r2.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.12.5**. Kept from earlier: `1.11.0` ([recipe and patches](versions/1.11.0/)), `1.12.4` ([recipe and patches](versions/1.12.4/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add libgcrypt=<version>`), sources in `ported/libgcrypt/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates libgcrypt`; port one with `scripts/port-update libgcrypt`.

<details><summary>recipe.sh</summary>

```bash
VERSION=1.12.5
TARBALL=https://gnupg.org/ftp/gcrypt/libgcrypt/libgcrypt-1.12.5.tar.bz2
SHA256=e44f3071bd66b6b06b7982af42bef28001984f7ea240f9fa74b575202686cbdd
BUILDSYS=autotools
DEPS="libgpg-error"
# configure probes PATH for gpgrt-config and would otherwise pick up the build
# host's copy, which reports the host's libgpg-error rather than ours.
CONF_ENV=( GPGRT_CONFIG="$STAGE$PREFIX/bin/gpgrt-config" )
CONF_ARGS_EXTRA=( --enable-shared --disable-static --disable-doc --disable-tests
                  --with-libgpg-error-prefix="$STAGE$PREFIX" )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
