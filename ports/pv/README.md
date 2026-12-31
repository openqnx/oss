# pv 1.12.7

> Monitor the progress of data through a pipe

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://www.ivarch.com/s/pv-1.12.7.tar.gz |
| SHA-256 | `5326ed7ee95ef18039390c0b17891ac28985ac7c7a4235070fab767c1fe37bd8` |
| Build system | GNU Autotools |
| QNX patches | 0 |
| Build dependencies | [`ncurses`](../ncurses/) |
| Run-time dependencies | [`ncurses`](../ncurses/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_pv`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `pv` (programs, shared libraries, run-time data) and `pv-dev` (headers, pkg-config/CMake files, static libraries; needs `pv`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`pv`](https://openqnx.github.io/oss/package/x86_64/pv.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/pv.html)) · [`pv-dev`](https://openqnx.github.io/oss/package/x86_64/pv-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/pv-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add pv` (dependencies come along); one version: `apk add pv=<version>` | `apk del pv` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install pv` (dependencies first) | `oss-get remove pv` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`pv-dev` the same way, by its own name (`apk add pv-dev`, `oss-get install pv-dev`, by hand with its own file and list `pv-dev.list`); remove it before `pv`, which it needs.

```sh
# on the QNX target, as root
apk add pv pv-dev
apk add qnx-test-pv && /usr/local/bin/qnx-port-tests/test_pv    # its on-target test, from tests-8.0.6-<arch>-p
apk del pv pv-dev qnx-test-pv
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/pv.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/pv.list
rm var/lib/manual/pv.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild pv` performs exactly the same steps (2–5) in one command.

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
URL=https://www.ivarch.com/s/pv-1.12.7.tar.gz
mkdir -p dist src/pv
curl -fL -o dist/$(basename $URL) $URL
echo "5326ed7ee95ef18039390c0b17891ac28985ac7c7a4235070fab767c1fe37bd8  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/pv --strip-components=1
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

```bash
mkdir -p build/$QNX_ARCH/pv && cd build/$QNX_ARCH/pv
CC="qcc -V$QCC_TARGET -D_QNX_SOURCE" CXX="q++ -V${QCC_TARGET}_cxx -D_QNX_SOURCE" \
CPP="$QNX_HOST/usr/bin/$QNX_TRIPLE-gcc -E" \
CPPFLAGS="-D_QNX_SOURCE -I$STAGE/usr/local/include -I$QNX_TARGET/usr/include" \
CFLAGS="$CPPFLAGS" CXXFLAGS="$CPPFLAGS" \
LDFLAGS="-L$STAGE/usr/local/lib -Wl,-rpath-link,$STAGE/usr/local/lib \
         -lsocket -lm -leventfd -lepoll -lsignalfd -ltimerfd -lfsnotify" \
CPPFLAGS="-D_QNX_SOURCE -I$STAGE$PREFIX/include/ncursesw -I$STAGE$PREFIX/include -I$QNX_TARGET/usr/include" \
$OLDPWD/src/pv/configure --host=$QNX_TRIPLE --prefix=/usr/local \
    --disable-nls
make -j$(nproc)
make DESTDIR=$STAGE install
cd -
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- pv: shows the progress of data through a pipe (amount, rate, time left), and can limit the rate or count lines. -d/--watchfd, which follows the descriptors of another process, reads Linux's /proc/<pid>/fdinfo; QNX has nothing like it.
- The headers of the ncurses this links with are in include/ncursesw; without that directory the SDP's own <term.h> is found, of another ncurses.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH pv`.

### 5. What it installs

9 files under `/usr/local`, 1 programs.

```
/usr/local/bin/pv
```

The complete list is `stage/<arch>/.manifest/pv` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa pv
ls dists/8.0/*/ | grep '^pv-'
```

This writes `pv-<ver>-r0.tar.gz` (run time) and `pv-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add pv
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/pv-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/pv-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_pv`](../../tests/src/) links pv the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-pv`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-p`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-pv
/usr/local/bin/qnx-port-tests/test_pv
```

```
== pv ==
  ok   ...
PASS pv
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_pv` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_pv`](../../tests/src/) -- a program linked against pv the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - --version
   - --help
   - copies a file unchanged
   - copies a pipe unchanged
   - numeric progress ends at 100
   - 200000 bytes counted
   - 20000 lines counted
   - half of the size given with -s is 50 %
   - rate limit: data unchanged
   - rate limit
   - a missing file is an error

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | pv 1.12.7-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/aarch64le/pv-1.12.7-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | pv 1.12.7-r0 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/pv-1.12.7-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | pv 1.12.7-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/pv-1.12.7-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | pv 1.12.7-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/pv-1.12.7-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.12.7**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add pv=<version>`), sources in `ported/pv/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates pv`; port one with `scripts/port-update pv`.

<details><summary>recipe.sh</summary>

```bash
# pv: shows the progress of data through a pipe (amount, rate, time left), and
# can limit the rate or count lines.
# -d/--watchfd, which follows the descriptors of another process, reads
# Linux's /proc/<pid>/fdinfo; QNX has nothing like it.
VERSION=1.12.7
TARBALL=https://www.ivarch.com/s/pv-1.12.7.tar.gz
SHA256=5326ed7ee95ef18039390c0b17891ac28985ac7c7a4235070fab767c1fe37bd8
DEPS="ncurses"
BUILDSYS=autotools
# The headers of the ncurses this links with are in include/ncursesw; without
# that directory the SDP's own <term.h> is found, of another ncurses.
CONF_ENV=( CPPFLAGS="-D_QNX_SOURCE -I$STAGE$PREFIX/include/ncursesw -I$STAGE$PREFIX/include -I$QNX_TARGET/usr/include" )
CONF_ARGS_EXTRA=( --disable-nls )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
