# gpsd 3.28

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://gitlab.com/gpsd/gpsd.git (tag `release-3.28`) |
| Build system | custom (see recipe) |
| QNX patches | 2 |
| Build dependencies | [`ncurses`](../ncurses/) |
| Run-time dependencies | [`ncurses`](../ncurses/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_gpsd`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `gpsd` (programs, shared libraries, run-time data) and `gpsd-dev` (headers, pkg-config/CMake files, static libraries; needs `gpsd`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`gpsd`](https://openqnx.github.io/oss/package/x86_64/gpsd.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/gpsd.html)) · [`gpsd-dev`](https://openqnx.github.io/oss/package/x86_64/gpsd-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/gpsd-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add gpsd` (dependencies come along); one version: `apk add gpsd=<version>` | `apk del gpsd` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install gpsd` (dependencies first) | `oss-get remove gpsd` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`gpsd-dev` the same way, by its own name (`apk add gpsd-dev`, `oss-get install gpsd-dev`, by hand with its own file and list `gpsd-dev.list`); remove it before `gpsd`, which it needs.

```sh
# on the QNX target, as root
apk add gpsd gpsd-dev
apk add qnx-test-gpsd && /usr/local/bin/qnx-port-tests/test_gpsd    # its on-target test, from tests-8.0.6-<arch>
apk del gpsd gpsd-dev qnx-test-gpsd
```

By hand (B-2), from the release `packages-8.0.6-<arch>`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/gpsd.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/gpsd.list
rm var/lib/manual/gpsd.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild gpsd` performs exactly the same steps (2–5) in one command.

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
./scripts/qnxbuild ncurses
```

### 2. Get the upstream source

```bash
git clone --depth 1 -b release-3.28 --recurse-submodules --shallow-submodules \
    https://gitlab.com/gpsd/gpsd.git src/gpsd
```

### 3. Apply the QNX patches

2 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/gpsd < ports/gpsd/patches/0001-qnx-no-sysv-shm.patch
patch -p1 -d src/gpsd < ports/gpsd/patches/0002-qnx-serial-speeds.patch
```

**[`0001-qnx-no-sysv-shm.patch`](patches/0001-qnx-no-sysv-shm.patch)** — QNX has no System V shared memory (no <sys/ipc.h>, <sys/shm.h>, shmget()), which gpsd uses only for the NTP SHM refclock segments it shares with ntpd/chrony; libgps (ntpshmread.c) and gpsd include it unconditionally. On QNX ntpshm.h supplies stand-ins that fail with ENOSYS, which the callers already handle, so everything else builds and runs. (The SHM export of fixes to clients is switched off in the recipe: shm_export=no.)

Touches: `include/ntpshm.h` · Upstream status: QNX-specific

**[`0002-qnx-serial-speeds.patch`](patches/0002-qnx-serial-speeds.patch)** — QNX's <termios.h> has no B230400 (its speed_t is the baud rate itself and it names nothing above B115200) and no CRTSCTS (RTS/CTS flow control is IHFLOW | OHFLOW). The speed table now uses B230400 only where it exists and on QNX lists 230400, 460800 and 921600 as plain rates; CRTSCTS falls back to IHFLOW | OHFLOW on QNX instead of 0, so gpsd really turns hardware flow control off.

Touches: `gpsd/serial.c` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/gpsd; B=build/$QNX_ARCH/gpsd; mkdir -p $B
```

```bash
do_build() { _gpsd_scons build; }
```

```bash
do_install() { DESTDIR="$STAGE" _gpsd_scons install; }
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- gpsd: GPS service daemon -- reads GPS/GNSS receivers on serial ports and serves the fixes to clients over TCP (libgps, gpspipe, gpsdecode, cgps ...). Ported by request; see ports/gpsd/README.md.
- ncurses: the full-screen clients cgps and gpsmon.
- gpsd builds with SCons, in a venv of its own (the build machine's Python may refuse a pip install outside one), in the source tree. Left out: Python modules and the Python clients (gpsfake, xgps, ...; the target's Python is another build), Qt bindings, D-Bus export, BlueZ and libusb device discovery, systemd socket activation and the Raspberry Pi HAT pin magic (Linux only). No shared-memory export: QNX has no System V shared memory (sys/shm.h); clients get the fixes over the socket. Man pages need asciidoctor. target_platform=qnx: no Linux- or BSD-only build flags; the tools come from the environment (CC, CXX, AR, SHLINK), as for any cross build.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH gpsd`.

### 5. What it installs

34 files under `/usr/local`: 6 shared-library entries, 14 programs, 2 headers.

```
/usr/local/lib/libgps.so
/usr/local/lib/libgps.so.33
/usr/local/lib/libgps.so.33.0.0
/usr/local/lib/libgpsdpacket.so
/usr/local/lib/libgpsdpacket.so.33
/usr/local/lib/libgpsdpacket.so.33.0.0
/usr/local/bin/cgps
/usr/local/bin/gps2udp
/usr/local/bin/gpsctl
/usr/local/bin/gpsdebuginfo
/usr/local/bin/gpsdecode
/usr/local/bin/gpsmon
/usr/local/bin/gpspipe
/usr/local/bin/gpsrinex
/usr/local/bin/gpssnmp
/usr/local/bin/gpxlogger
...
```

The complete list is `stage/<arch>/.manifest/gpsd` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa gpsd
ls dists/8.0/*/ | grep '^gpsd-'
```

This writes `gpsd-<ver>-r0.tar.gz` (run time) and `gpsd-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add gpsd
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/gpsd-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/gpsd-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_gpsd`](../../tests/src/) links gpsd the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-gpsd`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-gpsd
/usr/local/bin/qnx-port-tests/test_gpsd
```

