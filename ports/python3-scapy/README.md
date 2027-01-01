# python3-scapy 2.8.0

> Interactive packet manipulation program and library for Python

**🟡 Runtime-standalone** — Needs other components **to build** (listed below), but what it installs runs on the target **on its own**.

| | |
|---|---|
| Upstream | https://files.pythonhosted.org/packages/80/06/f7e09b3240196326fb343d6bd931cafedd26ae1dfdbd7cd0183cae3029d3/scapy-2.8.0.tar.gz |
| SHA-256 | `0eacd1f940d115611c1b8a4696f315b4b80caf2951e546893a3d0cd7f6bfd6fd` |
| Build system | custom (see recipe) |
| QNX patches | 2 |
| Build dependencies | [`python3`](../python3/) |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_python3_canapps`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `python3-scapy`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`python3-scapy`](https://openqnx.github.io/oss/package/x86_64/python3-scapy.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/python3-scapy.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add python3-scapy` (dependencies come along); one version: `apk add python3-scapy=<version>` | `apk del python3-scapy` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install python3-scapy` (dependencies first) | `oss-get remove python3-scapy` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-python3-canapps && /usr/local/bin/qnx-port-tests/test_python3_canapps    # its on-target test, from tests-8.0.6-<arch>-p
apk del python3-scapy qnx-test-python3-canapps
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/python3-scapy.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/python3-scapy.list
rm var/lib/manual/python3-scapy.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild python3-scapy` performs exactly the same steps (2–5) in one command.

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
./scripts/qnxbuild python3
```

<details><summary>Full build chain (15)</summary>

[`bzip2`](../bzip2/) [`expat`](../expat/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libunistring`](../libunistring/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`python3`](../python3/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
URL=https://files.pythonhosted.org/packages/80/06/f7e09b3240196326fb343d6bd931cafedd26ae1dfdbd7cd0183cae3029d3/scapy-2.8.0.tar.gz
mkdir -p dist src/python3-scapy
curl -fL -o dist/$(basename $URL) $URL
echo "0eacd1f940d115611c1b8a4696f315b4b80caf2951e546893a3d0cd7f6bfd6fd  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/python3-scapy --strip-components=1
```

### 3. Apply the QNX patches

2 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/python3-scapy < ports/python3-scapy/patches/0001-qnx-bpf.patch
patch -p1 -d src/python3-scapy < ports/python3-scapy/patches/0002-qnx-locale.patch
```

**[`0001-qnx-bpf.patch`](patches/0001-qnx-bpf.patch)** — QNX support: io-sock is the FreeBSD network stack, so QNX takes scapy's FreeBSD/BPF path (PF_ROUTE, /dev/bpf). Differences handled here: /dev/bpf is a cloning device (no /dev/bpfN); QNX's _IO() has no direction bits (BIOCPROMISC, BIOCFLUSH); a new BPF descriptor sees no packet until BIOCSETF was issued twice; ctypes.util.find_library() finds nothing, so libpcap is loaded by soname.

Touches: `scapy/arch/bpf/consts.py`, `scapy/arch/bpf/core.py`, `scapy/arch/bpf/supersocket.py`, `scapy/consts.py`, `scapy/libs/winpcapy.py` · Upstream status: QNX-specific

**[`0002-qnx-locale.patch`](patches/0002-qnx-locale.patch)** — QNX's setlocale() names the default locale "C;ctype:POSIX"; locale.getlocale() raises ValueError on it and every pcap_open_live() (sniffing with a filter) failed while decoding libpcap's empty error text. Fall back to UTF-8.

Touches: `scapy/utils.py` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/python3-scapy; B=build/$QNX_ARCH/python3-scapy; mkdir -p $B
```

```bash
do_build() { qnx_py_wheel_pure; }
```

```bash
do_install() { qnx_py_install && qnx_py_scripts "$B"/wheel/*.whl; }
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- scapy: builds, dissects, reads and writes network packets; here for its CAN layers (scapy.layers.can: CAN frames, candump and pcap files, DBC-like signals; scapy.contrib.isotp, automotive UDS/OBD/GMLAN layers) and for live capture and injection on io-sock interfaces through /dev/bpf. Pure Python, built from the sdist because of the QNX patch; capture filters are compiled by libpcap (loaded with ctypes).
- Python modules are imported, not linked: what they need is named here.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH python3-scapy`.

### 5. What it installs

407 files under `/usr/local`, 1 programs.

```
/usr/local/bin/scapy
```

The complete list is `stage/<arch>/.manifest/python3-scapy` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa python3-scapy
ls dists/8.0/*/ | grep '^python3-scapy-'
```

This writes `python3-scapy-<ver>-r0.tar.gz` (run time), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add python3-scapy
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/python3-scapy-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/python3-scapy-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_python3_canapps`](../../tests/src/) links python3-scapy the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-python3-canapps`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-p`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-python3-canapps
/usr/local/bin/qnx-port-tests/test_python3_canapps
```

```
== python3-scapy ==
  ok   ...
PASS python3-scapy
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_python3_canapps` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_python3_canapps`](../../tests/src/) -- a program linked against python3-scapy the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - pint: 100 km/h is 62.137 mph
   - pint: 3 m + 4 cm is 3040.0 millimeter
   - pint: metre to second raises DimensionalityError
   - pint: 25 degC is 298.15 K
   - pint-convert 100 kph mph prints 62.137...: …
   - obd: no free pseudo terminal
   - obd: connection on … reaches …
   - obd: protocol 6, ISO 15765-4 (CAN 11/500)
   - SPEED
   - obd: RPM 2E E0 is 3000 rpm
   - obd: SPEED 0x64 is 100 km/h, 62.137 mph
   - obd: COOLANT_TEMP 0x7B is 83 degC
   - obd: adapter voltage 12.5 V
   - obd: an unsupported PID gives a null response
   - ATE0
   - scapy: CAN 123#010203 builds and dissects
   - scapy: extended frame 18FECA80 (flag bit 31)
   - scapy: CAN FD frame with 12 bytes and BRS
   - scapy: rdcandump reads two frames with their time stamps
   - scapy: the frames cross a pcap file (LINKTYPE_CAN_SOCKETCAN)
   - scapy: UDS ReadDataByIdentifier builds 22 F1 90; 62 F1 90 dissects as its positive response
   - scapy: a 15-byte ISO-TP message fragments into FF 10 0F and two CFs
   - scapy: CANSocket (python-can, qnx-socketcan) sends and receives 123#010203
   - scapy: ISOTPSoftSocket pair: UDS request 22 F1 90, segmented 20-byte response
   - scapy: interfaces …, 127.0.0.1 is routed to lo0
   - ... and 2 more

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | python3-flexcache 0.3-r0 | ✅ PASS | 2026-11-12 | [log](../../tests/logs/aarch64le/python3-flexcache-0.3-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | python3-flexparser 0.4-r0 | ✅ PASS | 2026-11-12 | [log](../../tests/logs/aarch64le/python3-flexparser-0.4-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | python3-obd 0.7.3-r0 | ✅ PASS | 2026-11-12 | [log](../../tests/logs/aarch64le/python3-obd-0.7.3-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | python3-pint 0.24.4-r0 | ✅ PASS | 2026-11-12 | [log](../../tests/logs/aarch64le/python3-pint-0.24.4-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | python3-scapy 2.8.0-r0 | ❌ FAIL | 2026-11-12 | [log](../../tests/logs/aarch64le/python3-scapy-2.8.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | python3-scapy 2.8.0-r1 | ✅ PASS | 2026-11-12 | [log](../../tests/logs/aarch64le/python3-scapy-2.8.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-pint 0.24.4-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/aarch64le/python3-pint-0.24.4-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-flexcache 0.3-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/python3-flexcache-0.3-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-flexparser 0.4-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/python3-flexparser-0.4-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-obd 0.7.3-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/python3-obd-0.7.3-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-pint 0.26.2-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/python3-pint-0.26.2-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-scapy 2.8.0-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/python3-scapy-2.8.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-flexcache 0.3-r1 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/python3-flexcache-0.3-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-flexparser 0.4-r1 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/python3-flexparser-0.4-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-obd 0.7.3-r1 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/python3-obd-0.7.3-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-pint 0.26.2-r1 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/python3-pint-0.26.2-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-scapy 2.8.0-r1 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/python3-scapy-2.8.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-obd 0.7.3-r2 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/python3-obd-0.7.3-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-scapy 2.8.0-r2 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/python3-scapy-2.8.0-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | python3-flexcache 0.3-r0 | ✅ PASS | 2026-11-12 | [log](../../tests/logs/x86_64/python3-flexcache-0.3-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | python3-flexparser 0.4-r0 | ✅ PASS | 2026-11-12 | [log](../../tests/logs/x86_64/python3-flexparser-0.4-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | python3-obd 0.7.3-r0 | ✅ PASS | 2026-11-12 | [log](../../tests/logs/x86_64/python3-obd-0.7.3-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | python3-pint 0.24.4-r0 | ✅ PASS | 2026-11-12 | [log](../../tests/logs/x86_64/python3-pint-0.24.4-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | python3-scapy 2.8.0-r0 | ❌ FAIL | 2026-11-12 | [log](../../tests/logs/x86_64/python3-scapy-2.8.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | python3-scapy 2.8.0-r1 | ✅ PASS | 2026-11-12 | [log](../../tests/logs/x86_64/python3-scapy-2.8.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-pint 0.24.4-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/x86_64/python3-pint-0.24.4-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-flexcache 0.3-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/python3-flexcache-0.3-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-flexparser 0.4-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/python3-flexparser-0.4-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-obd 0.7.3-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/python3-obd-0.7.3-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-pint 0.26.2-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/python3-pint-0.26.2-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-scapy 2.8.0-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/python3-scapy-2.8.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-flexcache 0.3-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/python3-flexcache-0.3-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-flexparser 0.4-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/python3-flexparser-0.4-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-obd 0.7.3-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/python3-obd-0.7.3-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-pint 0.26.2-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/python3-pint-0.26.2-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-scapy 2.8.0-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/python3-scapy-2.8.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-obd 0.7.3-r2 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/python3-obd-0.7.3-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-scapy 2.8.0-r2 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/python3-scapy-2.8.0-r2.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **2.8.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add python3-scapy=<version>`), sources in `ported/python3-scapy/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates python3-scapy`; port one with `scripts/port-update python3-scapy`.

<details><summary>recipe.sh</summary>

```bash
# scapy: builds, dissects, reads and writes network packets; here for its CAN
# layers (scapy.layers.can: CAN frames, candump and pcap files, DBC-like
# signals; scapy.contrib.isotp, automotive UDS/OBD/GMLAN layers) and for live
# capture and injection on io-sock interfaces through /dev/bpf. Pure Python,
# built from the sdist because of the QNX patch; capture filters are compiled
# by libpcap (loaded with ctypes).
VERSION=2.8.0
TARBALL=https://files.pythonhosted.org/packages/80/06/f7e09b3240196326fb343d6bd931cafedd26ae1dfdbd7cd0183cae3029d3/scapy-2.8.0.tar.gz
SHA256=0eacd1f940d115611c1b8a4696f315b4b80caf2951e546893a3d0cd7f6bfd6fd
DEPS="python3"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 libpcap"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_sdist; }
do_build() { qnx_py_wheel_pure; }
do_install() { qnx_py_install && qnx_py_scripts "$B"/wheel/*.whl; }
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
