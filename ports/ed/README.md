# ed 1.22.6

> GNU ed, the POSIX line-oriented text editor

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://ftp.gnu.org/gnu/ed/ed-1.22.6.tar.lz |
| SHA-256 | `3f33b22135219c39c3c695f7b7171c2567d3e2a17c798c0a90607320cbb268f2` |
| Build system | GNU Autotools |
| QNX patches | 0 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_cli_tools`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `ed` (programs, shared libraries, run-time data) and `ed-dev` (headers, pkg-config/CMake files, static libraries; needs `ed`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`ed`](https://openqnx.github.io/oss/package/x86_64/ed.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/ed.html)) · [`ed-dev`](https://openqnx.github.io/oss/package/x86_64/ed-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/ed-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add ed` (dependencies come along); one version: `apk add ed=<version>` | `apk del ed` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install ed` (dependencies first) | `oss-get remove ed` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`ed-dev` the same way, by its own name (`apk add ed-dev`, `oss-get install ed-dev`, by hand with its own file and list `ed-dev.list`); remove it before `ed`, which it needs.

```sh
# on the QNX target, as root
apk add ed ed-dev
apk add qnx-test-cli-tools && /usr/local/bin/qnx-port-tests/test_cli_tools    # its on-target test, from tests-8.0.6-<arch>
apk del ed ed-dev qnx-test-cli-tools
```

By hand (B-2), from the release `packages-8.0.6-<arch>`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/ed.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/ed.list
rm var/lib/manual/ed.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild ed` performs exactly the same steps (2–5) in one command.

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
URL=https://ftp.gnu.org/gnu/ed/ed-1.22.6.tar.lz
mkdir -p dist src/ed
curl -fL -o dist/$(basename $URL) $URL
echo "3f33b22135219c39c3c695f7b7171c2567d3e2a17c798c0a90607320cbb268f2  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/ed --strip-components=1
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

```bash
mkdir -p build/$QNX_ARCH/ed && cd build/$QNX_ARCH/ed
CC="qcc -V$QCC_TARGET -D_QNX_SOURCE" CXX="q++ -V${QCC_TARGET}_cxx -D_QNX_SOURCE" \
CPP="$QNX_HOST/usr/bin/$QNX_TRIPLE-gcc -E" \
CPPFLAGS="-D_QNX_SOURCE -I$STAGE/usr/local/include -I$QNX_TARGET/usr/include" \
CFLAGS="$CPPFLAGS" CXXFLAGS="$CPPFLAGS" \
LDFLAGS="-L$STAGE/usr/local/lib -Wl,-rpath-link,$STAGE/usr/local/lib \
         -lsocket -lm -leventfd -lepoll -lsignalfd -ltimerfd -lfsnotify" \
$OLDPWD/src/ed/configure --host=$QNX_TRIPLE --prefix=/usr/local \
    CC="qcc -V$QCC_TARGET" \
    CFLAGS="-O2 -D_QNX_SOURCE" \
    LDFLAGS="-lregex"
make -j$(nproc)
make DESTDIR=$STAGE install
cd -
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- ed: the POSIX line editor (scripts and the shell's fc use it; QNX ships it too).
- Its own configure (not autoconf) ignores --host and the environment and takes the compiler as CC=...: without it, it built ed for the build machine (a Linux executable, for both architectures). POSIX regcomp/regexec live in libregex on QNX.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH ed`.

### 5. What it installs

5 files under `/usr/local`, 2 programs.

```
/usr/local/bin/ed
/usr/local/bin/red
```

