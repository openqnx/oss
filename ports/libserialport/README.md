# libserialport 0.1.2

> Cross-platform serial port access library (sigrok)

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://github.com/sigrokproject/libserialport.git (tag `libserialport-0.1.2`) |
| Build system | GNU Autotools |
| QNX patches | 3 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_libserialport`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `libserialport` (programs, shared libraries, run-time data) and `libserialport-dev` (headers, pkg-config/CMake files, static libraries; needs `libserialport`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`libserialport`](https://openqnx.github.io/oss/package/x86_64/libserialport.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libserialport.html)) · [`libserialport-dev`](https://openqnx.github.io/oss/package/x86_64/libserialport-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libserialport-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add libserialport` (dependencies come along); one version: `apk add libserialport=<version>` | `apk del libserialport` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install libserialport` (dependencies first) | `oss-get remove libserialport` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`libserialport-dev` the same way, by its own name (`apk add libserialport-dev`, `oss-get install libserialport-dev`, by hand with its own file and list `libserialport-dev.list`); remove it before `libserialport`, which it needs.

```sh
# on the QNX target, as root
apk add libserialport libserialport-dev
apk add qnx-test-libserialport && /usr/local/bin/qnx-port-tests/test_libserialport    # its on-target test, from tests-8.0.6-<arch>-l
apk del libserialport libserialport-dev qnx-test-libserialport
```

By hand (B-2), from the release `packages-8.0.6-<arch>-l`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-l/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/libserialport.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/libserialport.list
rm var/lib/manual/libserialport.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild libserialport` performs exactly the same steps (2–5) in one command.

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
git clone --depth 1 -b libserialport-0.1.2 --recurse-submodules --shallow-submodules \
    https://github.com/sigrokproject/libserialport.git src/libserialport
```

### 3. Apply the QNX patches

3 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/libserialport < ports/libserialport/patches/0001-qnx-termios.patch
patch -p1 -d src/libserialport < ports/libserialport/patches/0002-qnx-port-enumeration.patch
patch -p1 -d src/libserialport < ports/libserialport/patches/0003-clear-rtscts-flow-control.patch
```

**[`0001-qnx-termios.patch`](patches/0001-qnx-termios.patch)** — Use QNX's termios: speeds as numbers, IHFLOW/OHFLOW, PARSTK, locks that may be missing.

> QNX's <termios.h> differs from the Linux/BSD one the library is written for:
>
> - There are B constants up to B115200 only, and each is the rate itself
>   (speed_t is the number of bits per second). B230400/B460800 are left out
>   of the table where they do not exist, and a rate that is not in the
>   table is passed to cfsetospeed()/cfsetispeed() as it is and read back
>   with cfgetospeed(), so sp_set_baudrate() takes any rate the driver can
>   produce instead of answering "not supported".
> - There is no CRTSCTS. RTS/CTS flow control is IHFLOW|OHFLOW in c_cflag.
>   set_config() sets CRTSCTS in c_iflag; with the QNX values that would be
>   IGNBRK|BRKINT. On QNX the flag goes to c_cflag, where get_config() reads
>   it (both bits must be set to report flow control).
> - Mark/space parity is PARSTK (with PARODD for mark), used as CMSPAR.
> - -std=c99 hides strdup, realpath, PATH_MAX and the termios flags above
>   unless _QNX_SOURCE is defined.
> - sp_open() takes an advisory lock with flock() and then asks for
>   TIOCEXCL. A QNX resource manager that implements neither answers ENOSYS
>   (ENOTSUP), which says the device cannot be locked, not that someone
>   else holds it: the port is opened without the lock, as the library
>   already does when TIOCEXCL answers EINVAL/ENOTTY. A lock held by
>   another process (EWOULDBLOCK) still fails.

Touches: `libserialport_internal.h`, `serialport.c` · Upstream status: QNX-specific

**[`0002-qnx-port-enumeration.patch`](patches/0002-qnx-port-enumeration.patch)** — List the serial ports of QNX (/dev/ser<N>, /dev/serusb<N>).

> configure knows Linux, macOS, Windows and FreeBSD; on any other system it
> defines NO_ENUMERATION and NO_PORT_METADATA, and sp_list_ports() answers
> "not supported". QNX's serial drivers register their ports in the path
> space as /dev/ser1, /dev/ser2, ... and the USB serial driver as
> /dev/serusb1, ...; a name is there only while a driver serves it. qnx.c
> lists the character devices of /dev with such a name (in numeric order,
> none is opened) and gives each port its device name as description. USB
> ports get the USB transport type; their bus, address and VID/PID are not
> known (QNX has no sysfs). sp_get_port_by_name() accepts any existing
> device, so pseudo terminals and drivers started under another name work.

Touches: `Makefile.am`, `configure.ac`, `qnx.c` · Upstream status: QNX-specific

**[`0003-clear-rtscts-flow-control.patch`](patches/0003-clear-rtscts-flow-control.patch)** — Turn RTS/CTS flow control off again where there is no termiox

> set_config() sets CRTSCTS when RTS/CTS flow control is asked for, but in the
> branch for systems without termiox (all but Linux and some Unix systems) it
> never cleared the flag: sp_set_flowcontrol(port, SP_FLOWCONTROL_NONE)
> answered SP_OK and the port kept its hardware flow control.

Touches: `serialport.c` · Upstream status: Pending

