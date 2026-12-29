# python3-smbus2 0.6.1

> smbus2: I2C and SMBus from Python (SMBus class), on QNX through the I2C devctl commands

**🟡 Runtime-standalone** — Needs other components **to build** (listed below), but what it installs runs on the target **on its own**.

| | |
|---|---|
| Upstream | https://files.pythonhosted.org/packages/87/37/b3f7b501502c4915ba3819d1dc277bf3f5fae4a9d067caa4f502aaddd889/smbus2-0.6.1.tar.gz |
| SHA-256 | `2b043372abf8f6029a632c3aab36b641c5d5872b1cbad599fc68e17ac4fd90a5` |
| Build system | custom (see recipe) |
| QNX patches | 1 |
| Build dependencies | [`python3`](../python3/) |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_python3_smbus2`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `python3-smbus2`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`python3-smbus2`](https://openqnx.github.io/oss/package/x86_64/python3-smbus2.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/python3-smbus2.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add python3-smbus2` (dependencies come along); one version: `apk add python3-smbus2=<version>` | `apk del python3-smbus2` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install python3-smbus2` (dependencies first) | `oss-get remove python3-smbus2` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-python3-smbus2 && /usr/local/bin/qnx-port-tests/test_python3_smbus2    # its on-target test, from tests-8.0.6-<arch>-p
apk del python3-smbus2 qnx-test-python3-smbus2
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/python3-smbus2.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/python3-smbus2.list
rm var/lib/manual/python3-smbus2.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild python3-smbus2` performs exactly the same steps (2–5) in one command.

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
URL=https://files.pythonhosted.org/packages/87/37/b3f7b501502c4915ba3819d1dc277bf3f5fae4a9d067caa4f502aaddd889/smbus2-0.6.1.tar.gz
mkdir -p dist src/python3-smbus2
curl -fL -o dist/$(basename $URL) $URL
echo "2b043372abf8f6029a632c3aab36b641c5d5872b1cbad599fc68e17ac4fd90a5  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/python3-smbus2 --strip-components=1
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/python3-smbus2 < ports/python3-smbus2/patches/0001-qnx-i2c-devctl-backend.patch
```

**[`0001-qnx-i2c-devctl-backend.patch`](patches/0001-qnx-i2c-devctl-backend.patch)** — QNX backend: the i2c-dev requests through the I2C devctl commands

> smbus2 talks to the Linux i2c-dev driver: ioctl(I2C_SLAVE), ioctl(I2C_SMBUS)
> and ioctl(I2C_RDWR) on /dev/i2c-N. QNX has no such ioctls. A QNX I2C driver
> is a resource manager (/dev/i2cN) that takes the devctl() commands of the
> public header <hw/i2c.h>, each of which carries the slave address and the
> data in one buffer.
>
> smbus2/_qnx_i2c.py provides an ioctl() for QNX that carries out the same
> requests with DCMD_I2C_SEND, DCMD_I2C_RECV and DCMD_I2C_SENDRECV (called
> with ctypes), so the SMBus class and its API stay as they are; on QNX
> smbus2.py imports it in place of fcntl.ioctl and opens /dev/i2cN for bus
> number N. The SMBus block read, the block process call and PEC cannot be
> expressed with these commands: they are left out of the functionality mask
> and raise OSError(ENOTSUP). Other systems are unchanged.

Touches: `smbus2/_qnx_i2c.py`, `smbus2/smbus2.py` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/python3-smbus2; B=build/$QNX_ARCH/python3-smbus2; mkdir -p $B
```

```bash
do_build() { qnx_py_wheel_pure; }
```

```bash
do_install() { qnx_py_install; }
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- smbus2: I2C and SMBus from Python -- the SMBus class (read_byte_data, write_word_data, read_i2c_block_data, i2c_rdwr with i2c_msg, ...), a drop-in replacement for the python-smbus module that sensor and display libraries are written against. Pure Python. On QNX it talks to the I2C resource managers (/dev/i2c1 for SMBus(1)) with the devctl() commands of <hw/i2c.h>, called through ctypes: patches/0001 adds that backend under the unchanged API. Not available there: the SMBus block read, the block process call and packet error checking (PEC). The process needs access to the device node.
- Python modules are imported, not linked: what they need is named here.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH python3-smbus2`.

