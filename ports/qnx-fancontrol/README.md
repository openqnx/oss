# qnx-fancontrol 1.0

> Temperature controlled cooling fan for QNX on the Raspberry Pi 5: a daemon that steps the fan speed with the SoC temperature and a command for status, manual speed and the temperature/speed table

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | see recipe.sh |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_qnx_fancontrol`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `qnx-fancontrol`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`qnx-fancontrol`](https://openqnx.github.io/oss/package/x86_64/qnx-fancontrol.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/qnx-fancontrol.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add qnx-fancontrol` (dependencies come along); one version: `apk add qnx-fancontrol=<version>` | `apk del qnx-fancontrol` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install qnx-fancontrol` (dependencies first) | `oss-get remove qnx-fancontrol` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-qnx-fancontrol && /usr/local/bin/qnx-port-tests/test_qnx_fancontrol    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del qnx-fancontrol qnx-test-qnx-fancontrol
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/qnx-fancontrol.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/qnx-fancontrol.list
rm var/lib/manual/qnx-fancontrol.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild qnx-fancontrol` performs exactly the same steps (2–5) in one command.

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

Fetched by the recipe's `do_fetch` hook:

```bash
do_fetch() { mkdir -p "$SRCROOT" && cp -a "$RECIPE_DIR/qnx-fancontrol/files/." "$SRCROOT/"; }
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/qnx-fancontrol; B=build/$QNX_ARCH/qnx-fancontrol; mkdir -p $B
```

```bash
do_build() {
  mkdir -p "$B" || return 1
  qfan_cc -o "$B/fancontrold" "$S/src/fancontrold.c" "$S/src/fancommon.c" || return 1
  qfan_cc -o "$B/qnx-fancontrol" "$S/src/qnx-fancontrol.c" "$S/src/fancommon.c" || return 1
}
```

```bash
do_install() {
  install -Dm755 "$B/fancontrold" "$STAGE$PREFIX/sbin/fancontrold" || return 1
  install -Dm755 "$B/qnx-fancontrol" "$STAGE$PREFIX/bin/qnx-fancontrol" || return 1
  install -Dm644 "$S/qnx-fancontrol.conf" "$STAGE$PREFIX/share/qnx-fancontrol/qnx-fancontrol.conf" || return 1
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- qnx-fancontrol: the cooling fan follows the temperature, as on Raspberry Pi OS. Written for this tree (files/src/, C). The Raspberry Pi 5 BSP's fan driver (fan-rpi5) gives /dev/fan, a number 0..255 that is read and written as text, and the BSP's start script sets one fixed speed. This component adds what is missing: fancontrold     a daemon: every interval it reads the temperature (qnx-sensors' sensorsd, /dev/sensors/soc) and writes the speed of the step that temperature belongs to. Steps are left with a hysteresis; when the temperature cannot be read the fan runs at the failsafe speed. Its state is /dev/fancontrol (read), commands are written there. qnx-fancontrol  the command: status (-j JSON), set SPEED, auto, table, check FILE, try TEMP... . Without fancontrold it reads and writes /dev/fan directly. share/qnx-fancontrol/qnx-fancontrol.conf the settings file with the built-in values (four steps: 50 C -> 75, 60 C -> 125, 67.5 C -> 175, 75 C -> 250, 5 C hysteresis); copy it to etc/ to change them. Only the driver's device file is used (plain open/read/write); nothing is built against the BSP. Where there is no fan device (any x86_64 machine, a VM) both programs say "no supported fan device" and exit 1. Start, after the BSP's fan driver and sensorsd:   sensorsd; fancontrold fancontrold needs root. It goes into the background only once its state file is attached and its timer is set, so its exit status tells whether it runs (0) or not (1, with the reason on stderr). Units: -i is milliseconds, the settings file's `interval` is seconds. At start a temperature that cannot be read means the failsafe speed at once; while it runs, only after three readings in a row have failed. fancontrold [-f] [-v] [-T] [-c file] [-F device] [-t file] [-i ms] [-p path] qnx-fancontrol [-j] [-c file] [-F device] [-t file] [-p path] [-T] [command]

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH qnx-fancontrol`.

### 5. What it installs

3 files under `/usr/local`, 2 programs.

```
/usr/local/bin/qnx-fancontrol
/usr/local/sbin/fancontrold
```

