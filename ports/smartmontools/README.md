# smartmontools 8.0

> smartctl and smartd: read the SMART health data, attributes and logs of SATA and NVMe disks

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://github.com/smartmontools/smartmontools/releases/download/v8.0/smartmontools-8.0.tar.gz |
| SHA-256 | `3498fe1fdd1f469a8c762441a3b254bbfbccd46d80a471887bc7df24f4735832` |
| Build system | GNU Autotools |
| QNX patches | 2 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_smartmontools`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `smartmontools` (programs, shared libraries, run-time data) and `smartmontools-dev` (headers, pkg-config/CMake files, static libraries; needs `smartmontools`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`smartmontools`](https://openqnx.github.io/oss/package/x86_64/smartmontools.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/smartmontools.html)) · [`smartmontools-dev`](https://openqnx.github.io/oss/package/x86_64/smartmontools-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/smartmontools-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add smartmontools` (dependencies come along); one version: `apk add smartmontools=<version>` | `apk del smartmontools` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install smartmontools` (dependencies first) | `oss-get remove smartmontools` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`smartmontools-dev` the same way, by its own name (`apk add smartmontools-dev`, `oss-get install smartmontools-dev`, by hand with its own file and list `smartmontools-dev.list`); remove it before `smartmontools`, which it needs.

```sh
# on the QNX target, as root
apk add smartmontools smartmontools-dev
apk add qnx-test-smartmontools && /usr/local/bin/qnx-port-tests/test_smartmontools    # its on-target test, from tests-8.0.6-<arch>-s-z
apk del smartmontools smartmontools-dev qnx-test-smartmontools
```

By hand (B-2), from the release `packages-8.0.6-<arch>-s-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-s-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/smartmontools.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/smartmontools.list
rm var/lib/manual/smartmontools.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild smartmontools` performs exactly the same steps (2–5) in one command.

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
URL=https://github.com/smartmontools/smartmontools/releases/download/v8.0/smartmontools-8.0.tar.gz
mkdir -p dist src/smartmontools
curl -fL -o dist/$(basename $URL) $URL
echo "3498fe1fdd1f469a8c762441a3b254bbfbccd46d80a471887bc7df24f4735832  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/smartmontools --strip-components=1
```

### 3. Apply the QNX patches

