# netcat-openbsd 1.239

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://deb.debian.org/debian/pool/main/n/netcat-openbsd/netcat-openbsd_1.239.orig.tar.gz |
| SHA-256 | `8a2e52ea411f68c89952c944c32e4e5efbe901a566fb5fc6bbe92844a49b2a8e` |
| Build system | custom (see recipe) |
| QNX patches | 1 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_netcat_openbsd`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `netcat-openbsd` (programs, shared libraries, run-time data) and `netcat-openbsd-dev` (headers, pkg-config/CMake files, static libraries; needs `netcat-openbsd`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`netcat-openbsd`](https://openqnx.github.io/oss/package/x86_64/netcat-openbsd.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/netcat-openbsd.html)) · [`netcat-openbsd-dev`](https://openqnx.github.io/oss/package/x86_64/netcat-openbsd-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/netcat-openbsd-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add netcat-openbsd` (dependencies come along); one version: `apk add netcat-openbsd=<version>` | `apk del netcat-openbsd` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install netcat-openbsd` (dependencies first) | `oss-get remove netcat-openbsd` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`netcat-openbsd-dev` the same way, by its own name (`apk add netcat-openbsd-dev`, `oss-get install netcat-openbsd-dev`, by hand with its own file and list `netcat-openbsd-dev.list`); remove it before `netcat-openbsd`, which it needs.

```sh
# on the QNX target, as root
apk add netcat-openbsd netcat-openbsd-dev
apk add qnx-test-netcat-openbsd && /usr/local/bin/qnx-port-tests/test_netcat_openbsd    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del netcat-openbsd netcat-openbsd-dev qnx-test-netcat-openbsd
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/netcat-openbsd.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/netcat-openbsd.list
rm var/lib/manual/netcat-openbsd.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild netcat-openbsd` performs exactly the same steps (2–5) in one command.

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
URL=https://deb.debian.org/debian/pool/main/n/netcat-openbsd/netcat-openbsd_1.239.orig.tar.gz
mkdir -p dist src/netcat-openbsd
curl -fL -o dist/$(basename $URL) $URL
echo "8a2e52ea411f68c89952c944c32e4e5efbe901a566fb5fc6bbe92844a49b2a8e  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/netcat-openbsd --strip-components=1
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/netcat-openbsd < ports/netcat-openbsd/patches/0001-qnx-without-libbsd.patch
```

**[`0001-qnx-without-libbsd.patch`](patches/0001-qnx-without-libbsd.patch)** — Build without libbsd on QNX: the BSD functions it would supply come from QNX's libc, libsocket and a small header.

> Debian's port-to-linux-with-libbsd.patch takes strtonum, readpassphrase,
> strlcpy/strlcat, arc4random_uniform and explicit_bzero from libbsd, which
> has no QNX port. QNX's libc already has strlcpy, strlcat, reallocarray,
> err/errx and getprogname, and libsocket has accept4 and b64_ntop, so only
> strtonum, readpassphrase (used for the SOCKS/HTTP proxy password),
> arc4random_uniform (-r, random port order) and explicit_bzero are missing:
> qnx-compat.h implements them the way OpenBSD documents them (strtonum's
> error strings, arc4random_uniform's unbiased rejection, with the random
> numbers read from /dev/urandom). QNX's <netinet/ip.h> calls the "minimise
> cost" TOS bit IPTOS_MINCOST only; IPTOS_LOWCOST is the same value (0x02).
> Linux and the other systems keep libbsd: the includes change on __QNXNTO__
> only.

