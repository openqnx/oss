# libpcap 1.11.1

> Portable network traffic capture library

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://www.tcpdump.org/release/libpcap-1.11.1.tar.gz |
| SHA-256 | `7985b1d20ff82c1e384115038046e0b15034648c6f45c92e08601d4ee1b369ed` |
| Build system | GNU Autotools |
| QNX patches | 1 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_libpcap`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `libpcap` (programs, shared libraries, run-time data) and `libpcap-dev` (headers, pkg-config/CMake files, static libraries; needs `libpcap`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`libpcap`](https://openqnx.github.io/oss/package/x86_64/libpcap.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libpcap.html)) · [`libpcap-dev`](https://openqnx.github.io/oss/package/x86_64/libpcap-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libpcap-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add libpcap` (dependencies come along); one version: `apk add libpcap=<version>` | `apk del libpcap` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install libpcap` (dependencies first) | `oss-get remove libpcap` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`libpcap-dev` the same way, by its own name (`apk add libpcap-dev`, `oss-get install libpcap-dev`, by hand with its own file and list `libpcap-dev.list`); remove it before `libpcap`, which it needs.

```sh
# on the QNX target, as root
apk add libpcap libpcap-dev
apk add qnx-test-libpcap && /usr/local/bin/qnx-port-tests/test_libpcap    # its on-target test, from tests-8.0.6-<arch>-l
apk del libpcap libpcap-dev qnx-test-libpcap
```

By hand (B-2), from the release `packages-8.0.6-<arch>-l`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-l/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/libpcap.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/libpcap.list
rm var/lib/manual/libpcap.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild libpcap` performs exactly the same steps (2–5) in one command.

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
URL=https://www.tcpdump.org/release/libpcap-1.11.1.tar.gz
mkdir -p dist src/libpcap
curl -fL -o dist/$(basename $URL) $URL
echo "7985b1d20ff82c1e384115038046e0b15034648c6f45c92e08601d4ee1b369ed  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/libpcap --strip-components=1
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/libpcap < ports/libpcap/patches/0001-qnx-shared-library.patch
```

**[`0001-qnx-shared-library.patch`](patches/0001-qnx-shared-library.patch)** — Build libpcap.so on QNX: configure only knows how to build a shared library on the systems it lists, so QNX got the static archive alone. QNX uses GCC and GNU ld conventions (-shared, -fpic, -Wl,-soname), same as Linux and the BSDs. ctypes users (scapy) need the shared object.

Touches: `configure` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

```bash
mkdir -p build/$QNX_ARCH/libpcap && cd build/$QNX_ARCH/libpcap
CC="qcc -V$QCC_TARGET -D_QNX_SOURCE" CXX="q++ -V${QCC_TARGET}_cxx -D_QNX_SOURCE" \
CPP="$QNX_HOST/usr/bin/$QNX_TRIPLE-gcc -E" \
CPPFLAGS="-D_QNX_SOURCE -I$STAGE/usr/local/include -I$QNX_TARGET/usr/include" \
CFLAGS="$CPPFLAGS" CXXFLAGS="$CPPFLAGS" \
LDFLAGS="-L$STAGE/usr/local/lib -Wl,-rpath-link,$STAGE/usr/local/lib \
         -lsocket -lm -leventfd -lepoll -lsignalfd -ltimerfd -lfsnotify" \
$OLDPWD/src/libpcap/configure --host=$QNX_TRIPLE --prefix=/usr/local \
    --enable-shared \
    --with-pcap=bpf \
    --disable-dbus \
    --disable-rdma \
    --without-libnl
make -j$(nproc)
make DESTDIR=$STAGE install
cd -
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- QNX has no SocketCAN/netlink; the BPF-based capture path is the right one.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH libpcap`.

### 5. What it installs

104 files under `/usr/local`: 3 shared-library entries, 1 programs, 18 headers.

```
/usr/local/lib/libpcap.so
/usr/local/lib/libpcap.so.1
/usr/local/lib/libpcap.so.1.11.1
/usr/local/bin/pcap-config
```

The complete list is `stage/<arch>/.manifest/libpcap` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa libpcap
ls dists/8.0/*/ | grep '^libpcap-'
```

This writes `libpcap-<ver>-r0.tar.gz` (run time) and `libpcap-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add libpcap
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/libpcap-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/libpcap-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_libpcap`](../../tests/src/) links libpcap the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-libpcap`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-l`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-libpcap
/usr/local/bin/qnx-port-tests/test_libpcap
```

```
== libpcap ==
  ok   ...
PASS libpcap
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_libpcap` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_libpcap`](../../tests/src/) -- a program linked against libpcap the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - pcap_lib_version
   - pcap_findalldevs succeeds

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64 virt (mkqnximage image + SDP runtime libraries) | bundle | – | ✅ PASS | 2026-10-30 | – |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | libpcap 1.10.5-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/libpcap-1.10.5-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | libpcap 1.10.5-r1 | ✅ PASS | 2026-11-12 | [log](../../tests/logs/aarch64le/libpcap-1.10.5-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libpcap 1.10.5-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/aarch64le/libpcap-1.10.5-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libpcap 1.11.0-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/aarch64le/libpcap-1.11.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libpcap 1.11.0-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/aarch64le/libpcap-1.11.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libpcap 1.11.1-r0 | ✅ PASS | 2026-11-29 | [log](../../tests/logs/8.0.6/aarch64le/libpcap-1.11.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libpcap 1.11.1-r1 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/libpcap-1.11.1-r1.log) |
| x86_64 | QEMU x86_64 (mkqnximage image + SDP runtime libraries) | bundle | – | ✅ PASS | 2026-10-30 | – |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | libpcap 1.10.5-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/libpcap-1.10.5-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | libpcap 1.10.5-r1 | ✅ PASS | 2026-11-12 | [log](../../tests/logs/x86_64/libpcap-1.10.5-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libpcap 1.10.5-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/x86_64/libpcap-1.10.5-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libpcap 1.11.0-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/libpcap-1.11.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libpcap 1.11.0-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/libpcap-1.11.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libpcap 1.11.1-r0 | ✅ PASS | 2026-11-29 | [log](../../tests/logs/8.0.6/x86_64/libpcap-1.11.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libpcap 1.11.1-r1 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/libpcap-1.11.1-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.11.1**. Kept from earlier: `1.10.5` ([recipe and patches](versions/1.10.5/)), `1.11.0` ([recipe and patches](versions/1.11.0/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add libpcap=<version>`), sources in `ported/libpcap/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates libpcap`; port one with `scripts/port-update libpcap`.

<details><summary>recipe.sh</summary>

```bash
VERSION=1.11.1
TARBALL=https://www.tcpdump.org/release/libpcap-1.11.1.tar.gz
SHA256=7985b1d20ff82c1e384115038046e0b15034648c6f45c92e08601d4ee1b369ed
BUILDSYS=autotools
# QNX has no SocketCAN/netlink; the BPF-based capture path is the right one.
CONF_ARGS_EXTRA=( --enable-shared --with-pcap=bpf --disable-dbus
                  --disable-rdma --without-libnl )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
