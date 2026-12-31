# nload 0.7.4

> Graphs of the traffic of the network interfaces in the terminal

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/rolandriegel/nload.git (tag `v0.7.4`) |
| Build system | GNU Autotools |
| QNX patches | 2 |
| Build dependencies | [`ncurses`](../ncurses/) |
| Run-time dependencies | [`ncurses`](../ncurses/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_nload`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `nload` (programs, shared libraries, run-time data) and `nload-dev` (headers, pkg-config/CMake files, static libraries; needs `nload`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`nload`](https://openqnx.github.io/oss/package/x86_64/nload.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/nload.html)) · [`nload-dev`](https://openqnx.github.io/oss/package/x86_64/nload-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/nload-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add nload` (dependencies come along); one version: `apk add nload=<version>` | `apk del nload` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install nload` (dependencies first) | `oss-get remove nload` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`nload-dev` the same way, by its own name (`apk add nload-dev`, `oss-get install nload-dev`, by hand with its own file and list `nload-dev.list`); remove it before `nload`, which it needs.

```sh
# on the QNX target, as root
apk add nload nload-dev
apk add qnx-test-nload && /usr/local/bin/qnx-port-tests/test_nload    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del nload nload-dev qnx-test-nload
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/nload.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/nload.list
rm var/lib/manual/nload.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild nload` performs exactly the same steps (2–5) in one command.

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
./scripts/qnxbuild ncurses
```

### 2. Get the upstream source

```bash
git clone --depth 1 -b v0.7.4 --recurse-submodules --shallow-submodules \
    https://github.com/rolandriegel/nload.git src/nload
```

### 3. Apply the QNX patches

2 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/nload < ports/nload/patches/0001-qnx-bsd-reader.patch
patch -p1 -d src/nload < ports/nload/patches/0002-three-letter-device-names.patch
```

**[`0001-qnx-bsd-reader.patch`](patches/0001-qnx-bsd-reader.patch)** — Read the interfaces with the BSD sysctl reader on QNX

> QNX's io-sock is FreeBSD's network stack: sysctl(NET_RT_IFLIST) returns the
> same if_msghdr records, with 64-bit counters. Two corrections to the reader:
> the name in sockaddr_dl is not null-terminated (the link level address follows
> it, so a name could carry bytes of the MAC address), and a name was compared
> over the record's length only, so vtnet10 was given the counters of vtnet1.

Touches: `configure.in`, `src/devreader-bsd.cpp` · Upstream status: Pending

**[`0002-three-letter-device-names.patch`](patches/0002-three-letter-device-names.patch)** — Accept interface names of three letters

> A list of devices that ends in " all" is reduced to "all". The check compares
> find(" all") with length - 4, and for a value of three characters both are
> string::npos: "nload lo0" (or re0, wm0) showed every interface instead of the
> one asked for.

Touches: `src/settingfilter.cpp` · Upstream status: Pending

### 4. Configure, build and install into the staging tree

```bash
# A git checkout has no ./configure yet
( cd src/nload && if [ -f autogen.sh ]; then NOCONFIGURE=1 ./autogen.sh; else autoreconf -fi; fi )
mkdir -p build/$QNX_ARCH/nload && cd build/$QNX_ARCH/nload
CC="qcc -V$QCC_TARGET -D_QNX_SOURCE" CXX="q++ -V${QCC_TARGET}_cxx -D_QNX_SOURCE" \
CPP="$QNX_HOST/usr/bin/$QNX_TRIPLE-gcc -E" \
CPPFLAGS="-D_QNX_SOURCE -I$STAGE/usr/local/include -I$QNX_TARGET/usr/include" \
CFLAGS="$CPPFLAGS" CXXFLAGS="$CPPFLAGS" \
LDFLAGS="-L$STAGE/usr/local/lib -Wl,-rpath-link,$STAGE/usr/local/lib \
         -lsocket -lm -leventfd -lepoll -lsignalfd -ltimerfd -lfsnotify" \
CPPFLAGS="-D_QNX_SOURCE -I$STAGE$PREFIX/include/ncursesw -I$STAGE$PREFIX/include -I$QNX_TARGET/usr/include" \
ac_cv_func_malloc_0_nonnull=yes \
$OLDPWD/src/nload/configure --host=$QNX_TRIPLE --prefix=/usr/local
make -j$(nproc)
make DESTDIR=$STAGE install
cd -
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- nload: incoming and outgoing traffic of the network interfaces as graphs in the terminal, with current, average, minimum, maximum and total values.
- The manual page is generated in the build directory, but installed from the source directory; gzip -n leaves the build time out of it.
- AC_FUNC_MALLOC runs a program; a cross build cannot, and the "no" it then assumes replaces malloc() by an rpl_malloc() that nload does not have. The headers of the ncurses this links with are in include/ncursesw. Without that directory the SDP's own <curses.h> is found, whose structures are of another size.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH nload`.

### 5. What it installs

2 files under `/usr/local`, 1 programs.

```
/usr/local/bin/nload
```

The complete list is `stage/<arch>/.manifest/nload` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa nload
ls dists/8.0/*/ | grep '^nload-'
```

This writes `nload-<ver>-r0.tar.gz` (run time) and `nload-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add nload
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/nload-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/nload-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_nload`](../../tests/src/) links nload the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-nload`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-nload
/usr/local/bin/qnx-port-tests/test_nload
```

```
== nload ==
  ok   ...
PASS nload
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_nload` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_nload`](../../tests/src/) -- a program linked against nload the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - Device lo0
   - incoming and outgoing
   - totals above zero
   - q ends it
   - an interface that does not exist is not shown

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | nload 0.7.4-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/nload-0.7.4-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | nload 0.7.4-r1 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/aarch64le/nload-0.7.4-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | nload 0.7.4-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/nload-0.7.4-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | nload 0.7.4-r1 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/nload-0.7.4-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **0.7.4**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add nload=<version>`), sources in `ported/nload/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates nload`; port one with `scripts/port-update nload`.

<details><summary>recipe.sh</summary>

```bash
# nload: incoming and outgoing traffic of the network interfaces as graphs in
# the terminal, with current, average, minimum, maximum and total values.
VERSION=0.7.4; GIT=https://github.com/rolandriegel/nload.git; REF=v0.7.4
DEPS="ncurses"
BUILDSYS=autotools
# The manual page is generated in the build directory, but installed from the
# source directory; gzip -n leaves the build time out of it.
do_patch() {
  cd "$SRCROOT" && \
  sed -i -e 's|\$(top_srcdir)/docs/\$(PACKAGE).1|$(top_builddir)/docs/$(PACKAGE).1|' \
         -e 's|gzip -f|gzip -nf|' docs/Makefile.am && autoreconf -fi
}
# AC_FUNC_MALLOC runs a program; a cross build cannot, and the "no" it then
# assumes replaces malloc() by an rpl_malloc() that nload does not have.
#
# The headers of the ncurses this links with are in include/ncursesw. Without
# that directory the SDP's own <curses.h> is found, whose structures are of
# another size.
CONF_ENV=( CPPFLAGS="-D_QNX_SOURCE -I$STAGE$PREFIX/include/ncursesw -I$STAGE$PREFIX/include -I$QNX_TARGET/usr/include" ac_cv_func_malloc_0_nonnull=yes )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