### 4. Configure, build and install into the staging tree

```bash
# A git checkout has no ./configure yet
( cd src/libserialport && if [ -f autogen.sh ]; then NOCONFIGURE=1 ./autogen.sh; else autoreconf -fi; fi )
mkdir -p build/$QNX_ARCH/libserialport && cd build/$QNX_ARCH/libserialport
CC="qcc -V$QCC_TARGET -D_QNX_SOURCE" CXX="q++ -V${QCC_TARGET}_cxx -D_QNX_SOURCE" \
CPP="$QNX_HOST/usr/bin/$QNX_TRIPLE-gcc -E" \
CPPFLAGS="-D_QNX_SOURCE -I$STAGE/usr/local/include -I$QNX_TARGET/usr/include" \
CFLAGS="$CPPFLAGS" CXXFLAGS="$CPPFLAGS" \
LDFLAGS="-L$STAGE/usr/local/lib -Wl,-rpath-link,$STAGE/usr/local/lib \
         -lsocket -lm -leventfd -lepoll -lsignalfd -ltimerfd -lfsnotify" \
$OLDPWD/src/libserialport/configure --host=$QNX_TRIPLE --prefix=/usr/local
make -j$(nproc)
make DESTDIR=$STAGE install
cd -
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- libserialport (sigrok): a small C library for serial ports -- list the ports, open one, set baud rate, frame and flow control, blocking and non-blocking reads and writes with timeouts, modem lines, break, and waiting for events on several ports. The base of the sigrok tools and of many programs that talk to instruments and boards. On QNX the ports are /dev/ser<N> and /dev/serusb<N> (patch 0002); the termios differences are in patch 0001. The release ships no configure: qnxbuild generates it (autogen.sh). Note: the 0.1.2 release's libserialport.h still carries the 0.1.1 version macros, so sp_get_package_version_string() answers "0.1.1"; pkg-config reports 0.1.2.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH libserialport`.

### 5. What it installs

5 files under `/usr/local`: 2 shared-library entries, 1 headers.

```
/usr/local/lib/libserialport.so
/usr/local/lib/libserialport.so.1
```

The complete list is `stage/<arch>/.manifest/libserialport` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa libserialport
ls dists/8.0/*/ | grep '^libserialport-'
```

This writes `libserialport-<ver>-r0.tar.gz` (run time) and `libserialport-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add libserialport
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/libserialport-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/libserialport-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_libserialport`](../../tests/src/) links libserialport the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-libserialport`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-l`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-libserialport
/usr/local/bin/qnx-port-tests/test_libserialport
```

```
== libserialport ==
  ok   ...
PASS libserialport
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_libserialport` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_libserialport`](../../tests/src/) -- a program linked against libserialport the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - package version 0.1.x
   - library interface 1 (age 1): libserialport.so.0
   - sp_list_ports succeeds (enumeration is supported)
   - the list is the /dev/ser<N> and /dev/serusb<N> character devices
   - sp_list_ports(NULL) is an argument error
   - a port that does not exist is refused
   - null arguments are refused
   - openpty gives a pseudo terminal pair
   - sp_get_port_by_name of the slave side
   - the port name is the device path
   - transport native, with a description
   - sp_copy_port
   - reading a port that is not open is an argument error
   - sp_open read/write
   - the port handle is a terminal file descriptor
   - sp_open leaves the line raw: no canonical mode, echo, signals or output processing
   - 115200 8N1 is accepted
   - sp_new_config
   - sp_get_config reads 115200 8N1 back
   - the terminal itself is at 115200 8N1
   - 9600 7E2 is accepted
   - sp_get_config reads back 9600 baud and the frame the terminal holds
   - odd parity sets PARENB|PARODD and is read back
   - 9 data bits and 3 stop bits are argument errors
   - 250000 baud (no B constant) is set on the terminal and read back
   - ... and 31 more

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libserialport 0.1.2-r0 | ❌ FAIL | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/libserialport-0.1.2-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libserialport 0.1.2-r1 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/libserialport-0.1.2-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libserialport 0.1.2-r2 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/libserialport-0.1.2-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libserialport 0.1.2-r0 | ❌ FAIL | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/libserialport-0.1.2-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libserialport 0.1.2-r1 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/libserialport-0.1.2-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libserialport 0.1.2-r2 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/libserialport-0.1.2-r2.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **0.1.2**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add libserialport=<version>`), sources in `ported/libserialport/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates libserialport`; port one with `scripts/port-update libserialport`.

<details><summary>recipe.sh</summary>

```bash
# libserialport (sigrok): a small C library for serial ports -- list the
# ports, open one, set baud rate, frame and flow control, blocking and
# non-blocking reads and writes with timeouts, modem lines, break, and
# waiting for events on several ports. The base of the sigrok tools and of
# many programs that talk to instruments and boards.
# On QNX the ports are /dev/ser<N> and /dev/serusb<N> (patch 0002); the
# termios differences are in patch 0001. The release ships no configure:
# qnxbuild generates it (autogen.sh).
# Note: the 0.1.2 release's libserialport.h still carries the 0.1.1 version
# macros, so sp_get_package_version_string() answers "0.1.1"; pkg-config
# reports 0.1.2.
VERSION=0.1.2; GIT=https://github.com/sigrokproject/libserialport.git; REF=libserialport-0.1.2
BUILDSYS=autotools
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
