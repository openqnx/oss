# masscan 1.3.2

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://github.com/robertdavidgraham/masscan.git (tag `1.3.2`) |
| Build system | custom (see recipe) |
| QNX patches | 3 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_masscan`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `masscan` (programs, shared libraries, run-time data) and `masscan-dev` (headers, pkg-config/CMake files, static libraries; needs `masscan`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`masscan`](https://openqnx.github.io/oss/package/x86_64/masscan.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/masscan.html)) · [`masscan-dev`](https://openqnx.github.io/oss/package/x86_64/masscan-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/masscan-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add masscan` (dependencies come along); one version: `apk add masscan=<version>` | `apk del masscan` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install masscan` (dependencies first) | `oss-get remove masscan` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`masscan-dev` the same way, by its own name (`apk add masscan-dev`, `oss-get install masscan-dev`, by hand with its own file and list `masscan-dev.list`); remove it before `masscan`, which it needs.

```sh
# on the QNX target, as root
apk add masscan masscan-dev
apk add qnx-test-masscan && /usr/local/bin/qnx-port-tests/test_masscan    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del masscan masscan-dev qnx-test-masscan
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/masscan.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/masscan.list
rm var/lib/manual/masscan.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild masscan` performs exactly the same steps (2–5) in one command.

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
git clone --depth 1 -b 1.3.2 --recurse-submodules --shallow-submodules \
    https://github.com/robertdavidgraham/masscan.git src/masscan
```

### 3. Apply the QNX patches

3 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/masscan < ports/masscan/patches/0001-qnx-bsd-route-and-interface.patch
patch -p1 -d src/masscan < ports/masscan/patches/0002-include-arpa-inet.patch
patch -p1 -d src/masscan < ports/masscan/patches/0003-libpcap-soname.patch
```

**[`0001-qnx-bsd-route-and-interface.patch`](patches/0001-qnx-bsd-route-and-interface.patch)** — Use the BSD routing-socket code for the default interface and gateway on QNX.

> QNX 8's network stack, io-sock, is FreeBSD's: the interface list and the
> route to an address come from the routing socket and sysctl(NET_RT_IFLIST)
> as on the BSDs (struct rt_msghdr followed by sockaddrs with sa_len, link
> addresses as struct sockaddr_dl). masscan's BSD code for the default
> interface and gateway is therefore right for QNX, but it is selected by
> __FreeBSD__ and friends only, so on QNX neither function was compiled and
> masscan could not find the adapter or the router. The sockaddrs in a route
> message are padded to a long (SA_SIZE() in QNX's <net/route.h>), which is
> what ROUNDUP must step over.

Touches: `src/rawsock-getif.c`, `src/rawsock-getroute.c` · Upstream status: QNX-specific

**[`0002-include-arpa-inet.patch`](patches/0002-include-arpa-inet.patch)** — Include <arpa/inet.h> for htons().

> QNX's libc and libsocket have no htons() function: <arpa/inet.h> and
> <netinet/in.h> define it as a macro. out-tcp-services.c includes neither,
> so the call compiled as an implicitly declared function and the link
> failed. POSIX puts htons() in <arpa/inet.h>.

Touches: `src/out-tcp-services.c` · Upstream status: QNX-specific

**[`0003-libpcap-soname.patch`](patches/0003-libpcap-soname.patch)** — Also dlopen libpcap by its soname, libpcap.so.1.

> masscan loads libpcap at run time (dlopen) and tries "libpcap.so" first,
> which is the development link: a target with only the run-time package of
> libpcap has libpcap.so.1 alone, so masscan reported "failed to load
> libpcap shared library" and could not send or capture. Try the run-time
> name (soname) after the development link.

Touches: `src/stub-pcap.c` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/masscan; B=build/$QNX_ARCH/masscan; mkdir -p $B
```

```bash
do_configure() { cp -a "$S/." "$B/"; }
```

```bash
do_build() {
  make -C "$B" CC="qcc -V$QCC_TARGET" \
    CFLAGS="-g -O2 -Wall -I. -D_QNX_SOURCE $QNX_PREFIX_MAP_FLAGS" \
    LIBS="-lm -lsocket" GITVER=1.3.2 -j"$(nproc)"
}
```

