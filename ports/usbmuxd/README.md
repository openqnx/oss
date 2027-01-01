# usbmuxd 1.1.1

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/libimobiledevice/usbmuxd.git (tag `1.1.1`) |
| Build system | GNU Autotools |
| QNX patches | 3 |
| Build dependencies | [`libusb`](../libusb/) [`libplist`](../libplist/) [`libimobiledevice-glue`](../libimobiledevice-glue/) [`libimobiledevice`](../libimobiledevice/) |
| Run-time dependencies | [`libimobiledevice`](../libimobiledevice/) [`libplist`](../libplist/) [`libusb`](../libusb/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_usbmuxd`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `usbmuxd` (programs, shared libraries, run-time data) and `usbmuxd-dev` (headers, pkg-config/CMake files, static libraries; needs `usbmuxd`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`usbmuxd`](https://openqnx.github.io/oss/package/x86_64/usbmuxd.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/usbmuxd.html)) · [`usbmuxd-dev`](https://openqnx.github.io/oss/package/x86_64/usbmuxd-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/usbmuxd-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add usbmuxd` (dependencies come along); one version: `apk add usbmuxd=<version>` | `apk del usbmuxd` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install usbmuxd` (dependencies first) | `oss-get remove usbmuxd` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`usbmuxd-dev` the same way, by its own name (`apk add usbmuxd-dev`, `oss-get install usbmuxd-dev`, by hand with its own file and list `usbmuxd-dev.list`); remove it before `usbmuxd`, which it needs.

```sh
# on the QNX target, as root
apk add usbmuxd usbmuxd-dev
apk add qnx-test-usbmuxd && /usr/local/bin/qnx-port-tests/test_usbmuxd    # its on-target test, from tests-8.0.6-<arch>-s-z
apk del usbmuxd usbmuxd-dev qnx-test-usbmuxd
```

By hand (B-2), from the release `packages-8.0.6-<arch>-s-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-s-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/usbmuxd.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/usbmuxd.list
rm var/lib/manual/usbmuxd.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild usbmuxd` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (17 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild libusb libplist libimobiledevice-glue libimobiledevice
```

<details><summary>Full build chain (17)</summary>

[`brotli`](../brotli/) [`c-ares`](../c-ares/) [`curl`](../curl/) [`libimobiledevice`](../libimobiledevice/) [`libimobiledevice-glue`](../libimobiledevice-glue/) [`libplist`](../libplist/) [`libtatsu`](../libtatsu/) [`libusb`](../libusb/) [`libusbmuxd`](../libusbmuxd/) [`ncurses`](../ncurses/) [`nghttp2`](../nghttp2/) [`nghttp3`](../nghttp3/) [`ngtcp2`](../ngtcp2/) [`openssl`](../openssl/) [`readline`](../readline/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b 1.1.1 --recurse-submodules --shallow-submodules \
    https://github.com/libimobiledevice/usbmuxd.git src/usbmuxd
```

### 3. Apply the QNX patches

3 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/usbmuxd < ports/usbmuxd/patches/0001-libplist-format-names.patch
patch -p1 -d src/usbmuxd < ports/usbmuxd/patches/0002-qnx-config-dir-parents.patch
patch -p1 -d src/usbmuxd < ports/usbmuxd/patches/0003-qnx-logfile-unbuffered.patch
```

**[`0001-libplist-format-names.patch`](patches/0001-libplist-format-names.patch)** — libplist 2.3 and later declare plist_format_t with PLIST_FORMAT_XML and PLIST_FORMAT_BINARY, which usbmuxd 1.1.1 (2020) declares itself; rename usbmuxd's own enumeration (upstream did the same after 1.1.1).

Touches: `src/conf.c`, `src/utils.c`, `src/utils.h` · Upstream status: QNX-specific

**[`0002-qnx-config-dir-parents.patch`](patches/0002-qnx-config-dir-parents.patch)** — Create the configuration directory with its parents: a QNX image has no /var/lib, so mkdir("/var/lib/lockdown") failed and the daemon stopped.

> usbmuxd creates its configuration directory (/var/lib/lockdown, where
> libimobiledevice keeps pairing records) with a single mkdir(), and stops
> with "Failed to create required directory" when that fails. Linux systems
> always have /var/lib; a QNX image has none (/var is /data/var there), so the
> daemon never started. The directory is now made with its missing parents,
> as mkdir -p does. (conf.c's own mkdir_with_parents() is not used: it makes
> the parents but then returns without making the directory itself.)

Touches: `src/main.c` · Upstream status: QNX-specific

**[`0003-qnx-logfile-unbuffered.patch`](patches/0003-qnx-logfile-unbuffered.patch)** — Keep stderr unbuffered after freopen() for --logfile: QNX's freopen() makes it fully buffered, so log lines reached the file only at exit.

> With --logfile, usbmuxd reopens stderr on the log file with freopen() and
> writes every log line to stderr. glibc keeps stderr unbuffered across
> freopen(); QNX's freopen() gives the stream a full buffer, so nothing reached
> the log file while the daemon ran (not "Initialization complete", not a
> fatal error) until it exited. stderr is set unbuffered again after freopen(),
> which is what the logging expects.

Touches: `src/main.c` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

```bash
# A git checkout has no ./configure yet
( cd src/usbmuxd && if [ -f autogen.sh ]; then NOCONFIGURE=1 ./autogen.sh; else autoreconf -fi; fi )
mkdir -p build/$QNX_ARCH/usbmuxd && cd build/$QNX_ARCH/usbmuxd
CC="qcc -V$QCC_TARGET -D_QNX_SOURCE" CXX="q++ -V${QCC_TARGET}_cxx -D_QNX_SOURCE" \
CPP="$QNX_HOST/usr/bin/$QNX_TRIPLE-gcc -E" \
CPPFLAGS="-D_QNX_SOURCE -I$STAGE/usr/local/include -I$QNX_TARGET/usr/include" \
CFLAGS="$CPPFLAGS" CXXFLAGS="$CPPFLAGS" \
LDFLAGS="-L$STAGE/usr/local/lib -Wl,-rpath-link,$STAGE/usr/local/lib \
         -lsocket -lm -leventfd -lepoll -lsignalfd -ltimerfd -lfsnotify" \
ac_cv_func_malloc_0_nonnull=yes \
ac_cv_func_realloc_0_nonnull=yes \
$OLDPWD/src/usbmuxd/configure --host=$QNX_TRIPLE --prefix=/usr/local \
    --disable-static \
    --without-systemd \
    --with-udevrulesdir=no
make -j$(nproc)
make DESTDIR=$STAGE install
cd -
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- usbmuxd: USB multiplexing daemon that lets libimobiledevice reach iPhone/iPad devices over USB. Ported by request; see ports/usbmuxd/README.md. 1.1.1 is the last release (2020); patch 0001 lets it build against libplist 2.8. No udev rules or systemd unit (QNX has neither); preflight (pairing on plug-in) is kept.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH usbmuxd`.

### 5. What it installs

2 files under `/usr/local`, 1 programs.

```
/usr/local/sbin/usbmuxd
```

The complete list is `stage/<arch>/.manifest/usbmuxd` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa usbmuxd
ls dists/8.0/*/ | grep '^usbmuxd-'
```

This writes `usbmuxd-<ver>-r0.tar.gz` (run time) and `usbmuxd-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add usbmuxd
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/usbmuxd-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/usbmuxd-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_usbmuxd`](../../tests/src/) links usbmuxd the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-usbmuxd`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-s-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-usbmuxd
/usr/local/bin/qnx-port-tests/test_usbmuxd
```

```
== usbmuxd ==
  ok   ...
PASS usbmuxd
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_usbmuxd` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_usbmuxd`](../../tests/src/) -- a program linked against usbmuxd the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - --version: …
   - --help lists the options
   - daemon initialised
   - 0 devices detected
   - socket /var/run/usbmuxd created
   - clean shutdown on SIGTERM

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | usbmuxd 1.1.1-r0 | ❌ FAIL | 2026-12-07 | [log](../../tests/logs/8.0.6/aarch64le/usbmuxd-1.1.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | usbmuxd 1.1.1-r1 | ✅ PASS | 2026-12-07 | [log](../../tests/logs/8.0.6/aarch64le/usbmuxd-1.1.1-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | usbmuxd 1.1.1-r2 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/usbmuxd-1.1.1-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | usbmuxd 1.1.1-r3 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/aarch64le/usbmuxd-1.1.1-r3.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | usbmuxd 1.1.1-r4 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/usbmuxd-1.1.1-r4.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | usbmuxd 1.1.1-r0 | ❌ FAIL | 2026-12-07 | [log](../../tests/logs/8.0.6/x86_64/usbmuxd-1.1.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | usbmuxd 1.1.1-r1 | ✅ PASS | 2026-12-07 | [log](../../tests/logs/8.0.6/x86_64/usbmuxd-1.1.1-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | usbmuxd 1.1.1-r2 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/usbmuxd-1.1.1-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | usbmuxd 1.1.1-r3 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/usbmuxd-1.1.1-r3.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | usbmuxd 1.1.1-r4 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/usbmuxd-1.1.1-r4.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.1.1**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add usbmuxd=<version>`), sources in `ported/usbmuxd/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates usbmuxd`; port one with `scripts/port-update usbmuxd`.

<details><summary>recipe.sh</summary>

```bash
# usbmuxd: USB multiplexing daemon that lets libimobiledevice reach iPhone/iPad devices over USB. Ported by request; see ports/usbmuxd/README.md.
# 1.1.1 is the last release (2020); patch 0001 lets it build against libplist 2.8.
# No udev rules or systemd unit (QNX has neither); preflight (pairing on plug-in) is kept.
VERSION=1.1.1; GIT=https://github.com/libimobiledevice/usbmuxd.git; REF=1.1.1
DEPS="libusb libplist libimobiledevice-glue libimobiledevice"            # components it needs first (ports/<name>), space separated
BUILDSYS=autotools
CONF_ARGS_EXTRA=( --disable-static --without-systemd --with-udevrulesdir=no )
CONF_ENV=( ac_cv_func_malloc_0_nonnull=yes ac_cv_func_realloc_0_nonnull=yes )
# ^ cross build: configure cannot run its malloc(0) probe, assumes the worst and then links
#   against rpl_malloc/rpl_realloc replacements nothing provides.
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
