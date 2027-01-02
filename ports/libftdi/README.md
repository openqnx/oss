# libftdi 1.5

> libftdi: library for the USB chips of FTDI (serial, bit-bang, MPSSE)

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://www.intra2net.com/en/developer/libftdi/download/libftdi1-1.5.tar.bz2 |
| SHA-256 | `7c7091e9c86196148bd41177b4590dccb1510bfe6cea5bf7407ff194482eb049` |
| Build system | CMake |
| QNX patches | 0 |
| Build dependencies | [`libusb`](../libusb/) [`libconfuse`](../libconfuse/) |
| Run-time dependencies | [`libconfuse`](../libconfuse/) [`libusb`](../libusb/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_libftdi`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `libftdi` (programs, shared libraries, run-time data) and `libftdi-dev` (headers, pkg-config/CMake files, static libraries; needs `libftdi`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`libftdi`](https://openqnx.github.io/oss/package/x86_64/libftdi.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libftdi.html)) · [`libftdi-dev`](https://openqnx.github.io/oss/package/x86_64/libftdi-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libftdi-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add libftdi` (dependencies come along); one version: `apk add libftdi=<version>` | `apk del libftdi` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install libftdi` (dependencies first) | `oss-get remove libftdi` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`libftdi-dev` the same way, by its own name (`apk add libftdi-dev`, `oss-get install libftdi-dev`, by hand with its own file and list `libftdi-dev.list`); remove it before `libftdi`, which it needs.

```sh
# on the QNX target, as root
apk add libftdi libftdi-dev
apk add qnx-test-libftdi && /usr/local/bin/qnx-port-tests/test_libftdi    # its on-target test, from tests-8.0.6-<arch>-l
apk del libftdi libftdi-dev qnx-test-libftdi
```

By hand (B-2), from the release `packages-8.0.6-<arch>-l`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-l/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/libftdi.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/libftdi.list
rm var/lib/manual/libftdi.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild libftdi` performs exactly the same steps (2–5) in one command.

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
./scripts/qnxbuild libusb libconfuse
```

### 2. Get the upstream source

```bash
URL=https://www.intra2net.com/en/developer/libftdi/download/libftdi1-1.5.tar.bz2
mkdir -p dist src/libftdi
curl -fL -o dist/$(basename $URL) $URL
echo "7c7091e9c86196148bd41177b4590dccb1510bfe6cea5bf7407ff194482eb049  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/libftdi --strip-components=1
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/libftdi; B=build/$QNX_ARCH/libftdi; mkdir -p $B
```

```bash
do_install() {
  DESTDIR="$STAGE" cmake --install "$B"
  rm -f "$STAGE$PREFIX/lib/pkgconfig/libftdipp1.pc"
  local f
  for f in LICENSE COPYING.LIB COPYING.GPL; do install -Dm644 "$S/$f" "$STAGE$PREFIX/share/licenses/libftdi/$f"; done
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- libftdi: talks to FTDI's USB chips (FT232, FT2232H, FT232H ...) directly through libusb: serial, bit-bang and MPSSE modes, for JTAG and SPI adapters; ftdi_eeprom reads and writes the chips' configuration memory.
- The C++ wrapper (libftdipp, header files over Boost) and the examples are left out.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH libftdi`.

### 5. What it installs

14 files under `/usr/local`: 3 shared-library entries, 2 programs, 1 headers.

```
/usr/local/lib/libftdi1.so
/usr/local/lib/libftdi1.so.2
/usr/local/lib/libftdi1.so.2.5.0
/usr/local/bin/ftdi_eeprom
/usr/local/bin/libftdi1-config
```

The complete list is `stage/<arch>/.manifest/libftdi` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa libftdi
ls dists/8.0/*/ | grep '^libftdi-'
```

This writes `libftdi-<ver>-r0.tar.gz` (run time) and `libftdi-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add libftdi
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/libftdi-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/libftdi-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_libftdi`](../../tests/src/) links libftdi the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-libftdi`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-l`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-libftdi
/usr/local/bin/qnx-port-tests/test_libftdi
```

```
== libftdi ==
  ok   ...
PASS libftdi
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_libftdi` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_libftdi`](../../tests/src/) -- a program linked against libftdi the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - version 1.5
   - ftdi_new
   - a device ffff:fffe is not found
   - ftdi_set_baudrate without a device is an error
   - ftdi_eeprom_initdefaults
   - ftdi_eeprom_build
   - vendor 0403, product 6001, 200 mA in the image
   - decoded: the three strings

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libftdi 1.5-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/aarch64le/libftdi-1.5-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libftdi 1.5-r0 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/libftdi-1.5-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libftdi 1.5-r1 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/libftdi-1.5-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libftdi 1.5-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/libftdi-1.5-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libftdi 1.5-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/libftdi-1.5-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libftdi 1.5-r1 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/libftdi-1.5-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.5**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add libftdi=<version>`), sources in `ported/libftdi/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates libftdi`; port one with `scripts/port-update libftdi`.

<details><summary>recipe.sh</summary>

```bash
# libftdi: talks to FTDI's USB chips (FT232, FT2232H, FT232H ...) directly
# through libusb: serial, bit-bang and MPSSE modes, for JTAG and SPI adapters;
# ftdi_eeprom reads and writes the chips' configuration memory.
VERSION=1.5
TARBALL=https://www.intra2net.com/en/developer/libftdi/download/libftdi1-1.5.tar.bz2
SHA256=7c7091e9c86196148bd41177b4590dccb1510bfe6cea5bf7407ff194482eb049
DEPS="libusb libconfuse"
BUILDSYS=cmake
# The C++ wrapper (libftdipp, header files over Boost) and the examples are
# left out.
CMAKE_ARGS_EXTRA=( -DSTATICLIBS=OFF -DFTDIPP=OFF -DBUILD_TESTS=OFF -DEXAMPLES=OFF
  -DPYTHON_BINDINGS=OFF -DDOCUMENTATION=OFF -DFTDI_EEPROM=ON -DLIB_SUFFIX=
  # Found, libintl would be linked in though ftdi_eeprom does not call it.
  -DCMAKE_DISABLE_FIND_PACKAGE_Libintl=ON )
do_install() {
  DESTDIR="$STAGE" cmake --install "$B"
  rm -f "$STAGE$PREFIX/lib/pkgconfig/libftdipp1.pc"
  local f
  for f in LICENSE COPYING.LIB COPYING.GPL; do install -Dm644 "$S/$f" "$STAGE$PREFIX/share/licenses/libftdi/$f"; done
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
