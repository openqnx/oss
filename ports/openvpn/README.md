# openvpn 2.7.10

> OpenVPN: SSL/TLS virtual private network daemon (client and server, tun and tap tunnels)

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/OpenVPN/openvpn/releases/download/v2.7.10/openvpn-2.7.10.tar.gz |
| SHA-256 | `0584613ade97a5ab67bf3e7b99feaaf6a70d50f8a2600a66cc32ed2458d64d63` |
| Build system | GNU Autotools |
| QNX patches | 2 |
| Build dependencies | [`openssl`](../openssl/) [`lzo`](../lzo/) [`lz4`](../lz4/) |
| Run-time dependencies | [`lz4`](../lz4/) [`lzo`](../lzo/) [`openssl`](../openssl/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_openvpn`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `openvpn` (programs, shared libraries, run-time data) and `openvpn-dev` (headers, pkg-config/CMake files, static libraries; needs `openvpn`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`openvpn`](https://openqnx.github.io/oss/package/x86_64/openvpn.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/openvpn.html)) · [`openvpn-dev`](https://openqnx.github.io/oss/package/x86_64/openvpn-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/openvpn-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add openvpn` (dependencies come along); one version: `apk add openvpn=<version>` | `apk del openvpn` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install openvpn` (dependencies first) | `oss-get remove openvpn` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`openvpn-dev` the same way, by its own name (`apk add openvpn-dev`, `oss-get install openvpn-dev`, by hand with its own file and list `openvpn-dev.list`); remove it before `openvpn`, which it needs.

```sh
# on the QNX target, as root
apk add openvpn openvpn-dev
apk add qnx-test-openvpn && /usr/local/bin/qnx-port-tests/test_openvpn    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del openvpn openvpn-dev qnx-test-openvpn
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/openvpn.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/openvpn.list
rm var/lib/manual/openvpn.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild openvpn` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (3 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild openssl lzo lz4
```

### 2. Get the upstream source

```bash
URL=https://github.com/OpenVPN/openvpn/releases/download/v2.7.10/openvpn-2.7.10.tar.gz
mkdir -p dist src/openvpn
curl -fL -o dist/$(basename $URL) $URL
echo "0584613ade97a5ab67bf3e7b99feaaf6a70d50f8a2600a66cc32ed2458d64d63  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/openvpn --strip-components=1
```

### 3. Apply the QNX patches

2 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/openvpn < ports/openvpn/patches/0001-qnx-target-uses-freebsd-code.patch
patch -p1 -d src/openvpn < ports/openvpn/patches/0002-qnx-sa-restart-and-bzero.patch
```

**[`0001-qnx-target-uses-freebsd-code.patch`](patches/0001-qnx-target-uses-freebsd-code.patch)** — Add QNX as a target that uses the FreeBSD code.

> QNX 8's network stack (io-sock) is FreeBSD's: it has FreeBSD's tun(4) and
> tap(4) devices (/dev/tunN with TUNSIFHEAD/TUNSIFMODE, /dev/tapN), ifconfig,
> route and the routing socket. configure knew no QNX and took the generic
> branch, where the tun device is opened without the address-family header
> handling, addresses and routes are not configured and the default gateway
> is not found. Define TARGET_FREEBSD for *-*-nto-qnx*, together with
> TARGET_QNX and the platform letter "Q", so that the FreeBSD code is built;
> the peer is told IV_PLAT=qnx. DNS settings go to resolv.conf directly
> (resolvconf_file): QNX has no openresolv.
>
> configure.ac, and the same change in the generated configure and
> config.h.in that the release tarball ships.

Touches: `configure.ac`, `configure`, `config.h.in`, `src/openvpn/ssl.c` · Upstream status: QNX-specific

**[`0002-qnx-sa-restart-and-bzero.patch`](patches/0002-qnx-sa-restart-and-bzero.patch)** — QNX: SA_RESTART and bzero()

> QNX 8.0 does not implement SA_RESTART; its <signal.h> leaves the name
> undefined, and sig.c does not compile. Define it as 0 for the QNX target:
> no restart is requested, which is what QNX does anyway, and openvpn's
> event loop already handles interrupted calls.
>
> QNX has no bzero() either (neither a declaration nor the function); the
> routing socket code in route.c uses it. Map it to memset().

Touches: `src/openvpn/syshead.h` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

```bash
mkdir -p build/$QNX_ARCH/openvpn && cd build/$QNX_ARCH/openvpn
CC="qcc -V$QCC_TARGET -D_QNX_SOURCE" CXX="q++ -V${QCC_TARGET}_cxx -D_QNX_SOURCE" \
CPP="$QNX_HOST/usr/bin/$QNX_TRIPLE-gcc -E" \
CPPFLAGS="-D_QNX_SOURCE -I$STAGE/usr/local/include -I$QNX_TARGET/usr/include" \
CFLAGS="$CPPFLAGS" CXXFLAGS="$CPPFLAGS" \
LDFLAGS="-L$STAGE/usr/local/lib -Wl,-rpath-link,$STAGE/usr/local/lib \
         -lsocket -lm -leventfd -lepoll -lsignalfd -ltimerfd -lfsnotify" \
IFCONFIG=/sbin/ifconfig \
ROUTE=/sbin/route \
ac_cv_prog_RST2MAN= \
ac_cv_prog_RST2HTML= \
ac_cv_prog_GIT= \
$OLDPWD/src/openvpn/configure --host=$QNX_TRIPLE --prefix=/usr/local \
    --with-crypto-library=openssl \
    --enable-lzo \
    --enable-lz4 \
    --disable-dco \
    --disable-plugin-auth-pam \
    --enable-plugin-down-root \
    --disable-unit-tests \
    --disable-systemd \
    --disable-selinux \
    --disable-pkcs11
make -j$(nproc)
make DESTDIR=$STAGE install
cd -
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- openvpn: the OpenVPN 2 daemon -- an SSL/TLS virtual private network over UDP or TCP, as a client or a server, with routed (tun) and bridged (tap) tunnels. QNX 8's network stack (io-sock) is FreeBSD's, with FreeBSD's tun(4) and tap(4) devices, ifconfig and route: patches/0001 makes QNX a target that is built with OpenVPN's FreeBSD code (tunnel device, addresses, routes, default gateway through the routing socket). Opening the tunnel device and configuring addresses and routes need root.
- openssl: TLS and the data channel ciphers. lzo, lz4: the --compress / --comp-lzo algorithms (kept for peers that still send compressed packets).
- --disable-dco: data channel offload is a kernel module (ovpn on Linux, if_ovpn on FreeBSD) that io-sock does not have; the data channel runs in the daemon. --disable-plugin-auth-pam: QNX's PAM comes with the SDP and its configuration (as in cyrus-sasl, not linked). The down-root plugin is built. --disable-unit-tests: they need cmocka and run on the build machine. No PKCS#11 (pkcs11-helper is not ported), no systemd, no SELinux.
- IFCONFIG, ROUTE: configure looks for the programs on the build machine and compiles the paths it finds into openvpn; on QNX both are in /sbin. rst2man/rst2html: not looked for, so that the manual pages the release tarball ships are installed whatever the build machine has. git: not looked for either. With it, a source tree that happens to lie inside some git checkout gets that checkout's branch and commit in "openvpn --version"; this is the release tarball.
- patches/0001 changes configure.ac together with the generated configure and config.h.in: give the generated files the newer time stamp, so that make does not run autoconf and automake again.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH openvpn`.

### 5. What it installs

15 files under `/usr/local`, 1 programs, 2 headers.

```
/usr/local/sbin/openvpn
```

The complete list is `stage/<arch>/.manifest/openvpn` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa openvpn
ls dists/8.0/*/ | grep '^openvpn-'
```

This writes `openvpn-<ver>-r0.tar.gz` (run time) and `openvpn-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add openvpn
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/openvpn-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/openvpn-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_openvpn`](../../tests/src/) links openvpn the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-openvpn`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-openvpn
/usr/local/bin/qnx-port-tests/test_openvpn
```