```
== gpsd ==
  ok   ...
PASS gpsd
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_gpsd` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_gpsd`](../../tests/src/) -- a program linked against gpsd the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - fake gpsd listening
   - gps_open to the fake gpsd
   - gps_stream(WATCH_ENABLE|WATCH_JSON)
   - VERSION banner: release 3.28, protocol 3.16
   - TPV report: 3D fix
   - fix position and speed
   - fix time
   - ?WATCH command sent
   - iso8601_to_timespec
   - WGS84: 1 degree on the equator = 111319.49 m

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gpsd 3.28-r0 | ✅ PASS | 2026-12-07 | [log](../../tests/logs/8.0.6/aarch64le/gpsd-3.28-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gpsd 3.28-r0 | ✅ PASS | 2026-12-07 | [log](../../tests/logs/8.0.6/x86_64/gpsd-3.28-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **3.28**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add gpsd=<version>`), sources in `ported/gpsd/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates gpsd`; port one with `scripts/port-update gpsd`.

<details><summary>recipe.sh</summary>

```bash
# gpsd: GPS service daemon -- reads GPS/GNSS receivers on serial ports and serves the fixes to clients over TCP (libgps, gpspipe, gpsdecode, cgps ...). Ported by request; see ports/gpsd/README.md.
VERSION=3.28; GIT=https://gitlab.com/gpsd/gpsd.git; REF=release-3.28
# ncurses: the full-screen clients cgps and gpsmon.
DEPS="ncurses"
BUILDSYS=custom
# gpsd builds with SCons, in a venv of its own (the build machine's Python
# may refuse a pip install outside one), in the source tree.
# Left out: Python modules and the Python clients (gpsfake, xgps, ...; the
# target's Python is another build), Qt bindings, D-Bus export, BlueZ and
# libusb device discovery, systemd socket activation and the Raspberry Pi
# HAT pin magic (Linux only). No shared-memory export: QNX has no System V
# shared memory (sys/shm.h); clients get the fixes over the socket.
# Man pages need asciidoctor.
# target_platform=qnx: no Linux- or BSD-only build flags; the tools come from
# the environment (CC, CXX, AR, SHLINK), as for any cross build.
_gpsd_scons() {
  local v="$BUILD_DIR/host/scons-venv"
  [ -x "$v/bin/scons" ] || { python3 -m venv "$v" && "$v/bin/pip" install -q scons; } || return 1
  # SCons runs the tools with an environment of its own, without the QNX_*
  # variables qcc needs (SDP location, target, licence configuration): hand
  # them over on the tool's command line. Shared libraries link with q++:
  # libgps carries the C++ binding libgpsmm, so it needs the C++ runtime.
  local q="env QNX_HOST=$QNX_HOST QNX_TARGET=$QNX_TARGET QNX_CONFIGURATION=$QNX_CONFIGURATION"
  [ -n "$QNX_CONFIGURATION_EXCLUSIVE" ] && q+=" QNX_CONFIGURATION_EXCLUSIVE=$QNX_CONFIGURATION_EXCLUSIVE"
  q+=" $QNX_HOST/usr/bin"
  ( cd "$S" && CC="$q/qcc -V$QCC_TARGET -D_QNX_SOURCE" CXX="$q/q++ -V${QCC_TARGET}_cxx -D_QNX_SOURCE" \
      SHLINK="$q/q++ -V${QCC_TARGET}_cxx" AR="$QNX_HOST/usr/bin/nto${QNX_CPU}-ar" STRIP="$QNX_HOST/usr/bin/nto${QNX_CPU}-strip" \
      CPPFLAGS="-I$STAGE_SYSROOT$PREFIX/include -I$STAGE_SYSROOT$PREFIX/include/ncursesw" \
      CFLAGS="$QNX_PREFIX_MAP_FLAGS" CXXFLAGS="$QNX_PREFIX_MAP_FLAGS" \
      LDFLAGS="-L$STAGE_SYSROOT$PREFIX/lib -Wl,-rpath-link,$STAGE_SYSROOT$PREFIX/lib -lsocket -lm" \
      "$v/bin/python" -m SCons -j4 prefix="$PREFIX" target_platform=qnx \
        python=no qt=no xgps=no manbuild=no dbus_export=no shm_export=no bluez=no usb=no systemd=no magic_hat=no \
        ncurses=yes nostrip=yes "$@" )
}
do_build() { _gpsd_scons build; }
do_install() { DESTDIR="$STAGE" _gpsd_scons install; }
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
