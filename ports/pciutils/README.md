# pciutils 3.15.0

> lspci: lists the PCI devices with their names, registers and capabilities

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://mirrors.edge.kernel.org/pub/software/utils/pciutils/pciutils-3.15.0.tar.xz |
| SHA-256 | `c02940f430841ecf158d5d9a50007afc4d5353c8678a2455003ca0b2c4e9f5ff` |
| Build system | custom (see recipe) |
| QNX patches | 1 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_pciutils`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `pciutils` (programs, shared libraries, run-time data) and `pciutils-dev` (headers, pkg-config/CMake files, static libraries; needs `pciutils`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`pciutils`](https://openqnx.github.io/oss/package/x86_64/pciutils.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/pciutils.html)) · [`pciutils-dev`](https://openqnx.github.io/oss/package/x86_64/pciutils-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/pciutils-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add pciutils` (dependencies come along); one version: `apk add pciutils=<version>` | `apk del pciutils` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install pciutils` (dependencies first) | `oss-get remove pciutils` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`pciutils-dev` the same way, by its own name (`apk add pciutils-dev`, `oss-get install pciutils-dev`, by hand with its own file and list `pciutils-dev.list`); remove it before `pciutils`, which it needs.

```sh
# on the QNX target, as root
apk add pciutils pciutils-dev
apk add qnx-test-pciutils && /usr/local/bin/qnx-port-tests/test_pciutils    # its on-target test, from tests-8.0.6-<arch>-p
apk del pciutils pciutils-dev qnx-test-pciutils
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/pciutils.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/pciutils.list
rm var/lib/manual/pciutils.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild pciutils` performs exactly the same steps (2–5) in one command.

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
URL=https://mirrors.edge.kernel.org/pub/software/utils/pciutils/pciutils-3.15.0.tar.xz
mkdir -p dist src/pciutils
curl -fL -o dist/$(basename $URL) $URL
echo "c02940f430841ecf158d5d9a50007afc4d5353c8678a2455003ca0b2c4e9f5ff  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/pciutils --strip-components=1
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/pciutils < ports/pciutils/patches/0001-qnx-pci-server.patch
```

**[`0001-qnx-pci-server.patch`](patches/0001-qnx-pci-server.patch)** — Read the PCI devices through the QNX PCI server.

> The PCI Library has no access method for QNX: configure stops with "your OS is
> not supported". The new method "qnx-pci" uses the client library of the
> system's PCI server (<pci/pci.h>, libpci.so): pci_device_find() lists the
> devices and pci_device_cfg_rd8/16/32() read their configuration space.
>
> - Read only. Writes fail; lspci never writes.
> - The calls are in a file of their own (qnx-cfg.c), since <pci/pci.h> and the
>   library's pci.h both define PCI_FUNC, PCI_SLOT and PCI_LIB_VERSION.
> - The method refuses to start when the raw header does not match what the
>   server says about the device, rather than printing wrong registers.
> - BAR sizes are not shown: the configuration space holds only the addresses.