```
== openvpn ==
  ok   ...
PASS openvpn
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_openvpn` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_openvpn`](../../tests/src/) -- a program linked against openvpn the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - --version: …
   - built with LZO and LZ4 compression
   - --help: the usage text (… lines)
   - --show-ciphers: AES-256-GCM, AES-128-GCM, CHACHA20-POLY1305
   - --show-digests: SHA256 256 bit, SHA512 512 bit
   - --show-tls: TLS_AES_256_GCM_SHA384, TLS_CHACHA20_POLY1305_SHA256
   - --show-curves: prime256v1, secp384r1
   - --test-crypto --cipher …: self-test SUCCEEDED
   - --genkey tls-auth: static key V1, 16 lines of 32 hex digits (2048 bit)
   - a second key differs from the first
   - --genkey tls-crypt-v2-server
   - --genkey tls-crypt-v2-client, wrapped with the server key
   - an unknown option: \
   - certificates for both peers made with openssl (EC P-256, self-signed)
   - server: Initialization Sequence Completed
   - client: Initialization Sequence Completed
   - each side names the other: Peer Connection Initiated with [AF_INET]127.0.0.1:<port>
   - ….*/\1/p' cli.log | head -n 1)
   - data channel on both sides: cipher 'AES-256-GCM'
   - 3 seconds later both peers still run: no TLS, decrypt or timeout errors
   - the client ends on SIGTERM: process exiting
   - a wrong pinned fingerprint: certificate hash verification failed, no tunnel

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | openvpn 2.7.10-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/openvpn-2.7.10-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | openvpn 2.7.10-r1 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/openvpn-2.7.10-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | openvpn 2.7.10-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/openvpn-2.7.10-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | openvpn 2.7.10-r1 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/openvpn-2.7.10-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **2.7.10**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add openvpn=<version>`), sources in `ported/openvpn/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates openvpn`; port one with `scripts/port-update openvpn`.

