# socat 1.8.1.3

> Multipurpose relay for binary protocols (SOcket CAT)

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | http://www.dest-unreach.org/socat/download/socat-1.8.1.3.tar.gz |
| SHA-256 | `06602ffd591e98c75b3dc1d66f0f19136cc666b0b2d95caad987d6ab2cb28097` |
| Build system | GNU Autotools |
| QNX patches | 3 |
| Build dependencies | [`openssl`](../openssl/) [`readline`](../readline/) |
| Run-time dependencies | [`openssl`](../openssl/) [`readline`](../readline/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_socat`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `socat` (programs, shared libraries, run-time data) and `socat-dev` (headers, pkg-config/CMake files, static libraries; needs `socat`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`socat`](https://openqnx.github.io/oss/package/x86_64/socat.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/socat.html)) · [`socat-dev`](https://openqnx.github.io/oss/package/x86_64/socat-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/socat-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add socat` (dependencies come along); one version: `apk add socat=<version>` | `apk del socat` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install socat` (dependencies first) | `oss-get remove socat` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`socat-dev` the same way, by its own name (`apk add socat-dev`, `oss-get install socat-dev`, by hand with its own file and list `socat-dev.list`); remove it before `socat`, which it needs.

```sh
# on the QNX target, as root
apk add socat socat-dev
apk add qnx-test-socat && /usr/local/bin/qnx-port-tests/test_socat    # its on-target test, from tests-8.0.6-<arch>-s-z
apk del socat socat-dev qnx-test-socat
```

By hand (B-2), from the release `packages-8.0.6-<arch>-s-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-s-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/socat.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/socat.list
rm var/lib/manual/socat.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild socat` performs exactly the same steps (2–5) in one command.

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
./scripts/qnxbuild openssl readline
```

<details><summary>Full build chain (3)</summary>

[`ncurses`](../ncurses/) [`openssl`](../openssl/) [`readline`](../readline/)
</details>

### 2. Get the upstream source

```bash
URL=http://www.dest-unreach.org/socat/download/socat-1.8.1.3.tar.gz
mkdir -p dist src/socat
curl -fL -o dist/$(basename $URL) $URL
echo "06602ffd591e98c75b3dc1d66f0f19136cc666b0b2d95caad987d6ab2cb28097  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/socat --strip-components=1
```

### 3. Apply the QNX patches

3 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/socat < ports/socat/patches/0001-termios-flusho-optional.patch
patch -p1 -d src/socat < ports/socat/patches/0002-install-scripts-from-srcdir.patch
patch -p1 -d src/socat < ports/socat/patches/0003-openssl-4-asn1-string-accessors.patch
```

**[`0001-termios-flusho-optional.patch`](patches/0001-termios-flusho-optional.patch)** — Only offer the flusho termios option where FLUSHO exists.

> QNX's <termios.h> has no FLUSHO local mode flag (nor ECHOPRT and PENDIN,
> which socat already guards). Leave the "flusho" termios option out where the
> flag does not exist, the way socat handles the other optional flags.

Touches: `xioopts.c`, `xio-termios.c` · Upstream status: QNX-specific

**[`0002-install-scripts-from-srcdir.patch`](patches/0002-install-scripts-from-srcdir.patch)** — Install the helper scripts from the source directory.

> The install rule took socat-chain.sh, socat-mux.sh and socat-broker.sh from
> the current directory, which is the build directory in an out-of-tree
> (VPATH) build such as this one: "cannot stat 'socat-chain.sh'". They are
> sources; take them from $(srcdir), as the rule already does for the manual.

Touches: `Makefile.in` · Upstream status: Pending

**[`0003-openssl-4-asn1-string-accessors.patch`](patches/0003-openssl-4-asn1-string-accessors.patch)** — xio-openssl: read the IP address SAN through ASN1_STRING accessors

> OpenSSL 4.0 made ASN1_STRING opaque, so reading the iPAddress
> subjectAltName's ->data and ->length fails to compile ("invalid use of
> incomplete typedef 'ASN1_OCTET_STRING'"). Use ASN1_STRING_get0_data() and
> ASN1_STRING_length(), which exist since OpenSSL 1.1.0.
>
> ---

Touches: `xio-openssl.c` · Upstream status: Pending

### 4. Configure, build and install into the staging tree

```bash
mkdir -p build/$QNX_ARCH/socat && cd build/$QNX_ARCH/socat
CC="qcc -V$QCC_TARGET -D_QNX_SOURCE" CXX="q++ -V${QCC_TARGET}_cxx -D_QNX_SOURCE" \
CPP="$QNX_HOST/usr/bin/$QNX_TRIPLE-gcc -E" \
CPPFLAGS="-D_QNX_SOURCE -I$STAGE/usr/local/include -I$QNX_TARGET/usr/include" \
CFLAGS="$CPPFLAGS" CXXFLAGS="$CPPFLAGS" \
LDFLAGS="-L$STAGE/usr/local/lib -Wl,-rpath-link,$STAGE/usr/local/lib \
         -lsocket -lm -leventfd -lepoll -lsignalfd -ltimerfd -lfsnotify" \
LIBS=-lregex \
$OLDPWD/src/socat/configure --host=$QNX_TRIPLE --prefix=/usr/local
make -j$(nproc)
make DESTDIR=$STAGE install
cd -
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- socat: relays bytes between two addresses of almost any kind (TCP, UDP, UNIX sockets, files, pipes, ptys, programs, OpenSSL connections).
- regcomp()/regexec() (socat's address matching) are in QNX's libregex, not libc.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH socat`.

### 5. What it installs

9 files under `/usr/local`, 7 programs.

```
/usr/local/bin/filan
/usr/local/bin/procan
/usr/local/bin/socat
/usr/local/bin/socat-broker.sh
/usr/local/bin/socat-chain.sh
/usr/local/bin/socat-mux.sh
/usr/local/bin/socat1
```

The complete list is `stage/<arch>/.manifest/socat` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa socat
ls dists/8.0/*/ | grep '^socat-'
```

This writes `socat-<ver>-r0.tar.gz` (run time) and `socat-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add socat
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/socat-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/socat-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_socat`](../../tests/src/) links socat the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-socat`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-s-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-socat
/usr/local/bin/qnx-port-tests/test_socat
```

```
== socat ==
  ok   ...
PASS socat
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_socat` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_socat`](../../tests/src/) -- a program linked against socat the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - socat -V: version 1.8.1.3
   - built with OpenSSL
   - built with readline
   - TCP relay through tr: HELLO FROM QNX
   - 1 MiB file through TCP: identical
   - UNIX socket relay through tr (rot13): nopqrs
   - UDP: 3 datagrams received in order
   - OpenSSL: verified TLS connection (pinned certificate), TLS SECRET
   - OpenSSL: a wrong commonname is refused
   - EXEC:cat on a pseudo-terminal
   - procan: reports the process id
   - filan: fd 0 (/dev/null) is a character device

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | socat 1.8.0.3-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/socat-1.8.0.3-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | socat 1.8.0.3-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/aarch64le/socat-1.8.0.3-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | socat 1.8.1.3-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/socat-1.8.1.3-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | socat 1.8.1.3-r1 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/socat-1.8.1.3-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | socat 1.8.1.3-r2 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/socat-1.8.1.3-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | socat 1.8.1.3-r3 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/socat-1.8.1.3-r3.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | socat 1.8.1.3-r4 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/socat-1.8.1.3-r4.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | socat 1.8.0.3-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/socat-1.8.0.3-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | socat 1.8.0.3-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/x86_64/socat-1.8.0.3-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | socat 1.8.1.3-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/socat-1.8.1.3-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | socat 1.8.1.3-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/socat-1.8.1.3-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | socat 1.8.1.3-r2 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/socat-1.8.1.3-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | socat 1.8.1.3-r3 | ✅ PASS | 2026-12-23 | [log](../../tests/logs/8.0.6/x86_64/socat-1.8.1.3-r3.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | socat 1.8.1.3-r4 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/socat-1.8.1.3-r4.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.8.1.3**. Kept from earlier: `1.8.0.3` ([recipe and patches](versions/1.8.0.3/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add socat=<version>`), sources in `ported/socat/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates socat`; port one with `scripts/port-update socat`.

<details><summary>recipe.sh</summary>

```bash
# socat: relays bytes between two addresses of almost any kind (TCP, UDP,
# UNIX sockets, files, pipes, ptys, programs, OpenSSL connections).
VERSION=1.8.1.3
TARBALL=http://www.dest-unreach.org/socat/download/socat-1.8.1.3.tar.gz
SHA256=06602ffd591e98c75b3dc1d66f0f19136cc666b0b2d95caad987d6ab2cb28097
BUILDSYS=autotools
DEPS="openssl readline"
# regcomp()/regexec() (socat's address matching) are in QNX's libregex, not
# libc.
CONF_ENV=( LIBS=-lregex )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
