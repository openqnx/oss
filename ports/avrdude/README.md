# avrdude 8.3

> avrdude: programmer for AVR microcontrollers

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/avrdudes/avrdude/archive/refs/tags/v8.3.tar.gz |
| SHA-256 | `6c6fe3606f2ef331e502fb9c1d418ba09eb9705e811efbe18259025a9787ee3d` |
| Build system | CMake |
| QNX patches | 0 |
| Build dependencies | [`libusb`](../libusb/) [`libusb-compat`](../libusb-compat/) [`hidapi`](../hidapi/) [`libftdi`](../libftdi/) [`libserialport`](../libserialport/) [`elfutils`](../elfutils/) [`readline`](../readline/) [`ncurses`](../ncurses/) |
| Run-time dependencies | [`hidapi`](../hidapi/) [`libftdi`](../libftdi/) [`libserialport`](../libserialport/) [`libusb`](../libusb/) [`libusb-compat`](../libusb-compat/) [`ncurses`](../ncurses/) [`readline`](../readline/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_avrdude`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `avrdude` (programs, shared libraries, run-time data) and `avrdude-dev` (headers, pkg-config/CMake files, static libraries; needs `avrdude`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`avrdude`](https://openqnx.github.io/oss/package/x86_64/avrdude.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/avrdude.html)) · [`avrdude-dev`](https://openqnx.github.io/oss/package/x86_64/avrdude-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/avrdude-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add avrdude` (dependencies come along); one version: `apk add avrdude=<version>` | `apk del avrdude` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install avrdude` (dependencies first) | `oss-get remove avrdude` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`avrdude-dev` the same way, by its own name (`apk add avrdude-dev`, `oss-get install avrdude-dev`, by hand with its own file and list `avrdude-dev.list`); remove it before `avrdude`, which it needs.

```sh
# on the QNX target, as root
apk add avrdude avrdude-dev
apk add qnx-test-avrdude && /usr/local/bin/qnx-port-tests/test_avrdude    # its on-target test, from tests-8.0.6-<arch>
apk del avrdude avrdude-dev qnx-test-avrdude
```

By hand (B-2), from the release `packages-8.0.6-<arch>`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/avrdude.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/avrdude.list
rm var/lib/manual/avrdude.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild avrdude` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (10 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild libusb libusb-compat hidapi libftdi libserialport elfutils readline ncurses
```

<details><summary>Full build chain (10)</summary>

[`elfutils`](../elfutils/) [`hidapi`](../hidapi/) [`libconfuse`](../libconfuse/) [`libftdi`](../libftdi/) [`libserialport`](../libserialport/) [`libusb`](../libusb/) [`libusb-compat`](../libusb-compat/) [`ncurses`](../ncurses/) [`readline`](../readline/) [`zlib`](../zlib/)
</details>

### 2. Get the upstream source

```bash
URL=https://github.com/avrdudes/avrdude/archive/refs/tags/v8.3.tar.gz
mkdir -p dist src/avrdude
curl -fL -o dist/$(basename $URL) $URL
echo "6c6fe3606f2ef331e502fb9c1d418ba09eb9705e811efbe18259025a9787ee3d  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/avrdude --strip-components=1
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/avrdude; B=build/$QNX_ARCH/avrdude; mkdir -p $B
```

```bash
do_install() {
  DESTDIR="$STAGE" cmake --install "$B"
  # elf2tag, a shell script for making avrdude terminal scripts from ELF files,
  # needs avr-gcc's tools.
  install -Dm644 "$S/COPYING" "$STAGE$PREFIX/share/licenses/avrdude/COPYING"
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- avrdude: programs AVR microcontrollers: flash, EEPROM, fuses and lock bits, through a boot loader on a serial port (Arduino) or a USB programmer, with a terminal mode ("avrdude -c arduino -p m328p -P /dev/serusb1 -U flash:w:a.hex").
- USB programmers are reached through libusb (USBasp, CH341A), its old 0.1 interface (USBtiny, AVRISP mkII, JTAGICE mkII, PICkit, FLIP boot loaders), hidapi (Atmel-ICE, mEDBG) and libftdi (FTDI chips); serial ports through libserialport. ELF files are read with elfutils' libelf; the terminal mode ("avrdude -t") edits its command line with readline.
- elfutils keeps to a directory of its own. The SDP has a static libelf, which cannot go into a shared library on x86_64.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH avrdude`.

### 5. What it installs

10 files under `/usr/local`: 3 shared-library entries, 2 programs, 2 headers.

```
/usr/local/lib/libavrdude.so
/usr/local/lib/libavrdude.so.5
/usr/local/lib/libavrdude.so.5.0.0
/usr/local/bin/avrdude
/usr/local/bin/elf2tag
```

The complete list is `stage/<arch>/.manifest/avrdude` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa avrdude
ls dists/8.0/*/ | grep '^avrdude-'
```

This writes `avrdude-<ver>-r0.tar.gz` (run time) and `avrdude-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add avrdude
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/avrdude-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/avrdude-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_avrdude`](../../tests/src/) links avrdude the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-avrdude`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-avrdude
/usr/local/bin/qnx-port-tests/test_avrdude
```

```
== avrdude ==
  ok   ...
PASS avrdude
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_avrdude` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_avrdude`](../../tests/src/) -- a program linked against avrdude the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - version 8.3
   - programmer …
   - part ATmega328P (… parts)
   - 16 bytes written and verified
   - read back
   - fuse 0xe2
   - a wrong checksum is reported

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | avrdude 8.3-r1 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/avrdude-8.3-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | avrdude 8.3-r1 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/avrdude-8.3-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **8.3**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add avrdude=<version>`), sources in `ported/avrdude/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates avrdude`; port one with `scripts/port-update avrdude`.

<details><summary>recipe.sh</summary>

```bash
# avrdude: programs AVR microcontrollers: flash, EEPROM, fuses and lock bits,
# through a boot loader on a serial port (Arduino) or a USB programmer, with a
# terminal mode ("avrdude -c arduino -p m328p -P /dev/serusb1 -U flash:w:a.hex").
VERSION=8.3
TARBALL=https://github.com/avrdudes/avrdude/archive/refs/tags/v8.3.tar.gz
SHA256=6c6fe3606f2ef331e502fb9c1d418ba09eb9705e811efbe18259025a9787ee3d
# USB programmers are reached through libusb (USBasp, CH341A), its old 0.1
# interface (USBtiny, AVRISP mkII, JTAGICE mkII, PICkit, FLIP boot loaders),
# hidapi (Atmel-ICE, mEDBG) and libftdi (FTDI chips); serial ports through
# libserialport. ELF files are read with elfutils' libelf; the terminal mode
# ("avrdude -t") edits its command line with readline.
DEPS="libusb libusb-compat hidapi libftdi libserialport elfutils readline ncurses"
RUNTIME_DEPS="elfutils"   # its library is in a private directory, which no package dependency finds by itself
BUILDSYS=cmake
# elfutils keeps to a directory of its own. The SDP has a static libelf, which
# cannot go into a shared library on x86_64.
ELFUTILS=$PREFIX/opt/elfutils
CMAKE_ARGS_EXTRA=( "-DCMAKE_C_FLAGS=-I$STAGE$ELFUTILS/include -isystem $STAGE$PREFIX/include $QNX_PREFIX_MAP_FLAGS"
  -DHAVE_LIBELF="$STAGE$ELFUTILS/lib/libelf.so" -DCMAKE_INSTALL_RPATH="$ELFUTILS/lib"
  -DBUILD_SHARED_LIBS=ON -DBUILD_DOC=OFF
  -DHAVE_LINUXGPIO=OFF -DHAVE_LINUXSPI=OFF -DHAVE_PARPORT=OFF
  -DCMAKE_INSTALL_SYSCONFDIR=etc -DFORCE_DISABLE_PYTHON_SUPPORT=ON
  -DCMAKE_DISABLE_FIND_PACKAGE_Git=ON )
do_install() {
  DESTDIR="$STAGE" cmake --install "$B"
  # elf2tag, a shell script for making avrdude terminal scripts from ELF files,
  # needs avr-gcc's tools.
  install -Dm644 "$S/COPYING" "$STAGE$PREFIX/share/licenses/avrdude/COPYING"
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
