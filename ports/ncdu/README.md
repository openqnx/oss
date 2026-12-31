# ncdu 1.22

> Disk usage analyzer with an ncurses interface

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://dev.yorhel.nl/download/ncdu-1.22.tar.gz |
| SHA-256 | `0ad6c096dc04d5120581104760c01b8f4e97d4191d6c9ef79654fa3c691a176b` |
| Build system | GNU Autotools |
| QNX patches | 0 |
| Build dependencies | [`ncurses`](../ncurses/) |
| Run-time dependencies | [`ncurses`](../ncurses/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_ncdu`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `ncdu` (programs, shared libraries, run-time data) and `ncdu-dev` (headers, pkg-config/CMake files, static libraries; needs `ncdu`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`ncdu`](https://openqnx.github.io/oss/package/x86_64/ncdu.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/ncdu.html)) · [`ncdu-dev`](https://openqnx.github.io/oss/package/x86_64/ncdu-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/ncdu-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add ncdu` (dependencies come along); one version: `apk add ncdu=<version>` | `apk del ncdu` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install ncdu` (dependencies first) | `oss-get remove ncdu` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`ncdu-dev` the same way, by its own name (`apk add ncdu-dev`, `oss-get install ncdu-dev`, by hand with its own file and list `ncdu-dev.list`); remove it before `ncdu`, which it needs.

```sh
# on the QNX target, as root
apk add ncdu ncdu-dev
apk add qnx-test-ncdu && /usr/local/bin/qnx-port-tests/test_ncdu    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del ncdu ncdu-dev qnx-test-ncdu
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/ncdu.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/ncdu.list
rm var/lib/manual/ncdu.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild ncdu` performs exactly the same steps (2–5) in one command.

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
URL=https://dev.yorhel.nl/download/ncdu-1.22.tar.gz
mkdir -p dist src/ncdu
curl -fL -o dist/$(basename $URL) $URL
echo "0ad6c096dc04d5120581104760c01b8f4e97d4191d6c9ef79654fa3c691a176b  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/ncdu --strip-components=1
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

```bash
mkdir -p build/$QNX_ARCH/ncdu && cd build/$QNX_ARCH/ncdu
CC="qcc -V$QCC_TARGET -D_QNX_SOURCE" CXX="q++ -V${QCC_TARGET}_cxx -D_QNX_SOURCE" \
CPP="$QNX_HOST/usr/bin/$QNX_TRIPLE-gcc -E" \
CPPFLAGS="-D_QNX_SOURCE -I$STAGE/usr/local/include -I$QNX_TARGET/usr/include" \
CFLAGS="$CPPFLAGS" CXXFLAGS="$CPPFLAGS" \
LDFLAGS="-L$STAGE/usr/local/lib -Wl,-rpath-link,$STAGE/usr/local/lib \
         -lsocket -lm -leventfd -lepoll -lsignalfd -ltimerfd -lfsnotify" \
CPPFLAGS="-D_QNX_SOURCE -DNCURSES_WIDECHAR -I$STAGE$PREFIX/include/ncursesw -I$STAGE$PREFIX/include -I$QNX_TARGET/usr/include" \
$OLDPWD/src/ncdu/configure --host=$QNX_TRIPLE --prefix=/usr/local \
    --with-ncursesw
make -j$(nproc)
make DESTDIR=$STAGE install
cd -
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- ncdu: NCurses Disk Usage -- scans a directory tree and shows what takes the space in a full-screen browser (sort, descend, delete); "-o" exports a scan as JSON and "-f" browses an exported one, so a small target can be scanned there and examined elsewhere. The 1.x series, which is C and still maintained by its author; ncdu 2.x is a rewrite in Zig, and there is no Zig compiler for QNX.
- Wide-character ncurses (UTF-8 file names).
- ncdu includes <ncurses.h> and takes only the libraries from pkg-config, not the include path. This tree's ncurses installs its headers in include/ncursesw, so the default search path would end at the SDP's own <ncurses.h> (ncurses 6.4, another ABI: non-opaque structures) while linking this tree's libncursesw.so.6. Name include/ncursesw first; automake puts CPPFLAGS before CFLAGS on the compile line.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH ncdu`.

### 5. What it installs

2 files under `/usr/local`, 1 programs.

```
/usr/local/bin/ncdu
```

The complete list is `stage/<arch>/.manifest/ncdu` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa ncdu
ls dists/8.0/*/ | grep '^ncdu-'
```

This writes `ncdu-<ver>-r0.tar.gz` (run time) and `ncdu-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add ncdu
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/ncdu-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/ncdu-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_ncdu`](../../tests/src/) links ncdu the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-ncdu`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-ncdu
/usr/local/bin/qnx-port-tests/test_ncdu
```

```
== ncdu ==
  ok   ...
PASS ncdu
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_ncdu` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_ncdu`](../../tests/src/) -- a program linked against ncdu the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - --version: …
   - --help lists -o, -f and --exclude ($(($(echo
   - its libraries load, libncursesw among them (ldd)
   - scan exported with -0 -o (…)) bytes)
   - header: format 1.2, progname ncdu, progver 1.22, a timestamp
   - the root item is the tree's absolute path
   - the export is closed (]])
   - apparent size: …
   - directories sub and deep open nested arrays
   - the empty file is listed without a size
   - the symbolic link is marked notreg
   - the hard-linked file: hlnkc with nlink 2, under both names
   - … items: the root, 2 directories and …) entries
   - -o - writes the same export to stdout
   - --exclude '*.tmp': skip.tmp is excluded by pattern, without a size
   - -e adds mode and mtime
   - -f reads the export back: the same names and sizes come out again
   - a directory that does not exist: reported (…), nothing exported

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ncdu 1.22-r0 | ✅ PASS | 2026-12-10 | [log](../../tests/logs/8.0.6/aarch64le/ncdu-1.22-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ncdu 1.22-r1 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/ncdu-1.22-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ncdu 1.22-r2 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/aarch64le/ncdu-1.22-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ncdu 1.22-r0 | ✅ PASS | 2026-12-10 | [log](../../tests/logs/8.0.6/x86_64/ncdu-1.22-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ncdu 1.22-r1 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/ncdu-1.22-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ncdu 1.22-r2 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/ncdu-1.22-r2.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.22**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add ncdu=<version>`), sources in `ported/ncdu/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates ncdu`; port one with `scripts/port-update ncdu`.

<details><summary>recipe.sh</summary>

```bash
# ncdu: NCurses Disk Usage -- scans a directory tree and shows what takes the
# space in a full-screen browser (sort, descend, delete); "-o" exports a scan
# as JSON and "-f" browses an exported one, so a small target can be scanned
# there and examined elsewhere.
# The 1.x series, which is C and still maintained by its author; ncdu 2.x is
# a rewrite in Zig, and there is no Zig compiler for QNX.
VERSION=1.22
TARBALL=https://dev.yorhel.nl/download/ncdu-1.22.tar.gz
SHA256=0ad6c096dc04d5120581104760c01b8f4e97d4191d6c9ef79654fa3c691a176b
DEPS="ncurses"
BUILDSYS=autotools
# Wide-character ncurses (UTF-8 file names).
CONF_ARGS_EXTRA=( --with-ncursesw )
# ncdu includes <ncurses.h> and takes only the libraries from pkg-config, not
# the include path. This tree's ncurses installs its headers in
# include/ncursesw, so the default search path would end at the SDP's own
# <ncurses.h> (ncurses 6.4, another ABI: non-opaque structures) while linking
# this tree's libncursesw.so.6. Name include/ncursesw first; automake puts
# CPPFLAGS before CFLAGS on the compile line.
CONF_ENV=( CPPFLAGS="-D_QNX_SOURCE -DNCURSES_WIDECHAR -I$STAGE$PREFIX/include/ncursesw -I$STAGE$PREFIX/include -I$QNX_TARGET/usr/include" )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
