# cpio 2.15

> GNU cpio: copies files into and out of cpio and tar archives

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://ftp.gnu.org/gnu/cpio/cpio-2.15.tar.gz |
| SHA-256 | `efa50ef983137eefc0a02fdb51509d624b5e3295c980aa127ceee4183455499e` |
| Build system | GNU Autotools |
| QNX patches | 1 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_cpio`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `cpio` (programs, shared libraries, run-time data) and `cpio-dev` (headers, pkg-config/CMake files, static libraries; needs `cpio`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`cpio`](https://openqnx.github.io/oss/package/x86_64/cpio.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/cpio.html)) · [`cpio-dev`](https://openqnx.github.io/oss/package/x86_64/cpio-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/cpio-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add cpio` (dependencies come along); one version: `apk add cpio=<version>` | `apk del cpio` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install cpio` (dependencies first) | `oss-get remove cpio` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`cpio-dev` the same way, by its own name (`apk add cpio-dev`, `oss-get install cpio-dev`, by hand with its own file and list `cpio-dev.list`); remove it before `cpio`, which it needs.

```sh
# on the QNX target, as root
apk add cpio cpio-dev
apk add qnx-test-cpio && /usr/local/bin/qnx-port-tests/test_cpio    # its on-target test, from tests-8.0.6-<arch>
apk del cpio cpio-dev qnx-test-cpio
```

By hand (B-2), from the release `packages-8.0.6-<arch>`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/cpio.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/cpio.list
rm var/lib/manual/cpio.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild cpio` performs exactly the same steps (2–5) in one command.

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
URL=https://ftp.gnu.org/gnu/cpio/cpio-2.15.tar.gz
mkdir -p dist src/cpio
curl -fL -o dist/$(basename $URL) $URL
echo "efa50ef983137eefc0a02fdb51509d624b5e3295c980aa127ceee4183455499e  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/cpio --strip-components=1
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/cpio < ports/cpio/patches/0001-qnx-makedev-two-arguments.patch
```

**[`0001-qnx-makedev-two-arguments.patch`](patches/0001-qnx-makedev-two-arguments.patch)** — makedev() with two arguments on QNX.

> QNX's makedev() takes three arguments (node, major, minor); cpio calls it
> with two, as on Linux, and did not compile. Define the two-argument form for
> node 0 in cpio's own header.

Touches: `src/extern.h` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

```bash
mkdir -p build/$QNX_ARCH/cpio && cd build/$QNX_ARCH/cpio
CC="qcc -V$QCC_TARGET -D_QNX_SOURCE" CXX="q++ -V${QCC_TARGET}_cxx -D_QNX_SOURCE" \
CPP="$QNX_HOST/usr/bin/$QNX_TRIPLE-gcc -E" \
CPPFLAGS="-D_QNX_SOURCE -I$STAGE/usr/local/include -I$QNX_TARGET/usr/include" \
CFLAGS="$CPPFLAGS" CXXFLAGS="$CPPFLAGS" \
LDFLAGS="-L$STAGE/usr/local/lib -Wl,-rpath-link,$STAGE/usr/local/lib \
         -lsocket -lm -leventfd -lepoll -lsignalfd -ltimerfd -lfsnotify" \
gl_cv_func_getcwd_null=yes \
gl_cv_func_getcwd_path_max=yes \
$OLDPWD/src/cpio/configure --host=$QNX_TRIPLE --prefix=/usr/local \
    --disable-nls \
    --disable-mt
make -j$(nproc)
make DESTDIR=$STAGE install
cd -
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- GNU cpio. The SDP has its own cpio; this one installs in /usr/local/bin (newc/crc formats as used for initramfs images, --no-absolute-filenames).
- 0001: makedev() takes three arguments on QNX. gnulib has no O_SEARCH on QNX and falls back to O_RDONLY, so it opens directories without O_DIRECTORY, and QNX then refuses fchdir()/openat() on such a descriptor with ENOTDIR ("Not a directory"; the same as in tar).
- A cross build cannot run gnulib's getcwd() probes and then replaces getcwd() with an implementation that walks ".." with openat(), which QNX refuses (ENOTDIR): every relative name failed with "Not a directory". QNX's own getcwd() is fine, getcwd(NULL, 0) included (hazard 102).

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH cpio`.

### 5. What it installs

3 files under `/usr/local`, 1 programs.

```
/usr/local/bin/cpio
```

The complete list is `stage/<arch>/.manifest/cpio` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa cpio
ls dists/8.0/*/ | grep '^cpio-'
```

This writes `cpio-<ver>-r0.tar.gz` (run time) and `cpio-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add cpio
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/cpio-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/cpio-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_cpio`](../../tests/src/) links cpio the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-cpio`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-cpio
/usr/local/bin/qnx-port-tests/test_cpio
```

```
== cpio ==
  ok   ...
PASS cpio
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_cpio` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_cpio`](../../tests/src/) -- a program linked against cpio the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - -i restores the files (…)
   - -f: all but the pattern
   - -p pass-through copy
   - -F writes the same archive as stdout
   - a damaged crc archive is detected

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | cpio 2.15-r1 | ✅ PASS | 2026-12-02 | [log](../../tests/logs/8.0.6/aarch64le/cpio-2.15-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | cpio 2.15-r2 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/cpio-2.15-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | cpio 2.15-r3 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/cpio-2.15-r3.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | cpio 2.15-r1 | ✅ PASS | 2026-12-02 | [log](../../tests/logs/8.0.6/x86_64/cpio-2.15-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | cpio 2.15-r2 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/cpio-2.15-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | cpio 2.15-r3 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/cpio-2.15-r3.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **2.15**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add cpio=<version>`), sources in `ported/cpio/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates cpio`; port one with `scripts/port-update cpio`.

<details><summary>recipe.sh</summary>

```bash
# GNU cpio. The SDP has its own cpio; this one installs in
# /usr/local/bin (newc/crc formats as used for initramfs images, --no-absolute-filenames).
VERSION=2.15
TARBALL=https://ftp.gnu.org/gnu/cpio/cpio-2.15.tar.gz
SHA256=efa50ef983137eefc0a02fdb51509d624b5e3295c980aa127ceee4183455499e
DEPS=""
BUILDSYS=autotools
CONF_ARGS_EXTRA=( --disable-nls --disable-mt )
# 0001: makedev() takes three arguments on QNX.
# gnulib has no O_SEARCH on QNX and falls back to O_RDONLY, so it opens
# directories without O_DIRECTORY, and QNX then refuses fchdir()/openat() on
# such a descriptor with ENOTDIR ("Not a directory"; the same as in tar).
CFLAGS_APPEND="-DO_SEARCH=O_DIRECTORY"
# A cross build cannot run gnulib's getcwd() probes and then replaces getcwd()
# with an implementation that walks ".." with openat(), which QNX refuses
# (ENOTDIR): every relative name failed with "Not a directory". QNX's own
# getcwd() is fine, getcwd(NULL, 0) included (hazard 102).
CONF_ENV=( gl_cv_func_getcwd_null=yes gl_cv_func_getcwd_path_max=yes )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