Touches: `lib/Makefile`, `lib/configure`, `lib/init.c`, `lib/internal.h`, `lib/pci.h`, `lib/qnx-cfg.c` …

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/pciutils; B=build/$QNX_ARCH/pciutils; mkdir -p $B
```

```bash
do_build() {
  rm -rf "$B" && cp -a "$S" "$B" && cd "$B" && \
  make HOST="$QNX_CPU-qnx" CC="$QNX_HOST/usr/bin/qcc -V$QCC_TARGET" \
    AR="$QNX_HOST/usr/bin/$QNX_TRIPLE-ar" RANLIB="$QNX_HOST/usr/bin/$QNX_TRIPLE-ranlib" \
    CFLAGS="-D_QNX_SOURCE -O2 -Wall -Wno-parentheses $QNX_PREFIX_MAP_FLAGS" \
    PREFIX="$PREFIX" IDSDIR="$PREFIX/share/hwdata" SHARED=no ZLIB=no DNS=no \
    lspci lspci.8 pci.ids.5
}
```

```bash
do_install() {
  install -Dm755 "$B/lspci" "$STAGE$PREFIX/bin/lspci" && \
  install -Dm644 "$B/lspci.8" "$STAGE$PREFIX/share/man/man8/lspci.8" && \
  install -Dm644 "$B/pci.ids.5" "$STAGE$PREFIX/share/man/man5/pci.ids.5"
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- pciutils: lspci lists the PCI devices with their names, registers and capabilities ("lspci", "lspci -nn", "lspci -vv", "lspci -t"). It reads the configuration space through the QNX PCI server, so it needs root.
- The names of vendors and devices are read from hwdata's pci.ids.
- Only lspci is installed. setpci and pcilmr write to the devices, and update-pciids would replace the file that belongs to hwdata. The PCI Library stays inside lspci: the system has a different library of the same name.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH pciutils`.

### 5. What it installs

3 files under `/usr/local`, 1 programs.

```
/usr/local/bin/lspci
```

The complete list is `stage/<arch>/.manifest/pciutils` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa pciutils
ls dists/8.0/*/ | grep '^pciutils-'
```

This writes `pciutils-<ver>-r0.tar.gz` (run time) and `pciutils-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add pciutils
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/pciutils-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/pciutils-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_pciutils`](../../tests/src/) links pciutils the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-pciutils`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-p`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-pciutils
/usr/local/bin/qnx-port-tests/test_pciutils
```

```
== pciutils ==
  ok   ...
PASS pciutils
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_pciutils` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_pciutils`](../../tests/src/) -- a program linked against pciutils the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - version
   - access method qnx-pci
   - … devices
   - as many as pci-tool lists
   - vendor and device of every line = its registers
   - names from pci.ids
   - -vv decodes the command register
   - -t draws the tree
   - capabilities are read

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | pciutils 3.15.0-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/pciutils-3.15.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | pciutils 3.15.0-r1 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/pciutils-3.15.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | pciutils 3.15.0-r2 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/pciutils-3.15.0-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | pciutils 3.15.0-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/pciutils-3.15.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | pciutils 3.15.0-r1 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/pciutils-3.15.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | pciutils 3.15.0-r2 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/pciutils-3.15.0-r2.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **3.15.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add pciutils=<version>`), sources in `ported/pciutils/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates pciutils`; port one with `scripts/port-update pciutils`.

<details><summary>recipe.sh</summary>

```bash
# pciutils: lspci lists the PCI devices with their names, registers and
# capabilities ("lspci", "lspci -nn", "lspci -vv", "lspci -t"). It reads the
# configuration space through the QNX PCI server, so it needs root.
VERSION=3.15.0
TARBALL=https://mirrors.edge.kernel.org/pub/software/utils/pciutils/pciutils-3.15.0.tar.xz
SHA256=c02940f430841ecf158d5d9a50007afc4d5353c8678a2455003ca0b2c4e9f5ff
BUILDSYS=custom
# The names of vendors and devices are read from hwdata's pci.ids.
RUNTIME_DEPS="hwdata"
# Only lspci is installed. setpci and pcilmr write to the devices, and
# update-pciids would replace the file that belongs to hwdata. The PCI Library
# stays inside lspci: the system has a different library of the same name.
do_build() {
  rm -rf "$B" && cp -a "$S" "$B" && cd "$B" && \
  make HOST="$QNX_CPU-qnx" CC="$QNX_HOST/usr/bin/qcc -V$QCC_TARGET" \
    AR="$QNX_HOST/usr/bin/$QNX_TRIPLE-ar" RANLIB="$QNX_HOST/usr/bin/$QNX_TRIPLE-ranlib" \
    CFLAGS="-D_QNX_SOURCE -O2 -Wall -Wno-parentheses $QNX_PREFIX_MAP_FLAGS" \
    PREFIX="$PREFIX" IDSDIR="$PREFIX/share/hwdata" SHARED=no ZLIB=no DNS=no \
    lspci lspci.8 pci.ids.5
}
do_install() {
  install -Dm755 "$B/lspci" "$STAGE$PREFIX/bin/lspci" && \
  install -Dm644 "$B/lspci.8" "$STAGE$PREFIX/share/man/man8/lspci.8" && \
  install -Dm644 "$B/pci.ids.5" "$STAGE$PREFIX/share/man/man5/pci.ids.5"
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
