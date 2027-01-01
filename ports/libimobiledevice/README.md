# libimobiledevice 1.4.0

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/libimobiledevice/libimobiledevice.git (tag `1.4.0`) |
| Build system | GNU Autotools |
| QNX patches | 0 |
| Build dependencies | [`readline`](../readline/) [`ncurses`](../ncurses/) [`libplist`](../libplist/) [`libimobiledevice-glue`](../libimobiledevice-glue/) [`libusbmuxd`](../libusbmuxd/) [`libtatsu`](../libtatsu/) [`openssl`](../openssl/) |
| Run-time dependencies | [`libimobiledevice-glue`](../libimobiledevice-glue/) [`libplist`](../libplist/) [`libtatsu`](../libtatsu/) [`libusbmuxd`](../libusbmuxd/) [`openssl`](../openssl/) [`readline`](../readline/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_libimobiledevice`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `libimobiledevice` (programs, shared libraries, run-time data) and `libimobiledevice-dev` (headers, pkg-config/CMake files, static libraries; needs `libimobiledevice`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`libimobiledevice`](https://openqnx.github.io/oss/package/x86_64/libimobiledevice.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libimobiledevice.html)) · [`libimobiledevice-dev`](https://openqnx.github.io/oss/package/x86_64/libimobiledevice-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libimobiledevice-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add libimobiledevice` (dependencies come along); one version: `apk add libimobiledevice=<version>` | `apk del libimobiledevice` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install libimobiledevice` (dependencies first) | `oss-get remove libimobiledevice` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`libimobiledevice-dev` the same way, by its own name (`apk add libimobiledevice-dev`, `oss-get install libimobiledevice-dev`, by hand with its own file and list `libimobiledevice-dev.list`); remove it before `libimobiledevice`, which it needs.

```sh
# on the QNX target, as root
apk add libimobiledevice libimobiledevice-dev
apk add qnx-test-libimobiledevice && /usr/local/bin/qnx-port-tests/test_libimobiledevice    # its on-target test, from tests-8.0.6-<arch>-l
apk del libimobiledevice libimobiledevice-dev qnx-test-libimobiledevice
```

By hand (B-2), from the release `packages-8.0.6-<arch>-l`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-l/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/libimobiledevice.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/libimobiledevice.list
rm var/lib/manual/libimobiledevice.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild libimobiledevice` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (15 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild readline ncurses libplist libimobiledevice-glue libusbmuxd libtatsu openssl
```

<details><summary>Full build chain (15)</summary>

[`brotli`](../brotli/) [`c-ares`](../c-ares/) [`curl`](../curl/) [`libimobiledevice-glue`](../libimobiledevice-glue/) [`libplist`](../libplist/) [`libtatsu`](../libtatsu/) [`libusbmuxd`](../libusbmuxd/) [`ncurses`](../ncurses/) [`nghttp2`](../nghttp2/) [`nghttp3`](../nghttp3/) [`ngtcp2`](../ngtcp2/) [`openssl`](../openssl/) [`readline`](../readline/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b 1.4.0 --recurse-submodules --shallow-submodules \
    https://github.com/libimobiledevice/libimobiledevice.git src/libimobiledevice
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

```bash
# A git checkout has no ./configure yet
( cd src/libimobiledevice && if [ -f autogen.sh ]; then NOCONFIGURE=1 ./autogen.sh; else autoreconf -fi; fi )
mkdir -p build/$QNX_ARCH/libimobiledevice && cd build/$QNX_ARCH/libimobiledevice
CC="qcc -V$QCC_TARGET -D_QNX_SOURCE" CXX="q++ -V${QCC_TARGET}_cxx -D_QNX_SOURCE" \
CPP="$QNX_HOST/usr/bin/$QNX_TRIPLE-gcc -E" \
CPPFLAGS="-D_QNX_SOURCE -I$STAGE/usr/local/include -I$QNX_TARGET/usr/include" \
CFLAGS="$CPPFLAGS" CXXFLAGS="$CPPFLAGS" \
LDFLAGS="-L$STAGE/usr/local/lib -Wl,-rpath-link,$STAGE/usr/local/lib \
         -lsocket -lm -leventfd -lepoll -lsignalfd -ltimerfd -lfsnotify" \
$OLDPWD/src/libimobiledevice/configure --host=$QNX_TRIPLE --prefix=/usr/local \
    --disable-static \
    --without-cython
make -j$(nproc)
make DESTDIR=$STAGE install
cd -
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- libimobiledevice: library and tools to talk to iPhone/iPad devices over USB or network (via usbmuxd). Ported by request; see ports/libimobiledevice/README.md. No Python bindings (Cython).

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH libimobiledevice`.

### 5. What it installs

73 files under `/usr/local`: 2 shared-library entries, 21 programs, 28 headers.

```
/usr/local/lib/libimobiledevice-1.0.so
/usr/local/lib/libimobiledevice-1.0.so.7
/usr/local/bin/afcclient
/usr/local/bin/idevice_id
/usr/local/bin/idevicebackup
/usr/local/bin/idevicebackup2
/usr/local/bin/idevicebtlogger
/usr/local/bin/idevicecrashreport
/usr/local/bin/idevicedate
/usr/local/bin/idevicedebug
/usr/local/bin/idevicedebugserverproxy
/usr/local/bin/idevicedevmodectl
/usr/local/bin/idevicediagnostics
/usr/local/bin/ideviceenterrecovery
/usr/local/bin/ideviceimagemounter
/usr/local/bin/ideviceinfo
...
```

The complete list is `stage/<arch>/.manifest/libimobiledevice` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa libimobiledevice
ls dists/8.0/*/ | grep '^libimobiledevice-'
```

This writes `libimobiledevice-<ver>-r0.tar.gz` (run time) and `libimobiledevice-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add libimobiledevice
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/libimobiledevice-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/libimobiledevice-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_libimobiledevice`](../../tests/src/) links libimobiledevice the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-libimobiledevice`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-l`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-libimobiledevice
/usr/local/bin/qnx-port-tests/test_libimobiledevice
```

```
== libimobiledevice ==
  ok   ...
PASS libimobiledevice
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_libimobiledevice` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_libimobiledevice`](../../tests/src/) -- a program linked against libimobiledevice the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - version 1.4.0
   - idevice_strerror
   - fake usbmuxd listening
   - device list: one device, its UDID
   - idevice_new by UDID
   - idevice_get_udid
   - device handle 7
   - lockdownd client (QueryType answered)
   - connected to the lockdown port 62078
   - ProductVersion 17.5.1 read at connect
   - device name through GetValue
   - missing value is an error
   - lockdownd saw QueryType, GetValue x3 or more, Goodbye

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libimobiledevice 1.4.0-r0 | ✅ PASS | 2026-12-07 | [log](../../tests/logs/8.0.6/aarch64le/libimobiledevice-1.4.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libimobiledevice 1.4.0-r1 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/libimobiledevice-1.4.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libimobiledevice 1.4.0-r2 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/libimobiledevice-1.4.0-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libimobiledevice 1.4.0-r3 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/aarch64le/libimobiledevice-1.4.0-r3.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libimobiledevice 1.4.0-r4 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/aarch64le/libimobiledevice-1.4.0-r4.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libimobiledevice 1.4.0-r5 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/aarch64le/libimobiledevice-1.4.0-r5.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libimobiledevice 1.4.0-r6 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/libimobiledevice-1.4.0-r6.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libimobiledevice 1.4.0-r0 | ✅ PASS | 2026-12-07 | [log](../../tests/logs/8.0.6/x86_64/libimobiledevice-1.4.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libimobiledevice 1.4.0-r1 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/libimobiledevice-1.4.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libimobiledevice 1.4.0-r2 | ✅ PASS | 2026-12-23 | [log](../../tests/logs/8.0.6/x86_64/libimobiledevice-1.4.0-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libimobiledevice 1.4.0-r3 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/x86_64/libimobiledevice-1.4.0-r3.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libimobiledevice 1.4.0-r4 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/x86_64/libimobiledevice-1.4.0-r4.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libimobiledevice 1.4.0-r5 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/libimobiledevice-1.4.0-r5.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libimobiledevice 1.4.0-r6 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/libimobiledevice-1.4.0-r6.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.4.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add libimobiledevice=<version>`), sources in `ported/libimobiledevice/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates libimobiledevice`; port one with `scripts/port-update libimobiledevice`.

<details><summary>recipe.sh</summary>

```bash
# libimobiledevice: library and tools to talk to iPhone/iPad devices over USB or network (via usbmuxd). Ported by request; see ports/libimobiledevice/README.md.
# No Python bindings (Cython).
VERSION=1.4.0; GIT=https://github.com/libimobiledevice/libimobiledevice.git; REF=1.4.0
DEPS="readline ncurses libplist libimobiledevice-glue libusbmuxd libtatsu openssl"            # components it needs first (ports/<name>), space separated
BUILDSYS=autotools
CONF_ARGS_EXTRA=( --disable-static --without-cython )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
