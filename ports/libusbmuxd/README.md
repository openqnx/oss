# libusbmuxd 2.1.1

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/libimobiledevice/libusbmuxd.git (tag `2.1.1`) |
| Build system | GNU Autotools |
| QNX patches | 0 |
| Build dependencies | [`libplist`](../libplist/) [`libimobiledevice-glue`](../libimobiledevice-glue/) |
| Run-time dependencies | [`libimobiledevice-glue`](../libimobiledevice-glue/) [`libplist`](../libplist/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_libusbmuxd`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `libusbmuxd` (programs, shared libraries, run-time data) and `libusbmuxd-dev` (headers, pkg-config/CMake files, static libraries; needs `libusbmuxd`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`libusbmuxd`](https://openqnx.github.io/oss/package/x86_64/libusbmuxd.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libusbmuxd.html)) · [`libusbmuxd-dev`](https://openqnx.github.io/oss/package/x86_64/libusbmuxd-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libusbmuxd-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add libusbmuxd` (dependencies come along); one version: `apk add libusbmuxd=<version>` | `apk del libusbmuxd` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install libusbmuxd` (dependencies first) | `oss-get remove libusbmuxd` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`libusbmuxd-dev` the same way, by its own name (`apk add libusbmuxd-dev`, `oss-get install libusbmuxd-dev`, by hand with its own file and list `libusbmuxd-dev.list`); remove it before `libusbmuxd`, which it needs.

```sh
# on the QNX target, as root
apk add libusbmuxd libusbmuxd-dev
apk add qnx-test-libusbmuxd && /usr/local/bin/qnx-port-tests/test_libusbmuxd    # its on-target test, from tests-8.0.6-<arch>-l
apk del libusbmuxd libusbmuxd-dev qnx-test-libusbmuxd
```

By hand (B-2), from the release `packages-8.0.6-<arch>-l`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-l/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/libusbmuxd.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/libusbmuxd.list
rm var/lib/manual/libusbmuxd.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild libusbmuxd` performs exactly the same steps (2–5) in one command.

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
./scripts/qnxbuild libplist libimobiledevice-glue
```

### 2. Get the upstream source

```bash
git clone --depth 1 -b 2.1.1 --recurse-submodules --shallow-submodules \
    https://github.com/libimobiledevice/libusbmuxd.git src/libusbmuxd
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

```bash
# A git checkout has no ./configure yet
( cd src/libusbmuxd && if [ -f autogen.sh ]; then NOCONFIGURE=1 ./autogen.sh; else autoreconf -fi; fi )
mkdir -p build/$QNX_ARCH/libusbmuxd && cd build/$QNX_ARCH/libusbmuxd
CC="qcc -V$QCC_TARGET -D_QNX_SOURCE" CXX="q++ -V${QCC_TARGET}_cxx -D_QNX_SOURCE" \
CPP="$QNX_HOST/usr/bin/$QNX_TRIPLE-gcc -E" \
CPPFLAGS="-D_QNX_SOURCE -I$STAGE/usr/local/include -I$QNX_TARGET/usr/include" \
CFLAGS="$CPPFLAGS" CXXFLAGS="$CPPFLAGS" \
LDFLAGS="-L$STAGE/usr/local/lib -Wl,-rpath-link,$STAGE/usr/local/lib \
         -lsocket -lm -leventfd -lepoll -lsignalfd -ltimerfd -lfsnotify" \
$OLDPWD/src/libusbmuxd/configure --host=$QNX_TRIPLE --prefix=/usr/local \
    --disable-static
make -j$(nproc)
make DESTDIR=$STAGE install
cd -
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- libusbmuxd: client library and tools (iproxy, inetcat) for usbmuxd, the daemon that multiplexes connections to iPhone/iPad devices over USB. Ported by request; see ports/libusbmuxd/README.md. Shared library only (--disable-static); it reaches usbmuxd over its Unix socket (or USBMUXD_SOCKET_ADDRESS).

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH libusbmuxd`.

### 5. What it installs

9 files under `/usr/local`: 2 shared-library entries, 2 programs, 2 headers.

```
/usr/local/lib/libusbmuxd-2.0.so
/usr/local/lib/libusbmuxd-2.0.so.7
/usr/local/bin/inetcat
/usr/local/bin/iproxy
```

The complete list is `stage/<arch>/.manifest/libusbmuxd` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa libusbmuxd
ls dists/8.0/*/ | grep '^libusbmuxd-'
```

This writes `libusbmuxd-<ver>-r0.tar.gz` (run time) and `libusbmuxd-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add libusbmuxd
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/libusbmuxd-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/libusbmuxd-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_libusbmuxd`](../../tests/src/) links libusbmuxd the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-libusbmuxd`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-l`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-libusbmuxd
/usr/local/bin/qnx-port-tests/test_libusbmuxd
```

```
== libusbmuxd ==
  ok   ...
PASS libusbmuxd
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_libusbmuxd` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_libusbmuxd`](../../tests/src/) -- a program linked against libusbmuxd the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - fake usbmuxd listening on the loopback
   - two devices listed
   - library sent ListDevices
   - USB device: handle 7, product 0x12a8
   - USB device UDID
   - network device and its address
   - ReadBUID
   - library sent ReadBUID

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libusbmuxd 2.1.1-r0 | ✅ PASS | 2026-12-07 | [log](../../tests/logs/8.0.6/aarch64le/libusbmuxd-2.1.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libusbmuxd 2.1.1-r1 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/libusbmuxd-2.1.1-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libusbmuxd 2.1.1-r2 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/aarch64le/libusbmuxd-2.1.1-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libusbmuxd 2.1.1-r3 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/aarch64le/libusbmuxd-2.1.1-r3.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libusbmuxd 2.1.1-r4 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/libusbmuxd-2.1.1-r4.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libusbmuxd 2.1.1-r0 | ✅ PASS | 2026-12-07 | [log](../../tests/logs/8.0.6/x86_64/libusbmuxd-2.1.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libusbmuxd 2.1.1-r1 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/libusbmuxd-2.1.1-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libusbmuxd 2.1.1-r2 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/x86_64/libusbmuxd-2.1.1-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libusbmuxd 2.1.1-r3 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/libusbmuxd-2.1.1-r3.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libusbmuxd 2.1.1-r4 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/libusbmuxd-2.1.1-r4.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **2.1.1**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add libusbmuxd=<version>`), sources in `ported/libusbmuxd/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates libusbmuxd`; port one with `scripts/port-update libusbmuxd`.

<details><summary>recipe.sh</summary>

```bash
# libusbmuxd: client library and tools (iproxy, inetcat) for usbmuxd, the daemon that multiplexes connections to iPhone/iPad devices over USB. Ported by request; see ports/libusbmuxd/README.md.
# Shared library only (--disable-static); it reaches usbmuxd over its Unix
# socket (or USBMUXD_SOCKET_ADDRESS).
VERSION=2.1.1; GIT=https://github.com/libimobiledevice/libusbmuxd.git; REF=2.1.1
DEPS="libplist libimobiledevice-glue"            # plist messages over the glue socket layer
BUILDSYS=autotools
CONF_ARGS_EXTRA=( --disable-static )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