The complete list is `stage/<arch>/.manifest/qnx-fancontrol` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa qnx-fancontrol
ls dists/8.0/*/ | grep '^qnx-fancontrol-'
```

This writes `qnx-fancontrol-<ver>-r0.tar.gz` (run time), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add qnx-fancontrol
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/qnx-fancontrol-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/qnx-fancontrol-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_qnx_fancontrol`](../../tests/src/) links qnx-fancontrol the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-qnx-fancontrol`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-qnx-fancontrol
/usr/local/bin/qnx-port-tests/test_qnx_fancontrol
```

```
== qnx-fancontrol ==
  ok   ...
PASS qnx-fancontrol
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_qnx_fancontrol` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_qnx_fancontrol`](../../tests/src/) -- a program linked against qnx-fancontrol the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - qnx-fancontrol --help: commands, fancontrold, exit status
   - fancontrold --help: the state file, the settings, how to stop it
   - bad options, commands, speeds and temperatures: rc 2
   - fancontrold: the usage after a bad option goes to stderr, --help to stdout
   - table: the built-in settings (4 steps, 5 C hysteresis)
   - the shipped settings file is valid and equals the built-in settings
   - table without -c: rc 0 (…)
   - a settings file: paths, decimals, percentages (10% = 26, 50% = 128, 100% = 255), its steps replace the built-in ones
   - table's output is a settings file that gives the same table
   - refused: …
   - check of a missing file: rc 1
   - fancontrold refuses a bad settings file (rc 1)
   - try: up at 50/60/67.5/75 C, down only 5 C below (45.00 holds, 44.99 drops), several steps at once
   - try with a settings file: idle speed below the first step, its own hysteresis
   - hysteresis 0: the step is left right below its temperature
   - a fan device that is not there: \
   - an ordinary file is not taken for a fan without -T (rc 1, file untouched)
   - /dev/fan is there: status reads speed … ($(awk '…
   - status has the temperature: $(awk '…
   - this machine has no /dev/fan: status, -j and set say \
   - this machine has no /dev/fan: fancontrold says so and ends (rc 1)
   - status, direct: speed 200 (78%), 51.50 C
   - status -j, direct
   - no temperature file: temp_c null, still rc 0
   - set 100, 50%, 0, 100%: the device holds 100, 128, 0, 255
   - ... and 35 more

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | qnx-fancontrol 1.0-r0 | ✅ PASS | 2026-12-30 | [log](../../tests/logs/8.0.6/aarch64le/qnx-fancontrol-1.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | qnx-fancontrol 1.0-r0 | ✅ PASS | 2026-12-30 | [log](../../tests/logs/8.0.6/x86_64/qnx-fancontrol-1.0-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add qnx-fancontrol=<version>`), sources in `ported/qnx-fancontrol/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates qnx-fancontrol`; port one with `scripts/port-update qnx-fancontrol`.

<details><summary>recipe.sh</summary>

```bash
# qnx-fancontrol: the cooling fan follows the temperature, as on Raspberry Pi
# OS. Written for this tree (files/src/, C).
#
# The Raspberry Pi 5 BSP's fan driver (fan-rpi5) gives /dev/fan, a number
# 0..255 that is read and written as text, and the BSP's start script sets
# one fixed speed. This component adds what is missing:
#
#   fancontrold     a daemon: every interval it reads the temperature
#                   (qnx-sensors' sensorsd, /dev/sensors/soc) and writes the
#                   speed of the step that temperature belongs to. Steps are
#                   left with a hysteresis; when the temperature cannot be
#                   read the fan runs at the failsafe speed. Its state is
#                   /dev/fancontrol (read), commands are written there.
#   qnx-fancontrol  the command: status (-j JSON), set SPEED, auto, table,
#                   check FILE, try TEMP... . Without fancontrold it reads and
#                   writes /dev/fan directly.
#   share/qnx-fancontrol/qnx-fancontrol.conf
#                   the settings file with the built-in values (four steps:
#                   50 C -> 75, 60 C -> 125, 67.5 C -> 175, 75 C -> 250,
#                   5 C hysteresis); copy it to etc/ to change them.
#
# Only the driver's device file is used (plain open/read/write); nothing is
# built against the BSP. Where there is no fan device (any x86_64 machine, a
# VM) both programs say "no supported fan device" and exit 1.
#
# Start, after the BSP's fan driver and sensorsd:   sensorsd; fancontrold
# fancontrold needs root. It goes into the background only once its state
# file is attached and its timer is set, so its exit status tells whether it
# runs (0) or not (1, with the reason on stderr).
#
# Units: -i is milliseconds, the settings file's `interval` is seconds.
# At start a temperature that cannot be read means the failsafe speed at
# once; while it runs, only after three readings in a row have failed.
#
#   fancontrold [-f] [-v] [-T] [-c file] [-F device] [-t file] [-i ms] [-p path]
#   qnx-fancontrol [-j] [-c file] [-F device] [-t file] [-p path] [-T] [command]
VERSION=1.0
BUILDSYS=custom
RUNTIME_DEPS="qnx-sensors"
do_fetch() { mkdir -p "$SRCROOT" && cp -a "$RECIPE_DIR/qnx-fancontrol/files/." "$SRCROOT/"; }
qfan_cc() { "$QNX_HOST/usr/bin/qcc" -V"$QCC_TARGET" -D_QNX_SOURCE -O2 -Wall -I"$S/src" "$@"; }
do_build() {
  mkdir -p "$B" || return 1
  qfan_cc -o "$B/fancontrold" "$S/src/fancontrold.c" "$S/src/fancommon.c" || return 1
  qfan_cc -o "$B/qnx-fancontrol" "$S/src/qnx-fancontrol.c" "$S/src/fancommon.c" || return 1
}
do_install() {
  install -Dm755 "$B/fancontrold" "$STAGE$PREFIX/sbin/fancontrold" || return 1
  install -Dm755 "$B/qnx-fancontrol" "$STAGE$PREFIX/bin/qnx-fancontrol" || return 1
  install -Dm644 "$S/qnx-fancontrol.conf" "$STAGE$PREFIX/share/qnx-fancontrol/qnx-fancontrol.conf" || return 1
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