Touches: `netcat.c`, `qnx-compat.h`, `socks.c` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/netcat-openbsd; B=build/$QNX_ARCH/netcat-openbsd; mkdir -p $B
```

```bash
do_configure() { cp -a "$S/." "$B/"; }
```

```bash
do_build() {
  make -C "$B" CC="qcc -V$QCC_TARGET" \
    CFLAGS="-O2 -g -D_QNX_SOURCE $QNX_PREFIX_MAP_FLAGS -DDEBIAN_VERSION=\\\"1.239-1\\\"" LIBS="-lsocket"
}
```

```bash
do_install() {
  install -d "$STAGE$PREFIX/bin" "$STAGE$PREFIX/share/man/man1"
  install -m755 "$B/nc" "$STAGE$PREFIX/bin/nc"
  install -m644 "$B/nc.1" "$STAGE$PREFIX/share/man/man1/nc.1"
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- netcat-openbsd 1.239: OpenBSD's nc (TCP/UDP/Unix-socket client and server, port scan with -z, SOCKS/HTTP proxy client), as Debian ships it. Ported by request; see ports/netcat-openbsd/README.md. The source is Debian's netcat-openbsd 1.239-1: OpenBSD's nc.c split out by Debian (orig tarball) plus Debian's patch series (debian/patches/series), which ports it off OpenBSD (no pledge/unveil, libbsd for the BSD functions) and adds the options Linux users expect (-q, -C, -b, -Z DCCP, port lists). patches/0001 replaces libbsd, which is not ported, with QNX's libc and libsocket and a small header for the four missing functions. Built without TLS (-c/-e/-R ...): Debian builds it that way too (its build-without-TLS-support.patch); OpenBSD's nc needs LibreSSL's libtls.
- Debian's packaging and patches of 1.239-1, pinned like the source.
- The orig tarball, then Debian's patch series in its order; qnxbuild applies patches/ after this.
- The Makefile sets CFLAGS itself and takes libbsd from pkg-config: give it our flags and QNX's libsocket (accept4, b64_ntop, getaddrinfo) instead. The prefix map keeps build paths out of the debug info. DEBIAN_VERSION puts Debian's patch level into the usage text (-h), as on Debian.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH netcat-openbsd`.

### 5. What it installs

2 files under `/usr/local`, 1 programs.

```
/usr/local/bin/nc
```

The complete list is `stage/<arch>/.manifest/netcat-openbsd` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa netcat-openbsd
ls dists/8.0/*/ | grep '^netcat-openbsd-'
```

This writes `netcat-openbsd-<ver>-r0.tar.gz` (run time) and `netcat-openbsd-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add netcat-openbsd
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/netcat-openbsd-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/netcat-openbsd-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_netcat_openbsd`](../../tests/src/) links netcat-openbsd the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-netcat-openbsd`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-netcat-openbsd
/usr/local/bin/qnx-port-tests/test_netcat_openbsd
```

```
== netcat-openbsd ==
  ok   ...
PASS netcat-openbsd
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_netcat_openbsd` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_netcat_openbsd`](../../tests/src/) -- a program linked against netcat-openbsd the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - -h: usage, Debian patch level 1.239-1
   - TCP client -> listener: text received (client exit …)
   - TCP listener -> client: 'answer 42'
   - TCP: 262144 bytes, identical (cmp)
   - UDP: one datagram received, listener ended (-W 1)
   - Unix-domain socket (-U): text received
   - -z: open port answers (exit 0)
   - -z: closed port refused (exit 1)
   - -zv with a port list: one refused, one succeeded
   - -w 3 accepted
   - -w 3x refused: $(echo
   - -w 99999999999 refused: too large
   - -T lowdelay (IP_TOS) accepted
   - -T nosuchtos refused
   - -r: the 4 ports of …-… each tried once

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | netcat-openbsd 1.239-r0 | ✅ PASS | 2026-12-22 | [log](../../tests/logs/8.0.6/aarch64le/netcat-openbsd-1.239-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | netcat-openbsd 1.239-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/x86_64/netcat-openbsd-1.239-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.239**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add netcat-openbsd=<version>`), sources in `ported/netcat-openbsd/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates netcat-openbsd`; port one with `scripts/port-update netcat-openbsd`.

