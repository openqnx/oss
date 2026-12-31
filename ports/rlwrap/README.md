# rlwrap 0.48

> Line editing and history for any terminal command, with GNU readline

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/hanslub42/rlwrap/releases/download/v0.48/rlwrap-0.48.tar.gz |
| SHA-256 | `cdf69074a216a8284574dddd145dd046c904ad5330a616e0eed53c9043f2ecbc` |
| Build system | GNU Autotools |
| QNX patches | 1 |
| Build dependencies | [`readline`](../readline/) [`ncurses`](../ncurses/) |
| Run-time dependencies | [`ncurses`](../ncurses/) [`readline`](../readline/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_rlwrap`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `rlwrap` (programs, shared libraries, run-time data) and `rlwrap-dev` (headers, pkg-config/CMake files, static libraries; needs `rlwrap`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`rlwrap`](https://openqnx.github.io/oss/package/x86_64/rlwrap.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/rlwrap.html)) · [`rlwrap-dev`](https://openqnx.github.io/oss/package/x86_64/rlwrap-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/rlwrap-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add rlwrap` (dependencies come along); one version: `apk add rlwrap=<version>` | `apk del rlwrap` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install rlwrap` (dependencies first) | `oss-get remove rlwrap` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`rlwrap-dev` the same way, by its own name (`apk add rlwrap-dev`, `oss-get install rlwrap-dev`, by hand with its own file and list `rlwrap-dev.list`); remove it before `rlwrap`, which it needs.

```sh
# on the QNX target, as root
apk add rlwrap rlwrap-dev
apk add qnx-test-rlwrap && /usr/local/bin/qnx-port-tests/test_rlwrap    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del rlwrap rlwrap-dev qnx-test-rlwrap
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/rlwrap.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/rlwrap.list
rm var/lib/manual/rlwrap.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild rlwrap` performs exactly the same steps (2–5) in one command.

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
./scripts/qnxbuild readline ncurses
```

### 2. Get the upstream source

```bash
URL=https://github.com/hanslub42/rlwrap/releases/download/v0.48/rlwrap-0.48.tar.gz
mkdir -p dist src/rlwrap
curl -fL -o dist/$(basename $URL) $URL
echo "cdf69074a216a8284574dddd145dd046c904ad5330a616e0eed53c9043f2ecbc  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/rlwrap --strip-components=1
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/rlwrap < ports/rlwrap/patches/0001-qnx-openpty-header.patch
```

**[`0001-qnx-openpty-header.patch`](patches/0001-qnx-openpty-header.patch)** — ptytty: include the header that declares openpty() on QNX.

> configure finds openpty() in QNX's libc, but it is declared in <unix.h>, not
> in <pty.h>, <util.h> or <libutil.h>. Without a declaration the compiler
> assumes one from the call (NULL passed as an int, for one).

Touches: `src/ptytty.c` · Upstream status: suitable for upstream

### 4. Configure, build and install into the staging tree

```bash
mkdir -p build/$QNX_ARCH/rlwrap && cd build/$QNX_ARCH/rlwrap
CC="qcc -V$QCC_TARGET -D_QNX_SOURCE" CXX="q++ -V${QCC_TARGET}_cxx -D_QNX_SOURCE" \
CPP="$QNX_HOST/usr/bin/$QNX_TRIPLE-gcc -E" \
CPPFLAGS="-D_QNX_SOURCE -I$STAGE/usr/local/include -I$QNX_TARGET/usr/include" \
CFLAGS="$CPPFLAGS" CXXFLAGS="$CPPFLAGS" \
LDFLAGS="-L$STAGE/usr/local/lib -Wl,-rpath-link,$STAGE/usr/local/lib \
         -lsocket -lm -leventfd -lepoll -lsignalfd -ltimerfd -lfsnotify" \
LIBS="-lregex" \
CPPFLAGS="-D_QNX_SOURCE -I$STAGE$PREFIX/include/ncursesw -I$STAGE$PREFIX/include -I$QNX_TARGET/usr/include" \
$OLDPWD/src/rlwrap/configure --host=$QNX_TRIPLE --prefix=/usr/local \
    --without-libptytty
make -j$(nproc)
make DESTDIR=$STAGE install
cd -
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- rlwrap: gives any command that reads lines from the terminal the line editing, history and completion of GNU readline ("rlwrap ksh"). The filters in share/rlwrap/filters (-z) are Perl and Python programs; they need the perl or python3 package, rlwrap itself does not.
- libptytty is a library of rxvt-unicode for systems without a common way to open a pseudo terminal; openpty() is in QNX's libc.
- The headers of the ncurses this links with are in include/ncursesw; without that directory the SDP's own <curses.h> is found, of another ncurses. regexec() is in libregex.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH rlwrap`.

### 5. What it installs

39 files under `/usr/local`, 1 programs.

```
/usr/local/bin/rlwrap
```

The complete list is `stage/<arch>/.manifest/rlwrap` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa rlwrap
ls dists/8.0/*/ | grep '^rlwrap-'
```

This writes `rlwrap-<ver>-r0.tar.gz` (run time) and `rlwrap-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add rlwrap
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/rlwrap-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/rlwrap-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_rlwrap`](../../tests/src/) links rlwrap the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-rlwrap`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-rlwrap
/usr/local/bin/qnx-port-tests/test_rlwrap
```

```
== rlwrap ==
  ok   ...
PASS rlwrap
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_rlwrap` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_rlwrap`](../../tests/src/) -- a program linked against rlwrap the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - --version
   - --help
   - a line reaches the program and its answer the screen
   - a letter put in with the cursor keys
   - cursor up twice brings the first line back
   - ends with the program
   - history file
   - without a terminal it just runs the command

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | rlwrap 0.48-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/aarch64le/rlwrap-0.48-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | rlwrap 0.48-r0 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/rlwrap-0.48-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | rlwrap 0.48-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/rlwrap-0.48-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | rlwrap 0.48-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/rlwrap-0.48-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **0.48**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add rlwrap=<version>`), sources in `ported/rlwrap/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates rlwrap`; port one with `scripts/port-update rlwrap`.

<details><summary>recipe.sh</summary>

```bash
# rlwrap: gives any command that reads lines from the terminal the line
# editing, history and completion of GNU readline ("rlwrap ksh").
# The filters in share/rlwrap/filters (-z) are Perl and Python programs; they
# need the perl or python3 package, rlwrap itself does not.
VERSION=0.48
TARBALL=https://github.com/hanslub42/rlwrap/releases/download/v0.48/rlwrap-0.48.tar.gz
SHA256=cdf69074a216a8284574dddd145dd046c904ad5330a616e0eed53c9043f2ecbc
DEPS="readline ncurses"
BUILDSYS=autotools
# libptytty is a library of rxvt-unicode for systems without a common way to
# open a pseudo terminal; openpty() is in QNX's libc.
CONF_ARGS_EXTRA=( --without-libptytty )
# The headers of the ncurses this links with are in include/ncursesw; without
# that directory the SDP's own <curses.h> is found, of another ncurses.
# regexec() is in libregex.
CONF_ENV=( LIBS="-lregex" CPPFLAGS="-D_QNX_SOURCE -I$STAGE$PREFIX/include/ncursesw -I$STAGE$PREFIX/include -I$QNX_TARGET/usr/include" )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