2 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/smartmontools < ports/smartmontools/patches/0001-qnx8-device-access.patch
patch -p1 -d src/smartmontools < ports/smartmontools/patches/0002-qnx-no-sa-restart.patch
```

**[`0001-qnx8-device-access.patch`](patches/0001-qnx8-device-access.patch)** — Rewrite the QNX device access for the block drivers of QNX 8.

> The os_qnxnto.cpp of smartmontools dates from 2007. It was written for a
> 32-bit QNX 6 and no longer compiles: it stores pointers in the 32-bit fields
> of its own copy of the pass-through structure, uses the old interface of
> smartmontools (dev_legacy.cpp), knows ATA disks only and has no device scan.
>
> This is a new os_qnxnto.cpp on the current smart_interface classes. It uses
> what the headers of the SDP define and nothing else:
>
> - SCSI: DCMD_CAM_PASS_THRU with struct cam_pass_thru (<sys/dcmd_cam.h>,
>   <sys/cpt.h>). The path, target and LUN of the disk come from
>   DCMD_CAM_DEVINFO (<sys/cam_device.h>). Commands of up to 16 bytes, as
>   cam_cdb[16] allows. The timeout is left to the driver (CAM_TIME_DEFAULT),
>   because the header does not give the unit of cam_timeout.
> - ATA/SATA: devb-ahci and devb-eide are CAM SIMs that take SCSI commands, so
>   ATA commands are sent as SAT ATA PASS-THROUGH commands through the SCSI
>   path above, with the SAT layer smartmontools already has (scsiata.cpp).
>   "-d ata" and "-d sat" both select it.
> - NVMe: DCMD_SIM_NVME_PASS_THRU with struct nvme_pass_thru
>   (<hw/dcmd_sim_nvme.h>), admin commands only. Without "-d nvme,NSID" the
>   controller is addressed (broadcast namespace), because the headers do not
>   say which namespace a disk name stands for.
> - Data is sent in the devctl message behind the structure (and, for SCSI,
>   behind the sense buffer); the pointer fields hold offsets from the start
>   of the structure. This is how the old file used DCMD_CAM_PASS_THRU. The
>   same layout is used for the NVMe request.
> - Names: every devb-* driver calls its disks /dev/hd<n> unless it is started
>   with "disk name=<prefix>", so the name does not tell the kind of disk.
>   A disk named without "-d" is asked: first for an NVMe Identify Controller,
>   then for a SCSI INQUIRY; the vendor "ATA     " selects SAT as on the other
>   systems. "--scan" and DEVICESCAN list /dev/hd<n> and /dev/nvme<n> (whole
>   disks, not partitions).
> - Only device files are opened for these requests; a regular file or a
>   directory is refused before any devctl() is sent.
>
> os_qnxnto.h held private copies of the driver structures. They are gone;
> the SDP headers are included instead.

Touches: `lib/os_qnxnto.cpp`, `lib/os_qnxnto.h` · Upstream status: Pending

**[`0002-qnx-no-sa-restart.patch`](patches/0002-qnx-no-sa-restart.patch)** — smartd: build without SA_RESTART on QNX.

> QNX 8.0 does not implement SA_RESTART; its <signal.h> leaves the definition
> out, so set_signal() does not compile. Install the handlers
> without the flag when it is not defined. A system call that one of smartd's
> signals (HUP, USR1, USR2, INT, TERM, QUIT) interrupts then returns EINTR
> instead of being restarted, which is what QNX does in any case.

Touches: `src/smartd.cpp` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

```bash
mkdir -p build/$QNX_ARCH/smartmontools && cd build/$QNX_ARCH/smartmontools
CC="qcc -V$QCC_TARGET -D_QNX_SOURCE" CXX="q++ -V${QCC_TARGET}_cxx -D_QNX_SOURCE" \
CPP="$QNX_HOST/usr/bin/$QNX_TRIPLE-gcc -E" \
CPPFLAGS="-D_QNX_SOURCE -I$STAGE/usr/local/include -I$QNX_TARGET/usr/include" \
CFLAGS="$CPPFLAGS" CXXFLAGS="$CPPFLAGS" \
LDFLAGS="-L$STAGE/usr/local/lib -Wl,-rpath-link,$STAGE/usr/local/lib \
         -lsocket -lm -leventfd -lepoll -lsignalfd -ltimerfd -lfsnotify" \
LIBS=-lregex \
SOURCE_DATE_EPOCH=1798712174 \
$OLDPWD/src/smartmontools/configure --host=$QNX_TRIPLE --prefix=/usr/local \
    --sysconfdir=/usr/local/etc \
    --localstatedir=/usr/local/var \
    --with-os-deps=os_qnxnto.lo \
    --with-devel=no \
    --disable-shared \
    --with-initscriptdir=no \
    --with-smartd-service-file=no \
    --with-systemdenvfile=no \
    --with-libsystemd=no \
    --with-libcap-ng=no \
    --with-update-smart-drivedb=no \
    --with-gnupg=no
make -j$(nproc)
make DESTDIR=$STAGE install
cd -
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- smartmontools: smartctl prints what a disk records about its own health (SMART): identity, health status, attributes, temperature, error and self-test logs of ATA/SATA and NVMe disks ("smartctl -a /dev/hd0", "smartctl --scan"). smartd checks the disks named in smartd.conf at intervals and reports changes. Both need root to reach a disk. The disks are those of the devb-* block drivers (/dev/hd<n>, or /dev/nvme<n> when devb-nvme runs with "disk name=nvme"). SATA disks are reached through the drivers' SCSI pass-through, NVMe disks through the NVMe pass-through of devb-nvme.
- The drive database is matched with POSIX regular expressions, which QNX keeps in libregex rather than libc.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH smartmontools`.

### 5. What it installs

24 files under `/usr/local`, 2 programs.

```
/usr/local/sbin/smartctl
/usr/local/sbin/smartd
```

The complete list is `stage/<arch>/.manifest/smartmontools` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa smartmontools
ls dists/8.0/*/ | grep '^smartmontools-'
```

This writes `smartmontools-<ver>-r0.tar.gz` (run time) and `smartmontools-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add smartmontools
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/smartmontools-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/smartmontools-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_smartmontools`](../../tests/src/) links smartmontools the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-smartmontools`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-s-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-smartmontools
/usr/local/bin/qnx-port-tests/test_smartmontools
```