<details><summary>recipe.sh</summary>

```bash
# netcat-openbsd 1.239: OpenBSD's nc (TCP/UDP/Unix-socket client and
# server, port scan with -z, SOCKS/HTTP proxy client), as Debian ships it.
# Ported by request; see ports/netcat-openbsd/README.md.
# The source is Debian's netcat-openbsd 1.239-1: OpenBSD's nc.c split out by
# Debian (orig tarball) plus Debian's patch series (debian/patches/series),
# which ports it off OpenBSD (no pledge/unveil, libbsd for the BSD functions)
# and adds the options Linux users expect (-q, -C, -b, -Z DCCP, port lists).
# patches/0001 replaces libbsd, which is not ported, with QNX's libc and
# libsocket and a small header for the four missing functions.
# Built without TLS (-c/-e/-R ...): Debian builds it that way too (its
# build-without-TLS-support.patch); OpenBSD's nc needs LibreSSL's libtls.
VERSION=1.239
TARBALL=https://deb.debian.org/debian/pool/main/n/netcat-openbsd/netcat-openbsd_1.239.orig.tar.gz
SHA256=8a2e52ea411f68c89952c944c32e4e5efbe901a566fb5fc6bbe92844a49b2a8e
# Debian's packaging and patches of 1.239-1, pinned like the source.
DEBIAN_TARBALL=https://deb.debian.org/debian/pool/main/n/netcat-openbsd/netcat-openbsd_1.239-1.debian.tar.xz
DEBIAN_SHA256=c0cd4380d674ef7e4dc96c2b970735b09a5e02741f50be96e6f5a2efc42e3119
DEPS=""
BUILDSYS=custom
# The orig tarball, then Debian's patch series in its order; qnxbuild applies
# patches/ after this.
do_fetch() {
  local tb="$WS/dist/$(basename "$TARBALL")" db="$WS/dist/$(basename "$DEBIAN_TARBALL")"
  mkdir -p "$WS/dist" "$SRCROOT"
  [ -f "$tb" ] || curl -fsSL --retry 3 -o "$tb" "$TARBALL" || return 1
  [ -f "$db" ] || curl -fsSL --retry 3 -o "$db" "$DEBIAN_TARBALL" || return 1
  echo "$SHA256  $tb" | sha256sum -c --status || { echo "checksum mismatch: $tb"; rm -f "$tb"; return 1; }
  echo "$DEBIAN_SHA256  $db" | sha256sum -c --status || { echo "checksum mismatch: $db"; rm -f "$db"; return 1; }
  tar xf "$tb" -C "$SRCROOT" --strip-components=1 && tar xJf "$db" -C "$SRCROOT" || return 1
  local p
  for p in $(sed 's/#.*//' "$SRCROOT/debian/patches/series"); do
    echo "-- debian patch $p"; patch -p1 -d "$SRCROOT" < "$SRCROOT/debian/patches/$p" || return 1
  done
}
# The Makefile sets CFLAGS itself and takes libbsd from pkg-config: give it
# our flags and QNX's libsocket (accept4, b64_ntop, getaddrinfo) instead.
# The prefix map keeps build paths out of the debug info. DEBIAN_VERSION
# puts Debian's patch level into the usage text (-h), as on Debian.
do_configure() { cp -a "$S/." "$B/"; }
do_build() {
  make -C "$B" CC="qcc -V$QCC_TARGET" \
    CFLAGS="-O2 -g -D_QNX_SOURCE $QNX_PREFIX_MAP_FLAGS -DDEBIAN_VERSION=\\\"1.239-1\\\"" LIBS="-lsocket"
}
do_install() {
  install -d "$STAGE$PREFIX/bin" "$STAGE$PREFIX/share/man/man1"
  install -m755 "$B/nc" "$STAGE$PREFIX/bin/nc"
  install -m644 "$B/nc.1" "$STAGE$PREFIX/share/man/man1/nc.1"
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
