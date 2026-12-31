# mtr 0.97

> Traceroute and ping in one program, live in the terminal or as a report

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/traviscross/mtr.git (tag `v0.97`) |
| Build system | GNU Autotools |
| QNX patches | 2 |
| Build dependencies | [`ncurses`](../ncurses/) [`jansson`](../jansson/) |
| Run-time dependencies | [`jansson`](../jansson/) [`ncurses`](../ncurses/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_mtr`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `mtr` (programs, shared libraries, run-time data) and `mtr-dev` (headers, pkg-config/CMake files, static libraries; needs `mtr`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`mtr`](https://openqnx.github.io/oss/package/x86_64/mtr.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/mtr.html)) · [`mtr-dev`](https://openqnx.github.io/oss/package/x86_64/mtr-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/mtr-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add mtr` (dependencies come along); one version: `apk add mtr=<version>` | `apk del mtr` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install mtr` (dependencies first) | `oss-get remove mtr` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`mtr-dev` the same way, by its own name (`apk add mtr-dev`, `oss-get install mtr-dev`, by hand with its own file and list `mtr-dev.list`); remove it before `mtr`, which it needs.

```sh
# on the QNX target, as root
apk add mtr mtr-dev
apk add qnx-test-mtr && /usr/local/bin/qnx-port-tests/test_mtr    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del mtr mtr-dev qnx-test-mtr
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/mtr.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/mtr.list
rm var/lib/manual/mtr.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild mtr` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (2 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild ncurses jansson
```

### 2. Get the upstream source

```bash
git clone --depth 1 -b v0.97 --recurse-submodules --shallow-submodules \
    https://github.com/traviscross/mtr.git src/mtr
```

### 3. Apply the QNX patches

2 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/mtr < ports/mtr/patches/0001-bind-raw-sockets-without-port.patch
patch -p1 -d src/mtr < ports/mtr/patches/0002-strchr-not-index.patch
```

**[`0001-bind-raw-sockets-without-port.patch`](patches/0001-bind-raw-sockets-without-port.patch)** — packet: bind raw sockets without a port.

> UDP probes failed on FreeBSD's network stack, which QNX 8's io-sock is, with
> "Address not available" (https://github.com/traviscross/mtr/issues/654):
> mtr-packet writes the source port of the probe into the local address and
> binds the raw socket to that. A raw socket has no port, and the stack looks
> the address up by comparing the whole structure with the interfaces' own
> addresses, whose port is 0. The port of the probe is in the UDP header that
> mtr-packet writes itself, so the one given to bind() is not needed anywhere.
> IPv6 raw sockets are bound the same way. The comparison with the current
> address uses the port-less address too, so the socket is not bound again for
> every probe. Datagram sockets (Linux without rights) keep the port: there
> the kernel does write the header.

Touches: `packet/construct_unix.c` · Upstream status: to be submitted (issue 654 is open)

**[`0002-strchr-not-index.patch`](patches/0002-strchr-not-index.patch)** — ui, packet: strchr(), not index().

> index() was dropped from POSIX in 2008 and QNX's libc does not have it: the
> calls were compiled as an undeclared function and the link of mtr-packet
> failed. strchr() is the same function under its standard name.

Touches: `packet/command.c`, `ui/cmdpipe.c` · Upstream status: suitable for upstream

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/mtr; B=build/$QNX_ARCH/mtr; mkdir -p $B
```

```bash
do_patch() { echo "$VERSION" > "$SRCROOT/.tarball-version"; }
```

```bash
do_install() {
  make -C "$B" DESTDIR="$STAGE" install || return 1
  chmod 755 "$STAGE$PREFIX/bin/mtr-packet"
  if command -v setcap >/dev/null; then setcap -r "$STAGE$PREFIX/bin/mtr-packet" 2>/dev/null || true; fi
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- mtr: traceroute and ping in one program; the loss and round-trip times of every router on the way to a host, as a live screen, a report, or CSV, JSON, XML and raw output, over ICMP, UDP or TCP and IPv4 or IPv6. This package has the terminal program; ports/mtr-gtk has the window. mtr sends nothing itself: it starts mtr-packet, which opens the raw sockets. QNX 8's io-sock is FreeBSD's network stack, where raw sockets work the way mtr-packet uses them (the kernel writes the IP header, and received IPv4 packets come with theirs), except for one rule about bind(): patches/0001. Raw sockets need root.
- The version comes from "git describe"; name the release instead, so that a patched or a downloaded tree says 0.97 as well.
- The headers of the ncurses this links with are in include/ncursesw. Without that directory the SDP's own <curses.h> is found, whose structures are of another size. _XOPEN_SOURCE_EXTENDED: ncurses declares addwstr(), which the braille graphs use, only when it is asked for the wide-character functions; glibc's _GNU_SOURCE does that by itself, _QNX_SOURCE does not.
- Both programs in bin: mtr finds mtr-packet through PATH or in its own directory, and sbin is not in every PATH.
- make install ends with a hook that gives mtr-packet a file capability or makes it set-user-ID root. The package installs a normal program (run mtr as root; set the bit yourself to let other users run it, see upstream's SECURITY file: mtr-packet gives up its rights after opening the sockets).

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH mtr`.

### 5. What it installs

5 files under `/usr/local`, 2 programs.

```
/usr/local/bin/mtr
/usr/local/bin/mtr-packet
```

The complete list is `stage/<arch>/.manifest/mtr` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa mtr
ls dists/8.0/*/ | grep '^mtr-'
```

This writes `mtr-<ver>-r0.tar.gz` (run time) and `mtr-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add mtr
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/mtr-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/mtr-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_mtr`](../../tests/src/) links mtr the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-mtr`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-mtr
/usr/local/bin/qnx-port-tests/test_mtr
```

```
== mtr ==
  ok   ...
PASS mtr
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_mtr` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_mtr`](../../tests/src/) -- a program linked against mtr the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - --version: 0.97
   - --help: JSON, screen and IPv6 are built in
   - --help: no GTK in the terminal program
   - mtr-packet: … supported
   - mtr-packet: version
   - mtr-packet: an unknown feature is not supported
   - probe: …
   - four probes at once, four answers
   - wrong commands are answered with an error
   - a source address of another host is refused
   - report: ICMP, no loss of 3
   - report: UDP
   - report: TCP
   - report: with a source address (-a)
   - report: with an interface (-I lo0)
   - report: IPv6, ICMP
   - report: IPv6, UDP
   - report: a host name (localhost) is resolved
   - raw output
   - screen: the host and its loss
   - screen: q ends it
   - screen: d shows the graph
   - screen: the braille graph runs
   - an unknown option is refused (…)
   - an unknown host is reported
   - ... and 1 more

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mtr 0.97-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/mtr-0.97-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mtr 0.97-r1 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/aarch64le/mtr-0.97-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mtr 0.97-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/mtr-0.97-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mtr 0.97-r1 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/mtr-0.97-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **0.97**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add mtr=<version>`), sources in `ported/mtr/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates mtr`; port one with `scripts/port-update mtr`.

<details><summary>recipe.sh</summary>

```bash
# mtr: traceroute and ping in one program; the loss and round-trip times of
# every router on the way to a host, as a live screen, a report, or CSV, JSON,
# XML and raw output, over ICMP, UDP or TCP and IPv4 or IPv6.
# This package has the terminal program; ports/mtr-gtk has the window.
#
# mtr sends nothing itself: it starts mtr-packet, which opens the raw sockets.
# QNX 8's io-sock is FreeBSD's network stack, where raw sockets work the way
# mtr-packet uses them (the kernel writes the IP header, and received IPv4
# packets come with theirs), except for one rule about bind(): patches/0001.
# Raw sockets need root.
VERSION=0.97; GIT=https://github.com/traviscross/mtr.git; REF=v0.97
DEPS="ncurses jansson"
BUILDSYS=autotools
# The version comes from "git describe"; name the release instead, so that a
# patched or a downloaded tree says 0.97 as well.
do_patch() { echo "$VERSION" > "$SRCROOT/.tarball-version"; }
# The headers of the ncurses this links with are in include/ncursesw. Without
# that directory the SDP's own <curses.h> is found, whose structures are of
# another size.
# _XOPEN_SOURCE_EXTENDED: ncurses declares addwstr(), which the braille graphs
# use, only when it is asked for the wide-character functions; glibc's
# _GNU_SOURCE does that by itself, _QNX_SOURCE does not.
CONF_ENV=( CPPFLAGS="-D_QNX_SOURCE -D_XOPEN_SOURCE_EXTENDED=1 -I$STAGE$PREFIX/include/ncursesw -I$STAGE$PREFIX/include -I$QNX_TARGET/usr/include" )
# Both programs in bin: mtr finds mtr-packet through PATH or in its own
# directory, and sbin is not in every PATH.
CONF_ARGS_EXTRA=( --without-gtk --sbindir="$PREFIX/bin"
                  --with-bashcompletiondir="$PREFIX/share/bash-completion/completions" )
# make install ends with a hook that gives mtr-packet a file capability or
# makes it set-user-ID root. The package installs a normal program (run mtr as
# root; set the bit yourself to let other users run it, see upstream's
# SECURITY file: mtr-packet gives up its rights after opening the sockets).
do_install() {
  make -C "$B" DESTDIR="$STAGE" install || return 1
  chmod 755 "$STAGE$PREFIX/bin/mtr-packet"
  if command -v setcap >/dev/null; then setcap -r "$STAGE$PREFIX/bin/mtr-packet" 2>/dev/null || true; fi
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