The complete list is `stage/<arch>/.manifest/ed` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa ed
ls dists/8.0/*/ | grep '^ed-'
```

This writes `ed-<ver>-r0.tar.gz` (run time) and `ed-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add ed
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/ed-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/ed-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_cli_tools`](../../tests/src/) links ed the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-cli-tools`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-cli-tools
/usr/local/bin/qnx-port-tests/test_cli_tools
```

```
== ed ==
  ok   ...
PASS ed
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_cli_tools` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_cli_tools`](../../tests/src/) -- a program linked against ed the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - ed: substitute and append
   - patch: hunk applied
   - patch -R: reversed
   - lzip: compressed (… -> … bytes, LZIP magic)
   - lzip -t: integrity
   - lzip -d: identical
   - wget: … (… bytes, gzip)

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | ed 1.22.5-r1 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/ed-1.22.5-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | lzip 1.26-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/lzip-1.26-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | patch 2.8-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/patch-2.8-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | wget 1.25.0-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/wget-1.25.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ed 1.22.5-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/aarch64le/ed-1.22.5-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | patch 2.8-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/aarch64le/patch-2.8-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | wget 1.25.0-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/aarch64le/wget-1.25.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ed 1.22.6-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/aarch64le/ed-1.22.6-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | lzip 1.26-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/aarch64le/lzip-1.26-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | patch 2.8.1-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/aarch64le/patch-2.8.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | wget 1.25.0-r1 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/wget-1.25.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | patch 2.8.1-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/aarch64le/patch-2.8.1-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | wget 1.25.0-r2 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/wget-1.25.0-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | wget 1.25.0-r3 | ✅ PASS | 2026-12-07 | [log](../../tests/logs/8.0.6/aarch64le/wget-1.25.0-r3.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ed 1.22.6-r1 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/ed-1.22.6-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | lzip 1.26-r1 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/lzip-1.26-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | patch 2.8.1-r2 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/patch-2.8.1-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | wget 1.25.0-r4 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/wget-1.25.0-r4.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | wget 1.25.0-r5 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/wget-1.25.0-r5.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ed 1.22.6-r2 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/ed-1.22.6-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | lzip 1.26-r2 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/lzip-1.26-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | patch 2.8.1-r3 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/patch-2.8.1-r3.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | wget 1.25.0-r6 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/wget-1.25.0-r6.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | ed 1.22.5-r1 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/ed-1.22.5-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | lzip 1.26-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/lzip-1.26-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | patch 2.8-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/patch-2.8-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | wget 1.25.0-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/wget-1.25.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ed 1.22.5-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/x86_64/ed-1.22.5-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | patch 2.8-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/x86_64/patch-2.8-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | wget 1.25.0-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/x86_64/wget-1.25.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ed 1.22.6-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/ed-1.22.6-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | lzip 1.26-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/lzip-1.26-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | patch 2.8.1-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/patch-2.8.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | wget 1.25.0-r1 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/wget-1.25.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | patch 2.8.1-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/patch-2.8.1-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | wget 1.25.0-r2 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/wget-1.25.0-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | wget 1.25.0-r3 | ✅ PASS | 2026-12-07 | [log](../../tests/logs/8.0.6/x86_64/wget-1.25.0-r3.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ed 1.22.6-r1 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/ed-1.22.6-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | lzip 1.26-r1 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/lzip-1.26-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | patch 2.8.1-r2 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/patch-2.8.1-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | wget 1.25.0-r4 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/wget-1.25.0-r4.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | wget 1.25.0-r5 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/x86_64/wget-1.25.0-r5.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ed 1.22.6-r2 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/ed-1.22.6-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | wget 1.25.0-r6 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/wget-1.25.0-r6.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | lzip 1.26-r2 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/lzip-1.26-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | patch 2.8.1-r3 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/patch-2.8.1-r3.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.22.6**. Kept from earlier: `1.22.5` ([recipe and patches](versions/1.22.5/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add ed=<version>`), sources in `ported/ed/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates ed`; port one with `scripts/port-update ed`.

<details><summary>recipe.sh</summary>

```bash
# ed: the POSIX line editor (scripts and the shell's fc use it; QNX ships it too).
VERSION=1.22.6
TARBALL=https://ftp.gnu.org/gnu/ed/ed-1.22.6.tar.lz
SHA256=3f33b22135219c39c3c695f7b7171c2567d3e2a17c798c0a90607320cbb268f2
DEPS=""
BUILDSYS=autotools
# Its own configure (not autoconf) ignores --host and the environment and
# takes the compiler as CC=...: without it, it built ed for the build machine
# (a Linux executable, for both architectures).
# POSIX regcomp/regexec live in libregex on QNX.
CONF_ARGS_EXTRA=( CC="qcc -V$QCC_TARGET" CFLAGS="-O2 -D_QNX_SOURCE" LDFLAGS="-lregex" )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