<details><summary>recipe.sh</summary>

```bash
# openvpn: the OpenVPN 2 daemon -- an SSL/TLS virtual private network over
# UDP or TCP, as a client or a server, with routed (tun) and bridged (tap)
# tunnels.
# QNX 8's network stack (io-sock) is FreeBSD's, with FreeBSD's tun(4) and
# tap(4) devices, ifconfig and route: patches/0001 makes QNX a target that
# is built with OpenVPN's FreeBSD code (tunnel device, addresses, routes,
# default gateway through the routing socket). Opening the tunnel device and
# configuring addresses and routes need root.
VERSION=2.7.10
TARBALL=https://github.com/OpenVPN/openvpn/releases/download/v2.7.10/openvpn-2.7.10.tar.gz
SHA256=0584613ade97a5ab67bf3e7b99feaaf6a70d50f8a2600a66cc32ed2458d64d63
# openssl: TLS and the data channel ciphers. lzo, lz4: the --compress /
# --comp-lzo algorithms (kept for peers that still send compressed packets).
DEPS="openssl lzo lz4"
BUILDSYS=autotools
# --disable-dco: data channel offload is a kernel module (ovpn on Linux,
# if_ovpn on FreeBSD) that io-sock does not have; the data channel runs in
# the daemon. --disable-plugin-auth-pam: QNX's PAM comes with the SDP and
# its configuration (as in cyrus-sasl, not linked). The down-root plugin is
# built. --disable-unit-tests: they need cmocka and run on the build machine.
# No PKCS#11 (pkcs11-helper is not ported), no systemd, no SELinux.
CONF_ARGS_EXTRA=( --with-crypto-library=openssl --enable-lzo --enable-lz4
                  --disable-dco --disable-plugin-auth-pam --enable-plugin-down-root
                  --disable-unit-tests --disable-systemd --disable-selinux --disable-pkcs11 )
# IFCONFIG, ROUTE: configure looks for the programs on the build machine and
# compiles the paths it finds into openvpn; on QNX both are in /sbin.
# rst2man/rst2html: not looked for, so that the manual pages the release
# tarball ships are installed whatever the build machine has.
# git: not looked for either. With it, a source tree that happens to lie
# inside some git checkout gets that checkout's branch and commit in
# "openvpn --version"; this is the release tarball.
CONF_ENV=( IFCONFIG=/sbin/ifconfig ROUTE=/sbin/route
           ac_cv_prog_RST2MAN= ac_cv_prog_RST2HTML= ac_cv_prog_GIT= )
# patches/0001 changes configure.ac together with the generated configure
# and config.h.in: give the generated files the newer time stamp, so that
# make does not run autoconf and automake again.
do_patch() {
  sleep 1
  touch "$SRCROOT"/aclocal.m4
  sleep 1
  touch "$SRCROOT"/configure "$SRCROOT"/config.h.in
  find "$SRCROOT" -name Makefile.in -exec touch {} +
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