### 5. What it installs

10 files under `/usr/local`.

The complete list is `stage/<arch>/.manifest/python3-smbus2` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa python3-smbus2
ls dists/8.0/*/ | grep '^python3-smbus2-'
```

This writes `python3-smbus2-<ver>-r0.tar.gz` (run time), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add python3-smbus2
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/python3-smbus2-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/python3-smbus2-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_python3_smbus2`](../../tests/src/) links python3-smbus2 the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-python3-smbus2`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-p`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-python3-smbus2
/usr/local/bin/qnx-port-tests/test_python3_smbus2
```

```
== python3-smbus2 ==
  ok   ...
PASS python3-smbus2
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_python3_smbus2` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_python3_smbus2`](../../tests/src/) -- a program linked against python3-smbus2 the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - smbus2 0.6.1
   - on QNX the SMBus class uses the devctl backend, bus 1 is /dev/i2c1
   - functionality: no PEC, no SMBus block read, no block process call
   - write_byte_data: DCMD_I2C_SEND of command and value to 7-bit address 0x50, with stop
   - read_byte_data: DCMD_I2C_SENDRECV (1 byte out, 1 in) returns 0xAB
   - write_word_data: command, low byte, high byte
   - read_word_data returns 0x1234
   - write_byte sets the register pointer, two read_byte calls return 0x34 then 0x12
   - write_byte is DCMD_I2C_SEND of one byte, read_byte DCMD_I2C_RECV of one byte
   - write_i2c_block_data: command then the 8 bytes
   - read_i2c_block_data returns the 8 bytes
   - a block of 32 bytes (the SMBus maximum) is written and read back
   - 33 bytes are refused before anything is sent
   - write_block_data: command, length 3, data
   - …: OSError(ENOTSUP), nothing sent
   - enable_pec is refused (PEC is not in the functionality mask)
   - process_call: command and word out, word in (0x1234 -> 0x2468), one DCMD_I2C_SENDRECV
   - write_quick: DCMD_I2C_SEND with no data bytes
   - i2c_rdwr(write, read): one DCMD_I2C_SENDRECV, the read message holds 1 2 3 4
   - i2c_rdwr(write): DCMD_I2C_SEND with stop
   - i2c_rdwr(read): DCMD_I2C_RECV returns de ad
   - address 0x150 goes out in the 10-bit address format
   - a device that does not answer: OSError(EIO) from the driver's error number
   - the slave address is remembered for the open descriptor
   - close() forgets it
   - ... and 3 more

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-smbus2 0.6.1-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/python3-smbus2-0.6.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-smbus2 0.6.1-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/python3-smbus2-0.6.1-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **0.6.1**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add python3-smbus2=<version>`), sources in `ported/python3-smbus2/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates python3-smbus2`; port one with `scripts/port-update python3-smbus2`.

<details><summary>recipe.sh</summary>

```bash
# smbus2: I2C and SMBus from Python -- the SMBus class (read_byte_data,
# write_word_data, read_i2c_block_data, i2c_rdwr with i2c_msg, ...), a
# drop-in replacement for the python-smbus module that sensor and display
# libraries are written against. Pure Python.
#
# On QNX it talks to the I2C resource managers (/dev/i2c1 for
# SMBus(1)) with the devctl() commands of <hw/i2c.h>, called through
# ctypes: patches/0001 adds that backend under the unchanged API. Not
# available there: the SMBus block read, the block process call and packet
# error checking (PEC). The process needs access to the device node.
VERSION=0.6.1
TARBALL=https://files.pythonhosted.org/packages/87/37/b3f7b501502c4915ba3819d1dc277bf3f5fae4a9d067caa4f502aaddd889/smbus2-0.6.1.tar.gz
SHA256=2b043372abf8f6029a632c3aab36b641c5d5872b1cbad599fc68e17ac4fd90a5
DEPS="python3"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_sdist; }
do_build() { qnx_py_wheel_pure; }
do_install() { qnx_py_install; }
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
