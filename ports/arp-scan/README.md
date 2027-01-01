# arp-scan 1.10.0

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/royhills/arp-scan.git (tag `1.10.0`) |
| Build system | GNU Autotools |
| QNX patches | 1 |
| Build dependencies | [`libpcap`](../libpcap/) |
| Run-time dependencies | [`libpcap`](../libpcap/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_arp_scan`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `arp-scan` (programs, shared libraries, run-time data) and `arp-scan-dev` (headers, pkg-config/CMake files, static libraries; needs `arp-scan`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`arp-scan`](https://openqnx.github.io/oss/package/x86_64/arp-scan.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/arp-scan.html)) · [`arp-scan-dev`](https://openqnx.github.io/oss/package/x86_64/arp-scan-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/arp-scan-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add arp-scan` (dependencies come along); one version: `apk add arp-scan=<version>` | `apk del arp-scan` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install arp-scan` (dependencies first) | `oss-get remove arp-scan` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`arp-scan-dev` the same way, by its own name (`apk add arp-scan-dev`, `oss-get install arp-scan-dev`, by hand with its own file and list `arp-scan-dev.list`); remove it before `arp-scan`, which it needs.

```sh
# on the QNX target, as root
apk add arp-scan arp-scan-dev
apk add qnx-test-arp-scan && /usr/local/bin/qnx-port-tests/test_arp_scan    # its on-target test, from tests-8.0.6-<arch>
apk del arp-scan arp-scan-dev qnx-test-arp-scan
```

By hand (B-2), from the release `packages-8.0.6-<arch>`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/arp-scan.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/arp-scan.list
rm var/lib/manual/arp-scan.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild arp-scan` performs exactly the same steps (2–5) in one command.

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
./scripts/qnxbuild libpcap
```

### 2. Get the upstream source

```bash
git clone --depth 1 -b 1.10.0 --recurse-submodules --shallow-submodules \
    https://github.com/royhills/arp-scan.git src/arp-scan
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/arp-scan < ports/arp-scan/patches/0001-qnx-bpf-link-layer.patch
```

**[`0001-qnx-bpf-link-layer.patch`](patches/0001-qnx-bpf-link-layer.patch)** — configure.ac: use the BPF link layer on QNX, whose network stack is FreeBSD's.

> QNX 8's network stack, io-sock, is FreeBSD's: link-level addresses are
> struct sockaddr_dl, the interface list comes from sysctl(CTL_NET, PF_ROUTE,
> ..., NET_RT_IFLIST) (libsocket has sysctl), and raw frames go through
> /dev/bpf, which libpcap's BPF capture uses. arp-scan's link-bpf.c reads the
> interface's MAC address exactly that way, so QNX takes the BSD branch.
> Without it configure stops with "Host operating system nto-qnx8.0.0 is not
> supported".

Touches: `configure.ac` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/arp-scan; B=build/$QNX_ARCH/arp-scan; mkdir -p $B
```

```bash
do_install() {
  make -C "$B" DESTDIR="$STAGE" install || return 1
  chmod 755 "$STAGE$PREFIX/bin/arp-scan"
  if command -v setcap >/dev/null; then setcap -r "$STAGE$PREFIX/bin/arp-scan" 2>/dev/null || true; fi
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- arp-scan 1.10.0: finds the hosts on the local network by sending ARP requests to every address of a range and listing the replies (IP, MAC address and the vendor from the IEEE OUI list). Ported by request; see ports/arp-scan/README.md. On QNX it takes the BSD link layer (patches/0001): QNX 8's io-sock is FreeBSD's network stack, so the interface MAC address comes from sysctl NET_RT_IFLIST (struct sockaddr_dl) and the frames go out and come in through libpcap's BPF capture (/dev/bpf). Sending and capturing need root.
- The libpcap port (shared libpcap.so, BPF capture): its headers and library are found before the older libpcap.a and pcap.h in the SDP.
- The git tree ships configure.ac only: qnxbuild runs autoreconf. POSIX regex (target ranges like 192.168.0.1-192.168.0.20) is in QNX's libregex, not libc; sysctl, getifaddrs and socket are in libsocket (on every link already).
- No libcap (POSIX.1e capabilities) on QNX: run it as root.
- make install ends with a hook that runs setcap or, when that fails, makes arp-scan set-user-ID root on the build machine's copy. The package installs a normal program instead (run it as root, as tcpdump), so take the mode back to 755 and drop a capability setcap may have set.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH arp-scan`.

### 5. What it installs

10 files under `/usr/local`, 4 programs.

```
/usr/local/bin/arp-fingerprint
/usr/local/bin/arp-scan
/usr/local/bin/get-iab
/usr/local/bin/get-oui
```

The complete list is `stage/<arch>/.manifest/arp-scan` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa arp-scan
ls dists/8.0/*/ | grep '^arp-scan-'
```

This writes `arp-scan-<ver>-r0.tar.gz` (run time) and `arp-scan-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add arp-scan
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/arp-scan-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/arp-scan-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_arp_scan`](../../tests/src/) links arp-scan the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-arp-scan`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-arp-scan
/usr/local/bin/qnx-port-tests/test_arp_scan
```

```
== arp-scan ==
  ok   ...
PASS arp-scan
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_arp_scan` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_arp_scan`](../../tests/src/) -- a program linked against arp-scan the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - IEEE OUI list installed ($(wc -l <
   - mac-vendor.txt installed
   - --version: …
   - --help: usage, options, bug-report line
   - simple ARP request: 42 bytes as pkt-simple-request.dat
   - custom ARP request: every field as pkt-custom-request.dat
   - sample captures written (100 bytes each)
   - reply decoded: 127.0.0.1 08:00:2b:06:07:08 DIGITAL EQUIPMENT CORPORATION
   - padded reply: padding shown with --verbose
   - 802.1Q reply: VLAN=4095
   - --plain --format: '…'
   - error: … (exit …)
   - bad IPv4 address (-N): warned and ignored
   - bad IPv4 address (resolver): warned and ignored
   - nonexistent interface: error (exit …): …
   - loopback lo0: ended (exit …): …

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | arp-scan 1.10.0-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/aarch64le/arp-scan-1.10.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | arp-scan 1.10.0-r1 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/arp-scan-1.10.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | arp-scan 1.10.0-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/x86_64/arp-scan-1.10.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | arp-scan 1.10.0-r1 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/arp-scan-1.10.0-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.10.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add arp-scan=<version>`), sources in `ported/arp-scan/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates arp-scan`; port one with `scripts/port-update arp-scan`.

<details><summary>recipe.sh</summary>

```bash
# arp-scan 1.10.0: finds the hosts on the local network by sending ARP
# requests to every address of a range and listing the replies (IP, MAC
# address and the vendor from the IEEE OUI list). Ported by request; see
# ports/arp-scan/README.md.
# On QNX it takes the BSD link layer (patches/0001): QNX 8's io-sock is
# FreeBSD's network stack, so the interface MAC address comes from sysctl
# NET_RT_IFLIST (struct sockaddr_dl) and the frames go out and come in
# through libpcap's BPF capture (/dev/bpf). Sending and capturing need root.
VERSION=1.10.0; GIT=https://github.com/royhills/arp-scan.git; REF=1.10.0
# The libpcap port (shared libpcap.so, BPF capture): its headers and library
# are found before the older libpcap.a and pcap.h in the SDP.
DEPS="libpcap"
BUILDSYS=autotools
# The git tree ships configure.ac only: qnxbuild runs autoreconf.
# POSIX regex (target ranges like 192.168.0.1-192.168.0.20) is in QNX's
# libregex, not libc; sysctl, getifaddrs and socket are in libsocket (on
# every link already).
CONF_ENV=( LIBS=-lregex )
# No libcap (POSIX.1e capabilities) on QNX: run it as root.
CONF_ARGS_EXTRA=( --without-libcap )
# make install ends with a hook that runs setcap or, when that fails, makes
# arp-scan set-user-ID root on the build machine's copy. The package installs
# a normal program instead (run it as root, as tcpdump), so take the mode
# back to 755 and drop a capability setcap may have set.
do_install() {
  make -C "$B" DESTDIR="$STAGE" install || return 1
  chmod 755 "$STAGE$PREFIX/bin/arp-scan"
  if command -v setcap >/dev/null; then setcap -r "$STAGE$PREFIX/bin/arp-scan" 2>/dev/null || true; fi
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