```bash
do_install() {
  install -d "$STAGE$PREFIX/bin" "$STAGE$PREFIX/share/man/man8"
  install -m755 "$B/bin/masscan" "$STAGE$PREFIX/bin/masscan"
  install -m644 "$B/doc/masscan.8" "$STAGE$PREFIX/share/man/man8/masscan.8"
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- masscan 1.3.2: an asynchronous TCP/UDP port scanner with its own TCP/IP stack (raw frames out and in through libpcap), banner grabbing and many output formats (list, JSON, XML, grepable, binary). Ported by request; see ports/masscan/README.md. QNX 8's io-sock is FreeBSD's network stack: patches/0001 lets masscan's BSD code find the default interface and gateway (routing socket) on QNX too; frames go through libpcap's BPF capture (/dev/bpf), so scanning needs root. masscan loads libpcap at run time (dlopen), not at link time: patches/0003 also tries its soname, libpcap.so.1, which the run-time package has.
- The libpcap port: loaded at run time, so it is no build dependency (masscan has its own copy of the few pcap declarations it uses), but a scan does not work without it.
- The Makefile builds in the source tree (tmp/, bin/): build in a copy.
- The Makefile picks its LIBS by "$(CC) -dumpmachine", which qcc does not answer (no Linux/BSD match): dlopen is in QNX's libc, sockets in libsocket, threads in libc. GITVER is the release, not "git describe" of the copy.
- The man page is the doc/masscan.8 that upstream's Debian packaging installs.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH masscan`.

### 5. What it installs

2 files under `/usr/local`, 1 programs.

```
/usr/local/bin/masscan
```

The complete list is `stage/<arch>/.manifest/masscan` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa masscan
ls dists/8.0/*/ | grep '^masscan-'
```

This writes `masscan-<ver>-r0.tar.gz` (run time) and `masscan-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add masscan
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/masscan-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/masscan-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_masscan`](../../tests/src/) links masscan the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-masscan`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-masscan
/usr/local/bin/qnx-port-tests/test_masscan
```

```
== masscan ==
  ok   ...
PASS masscan
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_masscan` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_masscan`](../../tests/src/) -- a program linked against masscan the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - --version: …, …
   - --selftest: regression test: success!
   - --echo: ports = 80,443,8000-8002,U:53
   - --echo: range = 10.0.0.0/30 and 192.0.2.5-192.0.2.9
   - --echo: rate = 2500
   - --readrange: two /25 merged into 10.0.0.0/24; a dash range as /24
   - --readrange --exclude 10.0.0.1: 10.0.0.0 and 10.0.0.2/31
   - -sL 10.0.0.0/30: each address once
   - -sL two addresses x two ports: each pair once
   - binary scan file written (228 bytes)
   - --readscan -oL: both open ports with their times
   - --readscan -oJ: JSON records (reason syn-ack, ttl 64)
   - --iflist (libpcap loaded): exit …, … lines: …

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | masscan 1.3.2-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/aarch64le/masscan-1.3.2-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | masscan 1.3.2-r1 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/masscan-1.3.2-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | masscan 1.3.2-r2 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/masscan-1.3.2-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | masscan 1.3.2-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/x86_64/masscan-1.3.2-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | masscan 1.3.2-r1 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/masscan-1.3.2-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | masscan 1.3.2-r2 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/masscan-1.3.2-r2.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.3.2**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add masscan=<version>`), sources in `ported/masscan/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates masscan`; port one with `scripts/port-update masscan`.

<details><summary>recipe.sh</summary>

```bash
# masscan 1.3.2: an asynchronous TCP/UDP port scanner with its own TCP/IP
# stack (raw frames out and in through libpcap), banner grabbing and many
# output formats (list, JSON, XML, grepable, binary). Ported by request; see
# ports/masscan/README.md.
# QNX 8's io-sock is FreeBSD's network stack: patches/0001 lets masscan's BSD
# code find the default interface and gateway (routing socket) on QNX too;
# frames go through libpcap's BPF capture (/dev/bpf), so scanning needs root.
# masscan loads libpcap at run time (dlopen), not at link time: patches/0003
# also tries its soname, libpcap.so.1, which the run-time package has.
VERSION=1.3.2; GIT=https://github.com/robertdavidgraham/masscan.git; REF=1.3.2
# The libpcap port: loaded at run time, so it is no build dependency (masscan
# has its own copy of the few pcap declarations it uses), but a scan does
# not work without it.
DEPS=""
RUNTIME_DEPS="libpcap"
BUILDSYS=custom
# The Makefile builds in the source tree (tmp/, bin/): build in a copy.
do_configure() { cp -a "$S/." "$B/"; }
# The Makefile picks its LIBS by "$(CC) -dumpmachine", which qcc does not
# answer (no Linux/BSD match): dlopen is in QNX's libc, sockets in libsocket,
# threads in libc. GITVER is the release, not "git describe" of the copy.
do_build() {
  make -C "$B" CC="qcc -V$QCC_TARGET" \
    CFLAGS="-g -O2 -Wall -I. -D_QNX_SOURCE $QNX_PREFIX_MAP_FLAGS" \
    LIBS="-lm -lsocket" GITVER=1.3.2 -j"$(nproc)"
}
# The man page is the doc/masscan.8 that upstream's Debian packaging installs.
do_install() {
  install -d "$STAGE$PREFIX/bin" "$STAGE$PREFIX/share/man/man8"
  install -m755 "$B/bin/masscan" "$STAGE$PREFIX/bin/masscan"
  install -m644 "$B/doc/masscan.8" "$STAGE$PREFIX/share/man/man8/masscan.8"
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
