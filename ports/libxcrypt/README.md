# libxcrypt 4.5.2

> Extended crypt library for one-way password hashing

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://github.com/besser82/libxcrypt/releases/download/v4.5.2/libxcrypt-4.5.2.tar.xz |
| SHA-256 | `71513a31c01a428bccd5367a32fd95f115d6dac50fb5b60c779d5c7942aec071` |
| Build system | GNU Autotools |
| QNX patches | 1 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_libxcrypt`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `libxcrypt` (programs, shared libraries, run-time data) and `libxcrypt-dev` (headers, pkg-config/CMake files, static libraries; needs `libxcrypt`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`libxcrypt`](https://openqnx.github.io/oss/package/x86_64/libxcrypt.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libxcrypt.html)) · [`libxcrypt-dev`](https://openqnx.github.io/oss/package/x86_64/libxcrypt-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libxcrypt-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add libxcrypt` (dependencies come along); one version: `apk add libxcrypt=<version>` | `apk del libxcrypt` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install libxcrypt` (dependencies first) | `oss-get remove libxcrypt` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`libxcrypt-dev` the same way, by its own name (`apk add libxcrypt-dev`, `oss-get install libxcrypt-dev`, by hand with its own file and list `libxcrypt-dev.list`); remove it before `libxcrypt`, which it needs.

```sh
# on the QNX target, as root
apk add libxcrypt libxcrypt-dev
apk add qnx-test-libxcrypt && /usr/local/bin/qnx-port-tests/test_libxcrypt    # its on-target test, from tests-8.0.6-<arch>-l
apk del libxcrypt libxcrypt-dev qnx-test-libxcrypt
```

By hand (B-2), from the release `packages-8.0.6-<arch>-l`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-l/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/libxcrypt.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/libxcrypt.list
rm var/lib/manual/libxcrypt.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild libxcrypt` performs exactly the same steps (2–5) in one command.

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
URL=https://github.com/besser82/libxcrypt/releases/download/v4.5.2/libxcrypt-4.5.2.tar.xz
mkdir -p dist src/libxcrypt
curl -fL -o dist/$(basename $URL) $URL
echo "71513a31c01a428bccd5367a32fd95f115d6dac50fb5b60c779d5c7942aec071  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/libxcrypt --strip-components=1
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/libxcrypt < ports/libxcrypt/patches/0001-aports-printf-null.patch
```

**[`0001-aports-printf-null.patch`](patches/0001-aports-printf-null.patch)** — QNX change from QNX's aports (core/libxcrypt/printf-null.patch).

> Taken from qnx-ports/aports core/libxcrypt -- the APKBUILD the QNX Everywhere 8.0.4r1
> image's package is built from.

Touches: `libxcrypt-4.4.38-qnx/test/checksalt.c` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

```bash
mkdir -p build/$QNX_ARCH/libxcrypt && cd build/$QNX_ARCH/libxcrypt
CC="qcc -V$QCC_TARGET -D_QNX_SOURCE" CXX="q++ -V${QCC_TARGET}_cxx -D_QNX_SOURCE" \
CPP="$QNX_HOST/usr/bin/$QNX_TRIPLE-gcc -E" \
CPPFLAGS="-D_QNX_SOURCE -I$STAGE/usr/local/include -I$QNX_TARGET/usr/include" \
CFLAGS="$CPPFLAGS" CXXFLAGS="$CPPFLAGS" \
LDFLAGS="-L$STAGE/usr/local/lib -Wl,-rpath-link,$STAGE/usr/local/lib \
         -lsocket -lm -leventfd -lepoll -lsignalfd -ltimerfd -lfsnotify" \
$OLDPWD/src/libxcrypt/configure --host=$QNX_TRIPLE --prefix=/usr/local \
    --disable-werror \
    --enable-hashes=strong,glibc \
    --enable-obsolete-api=no
make -j$(nproc)
make DESTDIR=$STAGE install
cd -
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- libxcrypt (modern crypt() hashes). Version as in the QNX Everywhere 8.0.4r1 image.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH libxcrypt`.

### 5. What it installs

17 files under `/usr/local`: 3 shared-library entries, 1 headers.

```
/usr/local/lib/libcrypt.so
/usr/local/lib/libcrypt.so.2
/usr/local/lib/libcrypt.so.2.0.0
```

The complete list is `stage/<arch>/.manifest/libxcrypt` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa libxcrypt
ls dists/8.0/*/ | grep '^libxcrypt-'
```

This writes `libxcrypt-<ver>-r0.tar.gz` (run time) and `libxcrypt-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add libxcrypt
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/libxcrypt-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/libxcrypt-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_libxcrypt`](../../tests/src/) links libxcrypt the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-libxcrypt`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-l`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-libxcrypt
/usr/local/bin/qnx-port-tests/test_libxcrypt
```

```
== libxcrypt ==
  ok   ...
PASS libxcrypt
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_libxcrypt` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_libxcrypt`](../../tests/src/) -- a program linked against libxcrypt the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - wrong password gives a different hash
   - unknown method rejected (failure token)
   - crypt_preferred_method

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | libxcrypt 4.4.38-r0 | ✅ PASS | 2026-10-31 | [log](../../tests/logs/aarch64le/libxcrypt-4.4.38-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | libxcrypt 4.4.38-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/libxcrypt-4.4.38-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libxcrypt 4.4.38-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/aarch64le/libxcrypt-4.4.38-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libxcrypt 4.5.2-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/aarch64le/libxcrypt-4.5.2-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libxcrypt 4.5.2-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/aarch64le/libxcrypt-4.5.2-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libxcrypt 4.5.2-r2 | ✅ PASS | 2026-12-05 | [log](../../tests/logs/8.0.6/aarch64le/libxcrypt-4.5.2-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libxcrypt 4.5.2-r3 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/libxcrypt-4.5.2-r3.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libxcrypt 4.5.2-r4 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/libxcrypt-4.5.2-r4.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | libxcrypt 4.4.38-r0 | ✅ PASS | 2026-10-31 | [log](../../tests/logs/x86_64/libxcrypt-4.4.38-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | libxcrypt 4.4.38-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/libxcrypt-4.4.38-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libxcrypt 4.4.38-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/x86_64/libxcrypt-4.4.38-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libxcrypt 4.5.2-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/libxcrypt-4.5.2-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libxcrypt 4.5.2-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/libxcrypt-4.5.2-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libxcrypt 4.5.2-r2 | ✅ PASS | 2026-12-05 | [log](../../tests/logs/8.0.6/x86_64/libxcrypt-4.5.2-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libxcrypt 4.5.2-r3 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/libxcrypt-4.5.2-r3.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libxcrypt 4.5.2-r4 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/libxcrypt-4.5.2-r4.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **4.5.2**. Kept from earlier: `4.4.38` ([recipe and patches](versions/4.4.38/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add libxcrypt=<version>`), sources in `ported/libxcrypt/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates libxcrypt`; port one with `scripts/port-update libxcrypt`.

<details><summary>recipe.sh</summary>

```bash
# libxcrypt (modern crypt() hashes). Version as in the QNX Everywhere 8.0.4r1 image.
VERSION=4.5.2
TARBALL=https://github.com/besser82/libxcrypt/releases/download/v4.5.2/libxcrypt-4.5.2.tar.xz
SHA256=71513a31c01a428bccd5367a32fd95f115d6dac50fb5b60c779d5c7942aec071
BUILDSYS=autotools
CONF_ARGS_EXTRA=( --disable-werror --enable-hashes=strong,glibc --enable-obsolete-api=no )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