```
== smartmontools ==
  ok   ...
PASS smartmontools
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_smartmontools` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_smartmontools`](../../tests/src/) -- a program linked against smartmontools the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - smartctl -V: …
   - banner names this system
   - smartctl -V: no configure arguments
   - smartctl -h: usage (… lines)
   - examples name /dev/hd0
   - smartd -V
   - smartd -h: usage
   - unknown option: status 1
   - -P showall: … entries
   - known model: …
   - known SSD: family and attribute names
   - unknown model: said so
   - -B +file: entry read and matched, preset applied
   - -B +file: other firmware does not match
   - -B with a broken file: refused (status …)
   - drivedb.h installed
   - --scan: … line(s) for … disk(s), status 0
   - --scan: every line is '<disk> -d <type> # ...'
   - --scan -d ata|scsi|sat|nvme: status 0, no more lines than disks
   - --scan -j: JSON
   - --scan-open: … line(s), status 0
   - missing device: open fails, status 2
   - path outside /dev without -d: status 1
   - -d … on a regular file: refused, status 2
   - -d scsi on a directory: status 2
   - ... and 6 more

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | smartmontools 7.5-r0 | ✅ PASS | 2026-12-30 | [log](../../tests/logs/8.0.6/aarch64le/smartmontools-7.5-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | smartmontools 8.0-r0 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/smartmontools-8.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | smartmontools 7.5-r0 | ✅ PASS | 2026-12-30 | [log](../../tests/logs/8.0.6/x86_64/smartmontools-7.5-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | smartmontools 8.0-r0 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/smartmontools-8.0-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **8.0**. Kept from earlier: `7.5` ([recipe and patches](versions/7.5/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add smartmontools=<version>`), sources in `ported/smartmontools/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates smartmontools`; port one with `scripts/port-update smartmontools`.

<details><summary>recipe.sh</summary>

```bash
# smartmontools: smartctl prints what a disk records about its own health
# (SMART): identity, health status, attributes, temperature, error and
# self-test logs of ATA/SATA and NVMe disks ("smartctl -a /dev/hd0",
# "smartctl --scan"). smartd checks the disks named in smartd.conf at
# intervals and reports changes. Both need root to reach a disk.
#
# The disks are those of the devb-* block drivers (/dev/hd<n>, or
# /dev/nvme<n> when devb-nvme runs with "disk name=nvme"). SATA disks are
# reached through the drivers' SCSI pass-through, NVMe disks through the
# NVMe pass-through of devb-nvme.
VERSION=8.0
TARBALL=https://github.com/smartmontools/smartmontools/releases/download/v8.0/smartmontools-8.0.tar.gz
SHA256=3498fe1fdd1f469a8c762441a3b254bbfbccd46d80a471887bc7df24f4735832
BUILDSYS=autotools
# The drive database is matched with POSIX regular expressions, which QNX
# keeps in libregex rather than libc.
CONF_ENV=( LIBS=-lregex
  # "smartctl -V" prints the configure arguments, which name the directories
  # of the build machine. With SOURCE_DATE_EPOCH (here: the time of the 8.0
  # release) smartmontools leaves them out and prints this time instead.
  SOURCE_DATE_EPOCH=1798712174 )
CONF_ARGS_EXTRA=(
  # smartd.conf and smartd_warning.sh belong to the package tree's own etc.
  --sysconfdir=/usr/local/etc --localstatedir=/usr/local/var
  # patches/0001 is written for the current device interface: leave out
  # dev_legacy.cpp, which upstream adds for its old QNX file.
  --with-os-deps=os_qnxnto.lo
  # libsmartmon, new in 8.0, stays inside the programs: upstream calls its
  # interface work in progress (namespace v0).
  --with-devel=no --disable-shared
  # No init system to install scripts for; no capability library.
  --with-initscriptdir=no --with-smartd-service-file=no --with-systemdenvfile=no
  --with-libsystemd=no --with-libcap-ng=no
  # update-smart-drivedb would download a newer drivedb.h and write it over
  # the file of this package. The database of the release is built in and
  # installed as share/smartmontools/drivedb.h.
  --with-update-smart-drivedb=no --with-gnupg=no
)
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
