# python3-pymodbus 3.17.0

> Modbus protocol stack for Python (TCP/TLS/UDP/serial clients and servers)

**🟡 Runtime-standalone** — Needs other components **to build** (listed below), but what it installs runs on the target **on its own**.

| | |
|---|---|
| Upstream | https://files.pythonhosted.org/packages/b6/aa/3bae44d65dfec9dd547ff31da6ae5f86867b717c6b0ebb49a5c71562bb67/pymodbus-3.17.0-py3-none-any.whl |
| SHA-256 | `92f26f6e7b3a1322b37e15c0a824e5a5d3eb193a146ca7314c354b3ac777e090` |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | [`python3`](../python3/) [`python3-pyserial`](../python3-pyserial/) |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_python3_pymodbus`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `python3-pymodbus`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`python3-pymodbus`](https://openqnx.github.io/oss/package/x86_64/python3-pymodbus.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/python3-pymodbus.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add python3-pymodbus` (dependencies come along); one version: `apk add python3-pymodbus=<version>` | `apk del python3-pymodbus` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install python3-pymodbus` (dependencies first) | `oss-get remove python3-pymodbus` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-python3-pymodbus && /usr/local/bin/qnx-port-tests/test_python3_pymodbus    # its on-target test, from tests-8.0.6-<arch>-p
apk del python3-pymodbus qnx-test-python3-pymodbus
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/python3-pymodbus.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/python3-pymodbus.list
rm var/lib/manual/python3-pymodbus.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild python3-pymodbus` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (16 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild python3 python3-pyserial
```

<details><summary>Full build chain (16)</summary>

[`bzip2`](../bzip2/) [`expat`](../expat/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libunistring`](../libunistring/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`python3`](../python3/) [`python3-pyserial`](../python3-pyserial/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
URL=https://files.pythonhosted.org/packages/b6/aa/3bae44d65dfec9dd547ff31da6ae5f86867b717c6b0ebb49a5c71562bb67/pymodbus-3.17.0-py3-none-any.whl
mkdir -p dist src/python3-pymodbus
curl -fL -o dist/$(basename $URL) $URL
echo "92f26f6e7b3a1322b37e15c0a824e5a5d3eb193a146ca7314c354b3ac777e090  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/python3-pymodbus --strip-components=1
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/python3-pymodbus; B=build/$QNX_ARCH/python3-pymodbus; mkdir -p $B
```

```bash
do_build() { :; }
```

```bash
do_install() { qnx_py_install_pure; }
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- pymodbus: Modbus for Python -- asynchronous and synchronous clients and servers for Modbus TCP, TLS, UDP and serial RTU/ASCII, the data store classes of a server, and the payload helpers. The C counterpart is ports/libmodbus. Pure Python: the published wheel is platform independent, so it is installed as released (see scripts/lib/pywheel.sh). The serial transports need pyserial (ports/python3-pyserial, the "serial" extra). The simulator's web interface needs aiohttp (the "simulator" extra), which this component does not depend on: its command, pymodbus.simulator, is not installed (python3 -m pymodbus.server.simulator.main starts it where aiohttp is installed).
- Python modules are imported, not linked: what they need is named here.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH python3-pymodbus`.

### 5. What it installs

71 files under `/usr/local`.

The complete list is `stage/<arch>/.manifest/python3-pymodbus` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa python3-pymodbus
ls dists/8.0/*/ | grep '^python3-pymodbus-'
```

This writes `python3-pymodbus-<ver>-r0.tar.gz` (run time), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add python3-pymodbus
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/python3-pymodbus-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/python3-pymodbus-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_python3_pymodbus`](../../tests/src/) links python3-pymodbus the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-python3-pymodbus`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-p`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-python3-pymodbus
/usr/local/bin/qnx-port-tests/test_python3_pymodbus
```

```
== python3-pymodbus ==
  ok   ...
PASS python3-pymodbus
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_python3_pymodbus` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_python3_pymodbus`](../../tests/src/) -- a program linked against python3-pymodbus the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - pymodbus 3.17.0
   - the client connects to the server on 127.0.0.1:…
   - read holding registers 0..4 (function 3) = 1000..1004
   - read input registers 10..12 (function 4) = 2010..2012
   - read discrete inputs 0..9 (function 2): on, off alternating
   - read coils 0..7 (function 1): all off
   - write one coil (5) and four coils (15); read back
   - write one register (6) and three registers (16); read back
   - mask write register (22): 0xBEEF and 0x00FF or 0x1200 = 0x12EF
   - read/write registers (23) in one request
   - an address outside the data block: exception response 0x83, code 2 (illegal data address)
   - the connection works after the exception response
   - FLOAT32 3.5 = registers 0x4060, 0x0000 and back
   - INT32 -123456789 through two registers on the server (0xF8A4, 0x32EB)
   - STRING \"QNX8\" = registers 0x514E, 0x5838
   - device identification (43/14): vendor, product code, revision
   - the synchronous client from another thread reads and writes (…)
   - and the asynchronous client sees its write
   - ten requests issued together are answered in order
   - the client closes
   - connecting to the stopped server fails
   - RTU frame of read holding registers (device 0x11, 0x006B, 3) with CRC 0x7687
   - the same request with the MBAP header of Modbus TCP
   - the RTU frame decodes to the same request
   - a frame with a wrong CRC is not accepted
   - ... and 1 more

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-pymodbus 3.17.0-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/python3-pymodbus-3.17.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-pymodbus 3.17.0-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/python3-pymodbus-3.17.0-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **3.17.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add python3-pymodbus=<version>`), sources in `ported/python3-pymodbus/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates python3-pymodbus`; port one with `scripts/port-update python3-pymodbus`.

<details><summary>recipe.sh</summary>

```bash
# pymodbus: Modbus for Python -- asynchronous and synchronous clients and
# servers for Modbus TCP, TLS, UDP and serial RTU/ASCII, the data store
# classes of a server, and the payload helpers. The C counterpart is
# ports/libmodbus. Pure Python: the published wheel is platform independent,
# so it is installed as released (see scripts/lib/pywheel.sh).
# The serial transports need pyserial (ports/python3-pyserial, the "serial"
# extra). The simulator's web interface needs aiohttp (the "simulator"
# extra), which this component does not depend on: its command,
# pymodbus.simulator, is not installed (python3 -m
# pymodbus.server.simulator.main starts it where aiohttp is installed).
VERSION=3.17.0
TARBALL=https://files.pythonhosted.org/packages/b6/aa/3bae44d65dfec9dd547ff31da6ae5f86867b717c6b0ebb49a5c71562bb67/pymodbus-3.17.0-py3-none-any.whl
SHA256=92f26f6e7b3a1322b37e15c0a824e5a5d3eb193a146ca7314c354b3ac777e090
DEPS="python3 python3-pyserial"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-pyserial"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
