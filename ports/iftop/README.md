# iftop 1.0pre4

> Bandwidth used on a network interface, by pair of hosts

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://www.ex-parrot.com/pdw/iftop/download/iftop-1.0pre4.tar.gz |
| SHA-256 | `f733eeea371a7577f8fe353d86dd88d16f5b2a2e702bd96f5ffb2c197d9b4f97` |
| Build system | GNU Autotools |
| QNX patches | 1 |
| Build dependencies | [`libpcap`](../libpcap/) [`ncurses`](../ncurses/) |
| Run-time dependencies | [`libpcap`](../libpcap/) [`ncurses`](../ncurses/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_iftop`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `iftop` (programs, shared libraries, run-time data) and `iftop-dev` (headers, pkg-config/CMake files, static libraries; needs `iftop`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`iftop`](https://openqnx.github.io/oss/package/x86_64/iftop.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/iftop.html)) · [`iftop-dev`](https://openqnx.github.io/oss/package/x86_64/iftop-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/iftop-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add iftop` (dependencies come along); one version: `apk add iftop=<version>` | `apk del iftop` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install iftop` (dependencies first) | `oss-get remove iftop` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`iftop-dev` the same way, by its own name (`apk add iftop-dev`, `oss-get install iftop-dev`, by hand with its own file and list `iftop-dev.list`); remove it before `iftop`, which it needs.

```sh
# on the QNX target, as root
apk add iftop iftop-dev
apk add qnx-test-iftop && /usr/local/bin/qnx-port-tests/test_iftop    # its on-target test, from tests-8.0.6-<arch>
apk del iftop iftop-dev qnx-test-iftop
```

By hand (B-2), from the release `packages-8.0.6-<arch>`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/iftop.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/iftop.list
rm var/lib/manual/iftop.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild iftop` performs exactly the same steps (2–5) in one command.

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
./scripts/qnxbuild libpcap ncurses
```

### 2. Get the upstream source

```bash
URL=https://www.ex-parrot.com/pdw/iftop/download/iftop-1.0pre4.tar.gz
mkdir -p dist src/iftop
curl -fL -o dist/$(basename $URL) $URL
echo "f733eeea371a7577f8fe353d86dd88d16f5b2a2e702bd96f5ffb2c197d9b4f97  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/iftop --strip-components=1
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/iftop < ports/iftop/patches/0001-qnx-interface-addresses.patch
```

**[`0001-qnx-interface-addresses.patch`](patches/0001-qnx-interface-addresses.patch)** — Find the addresses of the interface on QNX.

> iftop tells sent from received by the MAC address of the interface, and by its
> IP addresses where there is no link-level header. The network stack of QNX has
> the BSD interface, but the code for the BSDs is selected by the names of those
> systems, so no MAC address was found; the IPv6 address is looked up only with
> USE_GETIFADDRS, which configure never sets. Take both from getifaddrs(). An
> interface without a 6-byte link address (loopback) has no MAC address, instead
> of one of zeros.
>
> Print the bytes of the MAC address as unsigned: where char is signed, 8c came
> out as ffffff8c.

Touches: `addrs_ioctl.c`, `iftop.c`

### 4. Configure, build and install into the staging tree

```bash
mkdir -p build/$QNX_ARCH/iftop && cd build/$QNX_ARCH/iftop
CC="qcc -V$QCC_TARGET -D_QNX_SOURCE" CXX="q++ -V${QCC_TARGET}_cxx -D_QNX_SOURCE" \
CPP="$QNX_HOST/usr/bin/$QNX_TRIPLE-gcc -E" \
CPPFLAGS="-D_QNX_SOURCE -I$STAGE/usr/local/include -I$QNX_TARGET/usr/include" \
CFLAGS="$CPPFLAGS" CXXFLAGS="$CPPFLAGS" \
LDFLAGS="-L$STAGE/usr/local/lib -Wl,-rpath-link,$STAGE/usr/local/lib \
         -lsocket -lm -leventfd -lepoll -lsignalfd -ltimerfd -lfsnotify" \
CPPFLAGS="-D_QNX_SOURCE -I$STAGE$PREFIX/include/ncursesw -I$STAGE$PREFIX/include -I$QNX_TARGET/usr/include" \
LIBS="-lregex" \
$OLDPWD/src/iftop/configure --host=$QNX_TRIPLE --prefix=/usr/local \
    --with-libpcap="$STAGE$PREFIX"
make -j$(nproc)
make DESTDIR=$STAGE install
cd -
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- iftop: the bandwidth used on an interface, by pair of hosts, with averages over 2, 10 and 40 seconds; as a screen or as text ("iftop -t -s 10"). 1.0pre4 is named a pre-release, but it is the last release of upstream (2014, no 1.0 followed) and the version the major distributions ship; 0.17, the last one without "pre", has neither IPv6 nor the text output. The capture goes through /dev/bpf, so it needs the rights for that.
- configure reads its test programs (config/pthread.c, config/*_ghba_r.c) from the directory it runs in; the build directory is another one, so the thread check failed and gethostbyaddr_r() would have been missed without a word.
- regcomp() is in libregex on QNX; without it the screen filter ("l") is left out, and that branch of ui.c does not even compile. The headers of the ncurses this links with are in include/ncursesw. Without that directory the SDP's own <curses.h> is found, whose structures are of another size.
- ui_common.h defines its variables in the header, once per source file.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH iftop`.

### 5. What it installs

2 files under `/usr/local`, 1 programs.

```
/usr/local/sbin/iftop
```

The complete list is `stage/<arch>/.manifest/iftop` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa iftop
ls dists/8.0/*/ | grep '^iftop-'
```

This writes `iftop-<ver>-r0.tar.gz` (run time) and `iftop-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add iftop
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/iftop-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/iftop-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_iftop`](../../tests/src/) links iftop the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-iftop`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-iftop
/usr/local/bin/qnx-port-tests/test_iftop
```

```
== iftop ==
  ok   ...
PASS iftop
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_iftop` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_iftop`](../../tests/src/) -- a program linked against iftop the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - -h, version 1.0pre4
   - lo0: capture
   - lo0: address
   - lo0: no MAC address
   - lo0: the pair of hosts
   - lo0: total $(bytes
   - -f: other packets are not counted
   - a wrong filter is refused
   - screen: hosts and totals
   - screen: q ends it
   - screen filter: a regular expression
   - an unknown interface is refused
   - sent …, received … bytes
   - this host is the sender
   - MAC address as in ifconfig

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | iftop 1.0_git-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/iftop-1.0_git-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | iftop 1.0_git-r1 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/aarch64le/iftop-1.0_git-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | iftop 1.0_git-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/iftop-1.0_git-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | iftop 1.0_git-r1 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/iftop-1.0_git-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.0pre4**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add iftop=<version>`), sources in `ported/iftop/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates iftop`; port one with `scripts/port-update iftop`.

<details><summary>recipe.sh</summary>

```bash
# iftop: the bandwidth used on an interface, by pair of hosts, with averages
# over 2, 10 and 40 seconds; as a screen or as text ("iftop -t -s 10").
# 1.0pre4 is named a pre-release, but it is the last release of upstream
# (2014, no 1.0 followed) and the version the major distributions ship; 0.17,
# the last one without "pre", has neither IPv6 nor the text output.
# The capture goes through /dev/bpf, so it needs the rights for that.
VERSION=1.0pre4
TARBALL=https://www.ex-parrot.com/pdw/iftop/download/iftop-1.0pre4.tar.gz
SHA256=f733eeea371a7577f8fe353d86dd88d16f5b2a2e702bd96f5ffb2c197d9b4f97
DEPS="libpcap ncurses"
BUILDSYS=autotools
# configure reads its test programs (config/pthread.c, config/*_ghba_r.c) from
# the directory it runs in; the build directory is another one, so the thread
# check failed and gethostbyaddr_r() would have been missed without a word.
do_patch() {
  cd "$SRCROOT" && sed -i 's|`cat config/|`cat $srcdir/config/|' configure.ac && autoreconf -fi
}
# regcomp() is in libregex on QNX; without it the screen filter ("l") is left
# out, and that branch of ui.c does not even compile.
#
# The headers of the ncurses this links with are in include/ncursesw. Without
# that directory the SDP's own <curses.h> is found, whose structures are of
# another size.
CONF_ENV=( CPPFLAGS="-D_QNX_SOURCE -I$STAGE$PREFIX/include/ncursesw -I$STAGE$PREFIX/include -I$QNX_TARGET/usr/include" LIBS="-lregex" )
CONF_ARGS_EXTRA=( --with-libpcap="$STAGE$PREFIX" )
# ui_common.h defines its variables in the header, once per source file.
CFLAGS_APPEND="-fcommon"
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
