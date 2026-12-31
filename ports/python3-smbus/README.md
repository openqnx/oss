# python3-smbus 4.4

> smbus module for Python: SMBus/I2C devices through libi2c (i2c-tools)

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://mirrors.edge.kernel.org/pub/software/utils/i2c-tools/i2c-tools-4.4.tar.xz |
| SHA-256 | `8b15f0a880ab87280c40cfd7235cfff28134bf14d5646c07518b1ff6642a2473` |
| Build system | custom (see recipe) |
| QNX patches | 1 |
| Build dependencies | [`python3`](../python3/) [`i2c-tools`](../i2c-tools/) |
| Run-time dependencies | [`i2c-tools`](../i2c-tools/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_python3_smbus`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `python3-smbus`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`python3-smbus`](https://openqnx.github.io/oss/package/x86_64/python3-smbus.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/python3-smbus.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add python3-smbus` (dependencies come along); one version: `apk add python3-smbus=<version>` | `apk del python3-smbus` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install python3-smbus` (dependencies first) | `oss-get remove python3-smbus` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-python3-smbus && /usr/local/bin/qnx-port-tests/test_python3_smbus    # its on-target test, from tests-8.0.6-<arch>-p
apk del python3-smbus qnx-test-python3-smbus
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/python3-smbus.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/python3-smbus.list
rm var/lib/manual/python3-smbus.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild python3-smbus` performs exactly the same steps (2–5) in one command.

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
./scripts/qnxbuild python3 i2c-tools
```

<details><summary>Full build chain (16)</summary>

[`bzip2`](../bzip2/) [`expat`](../expat/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`i2c-tools`](../i2c-tools/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libunistring`](../libunistring/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`python3`](../python3/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
URL=https://mirrors.edge.kernel.org/pub/software/utils/i2c-tools/i2c-tools-4.4.tar.xz
mkdir -p dist src/python3-smbus
curl -fL -o dist/$(basename $URL) $URL
echo "8b15f0a880ab87280c40cfd7235cfff28134bf14d5646c07518b1ff6642a2473  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/python3-smbus --strip-components=1
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/python3-smbus < ports/python3-smbus/patches/0001-qnx-libi2c-backend.patch
```

**[`0001-qnx-libi2c-backend.patch`](patches/0001-qnx-libi2c-backend.patch)** — QNX: the smbus module on the QNX I2C drivers

> The module opens /dev/i2c-N and uses the i2c-dev ioctls of Linux with the
> definitions of <linux/i2c.h> and <linux/i2c-dev.h>. On QNX the I2C drivers
> register /dev/i2cN and are driven with devctl() commands; libi2c (i2c-tools)
> carries the i2c-dev requests out with them through i2c_qnx_ioctl(), declared
> in <i2c/qnx-i2c-dev.h> together with the names of the interface. On QNX the
> module includes that header, calls i2c_qnx_ioctl() where it calls ioctl(),
> opens /dev/i2cN for bus N, and has the library forget the address of the
> file descriptor before it is closed (the next open may get the same
> number). The SMBus class and its methods are unchanged.

Touches: `py-smbus/smbusmodule.c` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/python3-smbus; B=build/$QNX_ARCH/python3-smbus; mkdir -p $B
```

```bash
do_configure() { qnx_py_venv "setuptools>=77"; }
```

```bash
do_build() {
  # Only py-smbus is built, from a copy in the build tree (the source tree is
  # shared by both architectures). Its setup.py names ../include and ../lib
  # of the i2c-tools source: they do not exist next to the copy, so the
  # header and the library of the staged i2c-tools are the ones used.
  rm -rf "$B/src" && mkdir -p "$B/src" && cp -a "$S/py-smbus/." "$B/src/" || return 1
  S="$B/src" CFLAGS="-O2 -Wall -D_QNX_SOURCE -I$STAGE$PREFIX/include/python$QNX_PYV -I$STAGE$PREFIX/include $QNX_PREFIX_MAP_FLAGS" \
  LDFLAGS="-L$STAGE$PREFIX/lib" qnx_py_wheel
}
```

```bash
do_install() { qnx_py_install; }
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- python3-smbus: the "smbus" Python module of i2c-tools (py-smbus) -- the SMBus class (read_byte_data, write_word_data, read_i2c_block_data, ...) that scripts for sensors and displays import ("import smbus; bus = smbus.SMBus(1)"). A C extension on libi2c. On QNX SMBus(N) opens /dev/i2cN and the transfers go through the QNX layer of libi2c (i2c-tools) to the I2C driver: patch 0001. Not available there: write_quick, read_block_data, block_process_call and PEC (they raise IOError). The process needs access to the device file (root). python3-smbus2 is a different, pure-Python implementation of the same interface ("import smbus2").
- libi2c.so.0 and <i2c/smbus.h> come from i2c-tools.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH python3-smbus`.

### 5. What it installs

5 files under `/usr/local`.

The complete list is `stage/<arch>/.manifest/python3-smbus` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa python3-smbus
ls dists/8.0/*/ | grep '^python3-smbus-'
```

This writes `python3-smbus-<ver>-r0.tar.gz` (run time), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add python3-smbus
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/python3-smbus-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/python3-smbus-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_python3_smbus`](../../tests/src/) links python3-smbus the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-python3-smbus`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-p`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-python3-smbus
/usr/local/bin/qnx-port-tests/test_python3_smbus
```

```
== python3-smbus ==
  ok   ...
PASS python3-smbus
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_python3_smbus` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_python3_smbus`](../../tests/src/) -- a program linked against python3-smbus the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - smbus is a compiled extension module
   - SMBus has its 15 methods
   - a new SMBus object: pec is False
   - not open: read_byte_data raises IOError (…)
   - not open: write_byte_data raises IOError
   - close() of an object that is not open
   - SMBus(89): no such bus, IOError(ENOENT) (…)
   - open(89): IOError(ENOENT)
   - abc
   - a block of 33 values is refused
   - SMBus(…) opens /dev/i2c… (a link to /dev/null)
   - a file that is not an I2C driver: read_byte_data raises IOError (…)
   - write_quick: IOError(ENOTSUP), the QNX drivers have no quick command
   - read_block_data: IOError(ENOTSUP)
   - pec = True: IOError(ENOTSUP), pec stays False
   - after close(): a transfer raises IOError

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-smbus 4.4-r0 | ✅ PASS | 2026-12-30 | [log](../../tests/logs/8.0.6/aarch64le/python3-smbus-4.4-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-smbus 4.4-r0 | ✅ PASS | 2026-12-30 | [log](../../tests/logs/8.0.6/x86_64/python3-smbus-4.4-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **4.4**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add python3-smbus=<version>`), sources in `ported/python3-smbus/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates python3-smbus`; port one with `scripts/port-update python3-smbus`.

<details><summary>recipe.sh</summary>

```bash
# python3-smbus: the "smbus" Python module of i2c-tools (py-smbus) -- the
# SMBus class (read_byte_data, write_word_data, read_i2c_block_data, ...)
# that scripts for sensors and displays import ("import smbus;
# bus = smbus.SMBus(1)"). A C extension on libi2c.
#
# On QNX SMBus(N) opens /dev/i2cN and the transfers go through the QNX layer
# of libi2c (i2c-tools) to the I2C driver: patch 0001. Not available there:
# write_quick, read_block_data, block_process_call and PEC (they raise
# IOError). The process needs access to the device file (root).
# python3-smbus2 is a different, pure-Python implementation of the same
# interface ("import smbus2").
VERSION=4.4
TARBALL=https://mirrors.edge.kernel.org/pub/software/utils/i2c-tools/i2c-tools-4.4.tar.xz
SHA256=8b15f0a880ab87280c40cfd7235cfff28134bf14d5646c07518b1ff6642a2473
# libi2c.so.0 and <i2c/smbus.h> come from i2c-tools.
DEPS="python3 i2c-tools"
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_configure() { qnx_py_venv "setuptools>=77"; }
do_build() {
  # Only py-smbus is built, from a copy in the build tree (the source tree is
  # shared by both architectures). Its setup.py names ../include and ../lib
  # of the i2c-tools source: they do not exist next to the copy, so the
  # header and the library of the staged i2c-tools are the ones used.
  rm -rf "$B/src" && mkdir -p "$B/src" && cp -a "$S/py-smbus/." "$B/src/" || return 1
  S="$B/src" CFLAGS="-O2 -Wall -D_QNX_SOURCE -I$STAGE$PREFIX/include/python$QNX_PYV -I$STAGE$PREFIX/include $QNX_PREFIX_MAP_FLAGS" \
  LDFLAGS="-L$STAGE$PREFIX/lib" qnx_py_wheel
}
do_install() { qnx_py_install; }
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
