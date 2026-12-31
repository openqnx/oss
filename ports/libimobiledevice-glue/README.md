# libimobiledevice-glue 1.4.0

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/libimobiledevice/libimobiledevice-glue.git (tag `1.4.0`) |
| Build system | GNU Autotools |
| QNX patches | 0 |
| Build dependencies | [`libplist`](../libplist/) |
| Run-time dependencies | [`libplist`](../libplist/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_libimobiledevice_glue`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `libimobiledevice-glue` (programs, shared libraries, run-time data) and `libimobiledevice-glue-dev` (headers, pkg-config/CMake files, static libraries; needs `libimobiledevice-glue`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`libimobiledevice-glue`](https://openqnx.github.io/oss/package/x86_64/libimobiledevice-glue.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libimobiledevice-glue.html)) · [`libimobiledevice-glue-dev`](https://openqnx.github.io/oss/package/x86_64/libimobiledevice-glue-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libimobiledevice-glue-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add libimobiledevice-glue` (dependencies come along); one version: `apk add libimobiledevice-glue=<version>` | `apk del libimobiledevice-glue` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install libimobiledevice-glue` (dependencies first) | `oss-get remove libimobiledevice-glue` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`libimobiledevice-glue-dev` the same way, by its own name (`apk add libimobiledevice-glue-dev`, `oss-get install libimobiledevice-glue-dev`, by hand with its own file and list `libimobiledevice-glue-dev.list`); remove it before `libimobiledevice-glue`, which it needs.

```sh
# on the QNX target, as root
apk add libimobiledevice-glue libimobiledevice-glue-dev
apk add qnx-test-libimobiledevice-glue && /usr/local/bin/qnx-port-tests/test_libimobiledevice_glue    # its on-target test, from tests-8.0.6-<arch>-l
apk del libimobiledevice-glue libimobiledevice-glue-dev qnx-test-libimobiledevice-glue
```

By hand (B-2), from the release `packages-8.0.6-<arch>-l`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-l/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/libimobiledevice-glue.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/libimobiledevice-glue.list
rm var/lib/manual/libimobiledevice-glue.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild libimobiledevice-glue` performs exactly the same steps (2–5) in one command.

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
./scripts/qnxbuild libplist
```

### 2. Get the upstream source

```bash
git clone --depth 1 -b 1.4.0 --recurse-submodules --shallow-submodules \
    https://github.com/libimobiledevice/libimobiledevice-glue.git src/libimobiledevice-glue
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

```bash
# A git checkout has no ./configure yet
( cd src/libimobiledevice-glue && if [ -f autogen.sh ]; then NOCONFIGURE=1 ./autogen.sh; else autoreconf -fi; fi )
mkdir -p build/$QNX_ARCH/libimobiledevice-glue && cd build/$QNX_ARCH/libimobiledevice-glue
CC="qcc -V$QCC_TARGET -D_QNX_SOURCE" CXX="q++ -V${QCC_TARGET}_cxx -D_QNX_SOURCE" \
CPP="$QNX_HOST/usr/bin/$QNX_TRIPLE-gcc -E" \
CPPFLAGS="-D_QNX_SOURCE -I$STAGE/usr/local/include -I$QNX_TARGET/usr/include" \
CFLAGS="$CPPFLAGS" CXXFLAGS="$CPPFLAGS" \
LDFLAGS="-L$STAGE/usr/local/lib -Wl,-rpath-link,$STAGE/usr/local/lib \
         -lsocket -lm -leventfd -lepoll -lsignalfd -ltimerfd -lfsnotify" \
$OLDPWD/src/libimobiledevice-glue/configure --host=$QNX_TRIPLE --prefix=/usr/local \
    --disable-static
make -j$(nproc)
make DESTDIR=$STAGE install
cd -
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- libimobiledevice-glue: shared helpers of the libimobiledevice libraries (sockets, threads, string and plist utilities, OPACK/TLV encoders). Ported by request; see ports/libimobiledevice-glue/README.md. Shared library only (--disable-static), as the other libimobiledevice components link it.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH libimobiledevice-glue`.

### 5. What it installs

14 files under `/usr/local`: 2 shared-library entries, 11 headers.

```
/usr/local/lib/libimobiledevice-glue-1.0.so
/usr/local/lib/libimobiledevice-glue-1.0.so.4
```

The complete list is `stage/<arch>/.manifest/libimobiledevice-glue` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa libimobiledevice-glue
ls dists/8.0/*/ | grep '^libimobiledevice-glue-'
```

This writes `libimobiledevice-glue-<ver>-r0.tar.gz` (run time) and `libimobiledevice-glue-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add libimobiledevice-glue
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/libimobiledevice-glue-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/libimobiledevice-glue-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_libimobiledevice_glue`](../../tests/src/) links libimobiledevice-glue the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-libimobiledevice-glue`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-l`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-libimobiledevice-glue
/usr/local/bin/qnx-port-tests/test_libimobiledevice_glue
```

```
== libimobiledevice-glue ==
  ok   ...
PASS libimobiledevice-glue
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_libimobiledevice_glue` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_libimobiledevice_glue`](../../tests/src/) -- a program linked against libimobiledevice-glue the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - string_concat
   - string_format_size 1500000 = 1.5 MB
   - string_toupper
   - string_build_path
   - SHA-1(abc)
   - SHA-256(abc)
   - TLV buffer length
   - TLV uint8 by tag
   - TLV data by tag
   - OPACK encode/decode
   - OPACK round trip keeps values
   - listen on loopback
   - connect
   - TCP echo through socket/thread helpers

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libimobiledevice-glue 1.3.3-r0 | ✅ PASS | 2026-12-07 | [log](../../tests/logs/8.0.6/aarch64le/libimobiledevice-glue-1.3.3-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libimobiledevice-glue 1.3.3-r1 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/libimobiledevice-glue-1.3.3-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libimobiledevice-glue 1.3.3-r2 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/aarch64le/libimobiledevice-glue-1.3.3-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libimobiledevice-glue 1.4.0-r0 | ✅ PASS | 2026-12-30 | [log](../../tests/logs/8.0.6/aarch64le/libimobiledevice-glue-1.4.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libimobiledevice-glue 1.3.3-r0 | ✅ PASS | 2026-12-07 | [log](../../tests/logs/8.0.6/x86_64/libimobiledevice-glue-1.3.3-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libimobiledevice-glue 1.3.3-r1 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/libimobiledevice-glue-1.3.3-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libimobiledevice-glue 1.3.3-r2 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/x86_64/libimobiledevice-glue-1.3.3-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libimobiledevice-glue 1.4.0-r0 | ✅ PASS | 2026-12-30 | [log](../../tests/logs/8.0.6/x86_64/libimobiledevice-glue-1.4.0-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.4.0**. Kept from earlier: `1.3.3` ([recipe and patches](versions/1.3.3/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add libimobiledevice-glue=<version>`), sources in `ported/libimobiledevice-glue/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates libimobiledevice-glue`; port one with `scripts/port-update libimobiledevice-glue`.

<details><summary>recipe.sh</summary>

```bash
# libimobiledevice-glue: shared helpers of the libimobiledevice libraries (sockets, threads, string and plist utilities, OPACK/TLV encoders). Ported by request; see ports/libimobiledevice-glue/README.md.
# Shared library only (--disable-static), as the other libimobiledevice
# components link it.
VERSION=1.4.0; GIT=https://github.com/libimobiledevice/libimobiledevice-glue.git; REF=1.4.0
DEPS="libplist"            # property lists: the glue library reads and writes them
BUILDSYS=autotools
CONF_ARGS_EXTRA=( --disable-static )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
