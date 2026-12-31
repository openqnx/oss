# picotool 2.3.1

> picotool: inspect, convert, sign and load programs of Raspberry Pi microcontrollers

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/raspberrypi/picotool/archive/refs/tags/2.3.1.tar.gz |
| SHA-256 | `07946d294ab5c474b610660c53c5d94216e4ab13555de075ed521f98afc4f44c` |
| Build system | CMake |
| QNX patches | 2 |
| Build dependencies | [`libusb`](../libusb/) |
| Run-time dependencies | [`libusb`](../libusb/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_picotool`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `picotool` (programs, shared libraries, run-time data) and `picotool-dev` (headers, pkg-config/CMake files, static libraries; needs `picotool`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`picotool`](https://openqnx.github.io/oss/package/x86_64/picotool.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/picotool.html)) · [`picotool-dev`](https://openqnx.github.io/oss/package/x86_64/picotool-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/picotool-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add picotool` (dependencies come along); one version: `apk add picotool=<version>` | `apk del picotool` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install picotool` (dependencies first) | `oss-get remove picotool` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`picotool-dev` the same way, by its own name (`apk add picotool-dev`, `oss-get install picotool-dev`, by hand with its own file and list `picotool-dev.list`); remove it before `picotool`, which it needs.

```sh
# on the QNX target, as root
apk add picotool picotool-dev
apk add qnx-test-picotool && /usr/local/bin/qnx-port-tests/test_picotool    # its on-target test, from tests-8.0.6-<arch>-p
apk del picotool picotool-dev qnx-test-picotool
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/picotool.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/picotool.list
rm var/lib/manual/picotool.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild picotool` performs exactly the same steps (2–5) in one command.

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
./scripts/qnxbuild libusb
```

### 2. Get the upstream source

```bash
URL=https://github.com/raspberrypi/picotool/archive/refs/tags/2.3.1.tar.gz
mkdir -p dist src/picotool
curl -fL -o dist/$(basename $URL) $URL
echo "07946d294ab5c474b610660c53c5d94216e4ab13555de075ed521f98afc4f44c  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/picotool --strip-components=1
```

### 3. Apply the QNX patches

2 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/picotool < ports/picotool/patches/0001-qnx-terminal.patch
patch -p1 -d src/picotool < ports/picotool/patches/0002-bundled-mbedtls-first.patch
```

**[`0001-qnx-terminal.patch`](patches/0001-qnx-terminal.patch)** — Use the POSIX code for the terminal and for waiting on QNX

> This is a change for QNX. The size of the terminal, the pause between two
> tries and the hint about permissions were chosen by a list of systems without
> QNX; the pause fell back to Windows' Sleep().

Touches: `main.cpp` · Upstream status: Pending

**[`0002-bundled-mbedtls-first.patch`](patches/0002-bundled-mbedtls-first.patch)** — Search the bundled Mbed TLS headers before installed ones

> With "SYSTEM", CMake hands the directory to the compiler as one of the system
> directories, for QNX's qcc after the one where the mbedtls component's headers
> are (another major version). This is a change for QNX.

Touches: `lib/CMakeLists.txt` · Upstream status: Pending

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/picotool; B=build/$QNX_ARCH/picotool; mkdir -p $B
```

```bash
do_patch() {
  _pt_get "https://github.com/raspberrypi/pico-sdk/archive/refs/tags/$SDK.tar.gz" "pico-sdk-$SDK.tar.gz" "$SDK_SHA256" "$SRCROOT/pico-sdk" || return 1
  _pt_get "https://github.com/Mbed-TLS/mbedtls/archive/$MBEDTLS.tar.gz" "mbedtls-$MBEDTLS.tar.gz" "$MBEDTLS_SHA256" "$SRCROOT/pico-sdk/lib/mbedtls"
}
```

```bash
do_install() {
  DESTDIR="$STAGE" cmake --install "$B"
  local l="$STAGE$PREFIX/share/licenses/picotool"
  install -Dm644 "$S/LICENSE.TXT" "$l/LICENSE.TXT"
  install -Dm644 "$S/clipp/LICENSE" "$l/LICENSE.clipp"
  install -Dm644 "$S/lib/nlohmann_json/LICENSE.MIT" "$l/LICENSE.nlohmann_json"
  install -Dm644 "$S/lib/oofatfs/LICENSE" "$l/LICENSE.oofatfs"
  install -Dm644 "$S/lib/littlefs/LICENSE.md" "$l/LICENSE.littlefs"
  install -Dm644 "$S/pico-sdk/LICENSE.TXT" "$l/LICENSE.pico-sdk"
  install -Dm644 "$S/pico-sdk/lib/mbedtls/LICENSE" "$l/LICENSE.mbedtls"
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- picotool: for Raspberry Pi microcontrollers (RP2040, RP2350): shows what a program file (UF2, ELF, BIN) holds, converts, signs, hashes and encrypts it, and, over USB, loads and verifies flash, reads it back, reboots a board and reads or writes its one-time-programmable memory.
- Boards are found through libusb's QNX backend (io-usb-otg).
- Headers of the Pico SDK of the same version (BSD-3-Clause), and the Mbed TLS commit (3.6.6, Apache-2.0) that SDK names for its lib/mbedtls, which gives picotool signing and hashing. Both only for the build; nothing of the SDK runs on QNX.
- USE_PRECOMPILED: the small programs picotool runs ON THE BOARD (encrypted boot loader, flash id, RAM permissions) are Raspberry Pi's Arm binaries from the picotool sources; building them needs an arm-none-eabi compiler.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH picotool`.

### 5. What it installs

16 files under `/usr/local`, 1 programs.

```
/usr/local/bin/picotool
```

The complete list is `stage/<arch>/.manifest/picotool` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa picotool
ls dists/8.0/*/ | grep '^picotool-'
```

This writes `picotool-<ver>-r0.tar.gz` (run time) and `picotool-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add picotool
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/picotool-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/picotool-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_picotool`](../../tests/src/) links picotool the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-picotool`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-p`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-picotool
/usr/local/bin/qnx-port-tests/test_picotool
```

```
== picotool ==
  ok   ...
PASS picotool
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_picotool` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_picotool`](../../tests/src/) -- a program linked against picotool the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - uf2 convert: … bytes
   - UF2 magic numbers
   - address 0x10000000, 256 bytes
   - family RP2040
   - uf2 info names the family
   - seal (sign, hash) is built in
   - no crash without a board (exit …): …

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | picotool 2.3.1-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/aarch64le/picotool-2.3.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | picotool 2.3.1-r0 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/picotool-2.3.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | picotool 2.3.1-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/picotool-2.3.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | picotool 2.3.1-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/picotool-2.3.1-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **2.3.1**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add picotool=<version>`), sources in `ported/picotool/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates picotool`; port one with `scripts/port-update picotool`.

<details><summary>recipe.sh</summary>

```bash
# picotool: for Raspberry Pi microcontrollers (RP2040, RP2350): shows what a
# program file (UF2, ELF, BIN) holds, converts, signs, hashes and encrypts it,
# and, over USB, loads and verifies flash, reads it back, reboots a board and
# reads or writes its one-time-programmable memory.
VERSION=2.3.1
TARBALL=https://github.com/raspberrypi/picotool/archive/refs/tags/2.3.1.tar.gz
SHA256=07946d294ab5c474b610660c53c5d94216e4ab13555de075ed521f98afc4f44c
# Boards are found through libusb's QNX backend (io-usb-otg).
DEPS="libusb"
BUILDSYS=cmake
# Headers of the Pico SDK of the same version (BSD-3-Clause), and the Mbed TLS
# commit (3.6.6, Apache-2.0) that SDK names for its lib/mbedtls, which gives
# picotool signing and hashing. Both only for the build; nothing of the SDK
# runs on QNX.
SDK=2.3.1
SDK_SHA256=38d315b7091985134721cd3bb6a9656f0ef8462ec8dc7b62d5886bc7a9d275a2
MBEDTLS=0bebf8b8c7f07abe3571ded48a11aa907a1ffb20
MBEDTLS_SHA256=61ac65f6362f898677b2a4cf2a769b41e4aee0985cb45f046d3b719388e5be59
_pt_get() { # <url> <file name> <sha256> <directory>
  local f="$WS/dist/$2"; mkdir -p "$WS/dist" "$4"
  [ -f "$f" ] || curl -fsSL --retry 3 -o "$f" "$1" || { rm -f "$f"; return 1; }
  echo "$3  $f" | sha256sum -c --status || { echo "checksum mismatch: $f"; rm -f "$f"; return 1; }
  tar xf "$f" -C "$4" --strip-components=1
}
do_patch() {
  _pt_get "https://github.com/raspberrypi/pico-sdk/archive/refs/tags/$SDK.tar.gz" "pico-sdk-$SDK.tar.gz" "$SDK_SHA256" "$SRCROOT/pico-sdk" || return 1
  _pt_get "https://github.com/Mbed-TLS/mbedtls/archive/$MBEDTLS.tar.gz" "mbedtls-$MBEDTLS.tar.gz" "$MBEDTLS_SHA256" "$SRCROOT/pico-sdk/lib/mbedtls"
}
# USE_PRECOMPILED: the small programs picotool runs ON THE BOARD (encrypted
# boot loader, flash id, RAM permissions) are Raspberry Pi's Arm binaries from
# the picotool sources; building them needs an arm-none-eabi compiler.
CMAKE_ARGS_EXTRA=( -DPICO_SDK_PATH="$SRC_DIR/picotool/pico-sdk" -DUSE_PRECOMPILED=true )
do_install() {
  DESTDIR="$STAGE" cmake --install "$B"
  local l="$STAGE$PREFIX/share/licenses/picotool"
  install -Dm644 "$S/LICENSE.TXT" "$l/LICENSE.TXT"
  install -Dm644 "$S/clipp/LICENSE" "$l/LICENSE.clipp"
  install -Dm644 "$S/lib/nlohmann_json/LICENSE.MIT" "$l/LICENSE.nlohmann_json"
  install -Dm644 "$S/lib/oofatfs/LICENSE" "$l/LICENSE.oofatfs"
  install -Dm644 "$S/lib/littlefs/LICENSE.md" "$l/LICENSE.littlefs"
  install -Dm644 "$S/pico-sdk/LICENSE.TXT" "$l/LICENSE.pico-sdk"
  install -Dm644 "$S/pico-sdk/lib/mbedtls/LICENSE" "$l/LICENSE.mbedtls"
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
