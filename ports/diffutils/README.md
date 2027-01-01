# diffutils 3.12

> GNU diffutils: diff, cmp, diff3 and sdiff

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://ftp.gnu.org/gnu/diffutils/diffutils-3.12.tar.xz |
| SHA-256 | `7c8b7f9fc8609141fdea9cece85249d308624391ff61dedaf528fcb337727dfd` |
| Build system | GNU Autotools |
| QNX patches | 1 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_diffutils`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `diffutils` (programs, shared libraries, run-time data) and `diffutils-dev` (headers, pkg-config/CMake files, static libraries; needs `diffutils`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`diffutils`](https://openqnx.github.io/oss/package/x86_64/diffutils.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/diffutils.html)) · [`diffutils-dev`](https://openqnx.github.io/oss/package/x86_64/diffutils-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/diffutils-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add diffutils` (dependencies come along); one version: `apk add diffutils=<version>` | `apk del diffutils` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install diffutils` (dependencies first) | `oss-get remove diffutils` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`diffutils-dev` the same way, by its own name (`apk add diffutils-dev`, `oss-get install diffutils-dev`, by hand with its own file and list `diffutils-dev.list`); remove it before `diffutils`, which it needs.

```sh
# on the QNX target, as root
apk add diffutils diffutils-dev
apk add qnx-test-diffutils && /usr/local/bin/qnx-port-tests/test_diffutils    # its on-target test, from tests-8.0.6-<arch>
apk del diffutils diffutils-dev qnx-test-diffutils
```

By hand (B-2), from the release `packages-8.0.6-<arch>`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/diffutils.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/diffutils.list
rm var/lib/manual/diffutils.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild diffutils` performs exactly the same steps (2–5) in one command.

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
URL=https://ftp.gnu.org/gnu/diffutils/diffutils-3.12.tar.xz
mkdir -p dist src/diffutils
curl -fL -o dist/$(basename $URL) $URL
echo "7c8b7f9fc8609141fdea9cece85249d308624391ff61dedaf528fcb337727dfd  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/diffutils --strip-components=1
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/diffutils < ports/diffutils/patches/0001-qnx-open-directories-with-o-directory.patch
```

**[`0001-qnx-open-directories-with-o-directory.patch`](patches/0001-qnx-open-directories-with-o-directory.patch)** — Open directories with O_DIRECTORY on QNX (diff -r).

Touches: `src/diff.c`

### 4. Configure, build and install into the staging tree

```bash
mkdir -p build/$QNX_ARCH/diffutils && cd build/$QNX_ARCH/diffutils
CC="qcc -V$QCC_TARGET -D_QNX_SOURCE" CXX="q++ -V${QCC_TARGET}_cxx -D_QNX_SOURCE" \
CPP="$QNX_HOST/usr/bin/$QNX_TRIPLE-gcc -E" \
CPPFLAGS="-D_QNX_SOURCE -I$STAGE/usr/local/include -I$QNX_TARGET/usr/include" \
CFLAGS="$CPPFLAGS" CXXFLAGS="$CPPFLAGS" \
LDFLAGS="-L$STAGE/usr/local/lib -Wl,-rpath-link,$STAGE/usr/local/lib \
         -lsocket -lm -leventfd -lepoll -lsignalfd -ltimerfd -lfsnotify" \
gl_cv_func_strcasecmp_works=yes \
gl_cv_func_getcwd_null=yes \
gl_cv_func_getcwd_path_max=yes \
HELP2MAN=true \
$OLDPWD/src/diffutils/configure --host=$QNX_TRIPLE --prefix=/usr/local \
    --disable-nls
make -j$(nproc)
make DESTDIR=$STAGE install
cd -
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- GNU diffutils. The SDP has its own diff and cmp; these install in /usr/local/bin (diff3, sdiff, --color, unified-diff options of GNU diff).
- configure runs a test program to see whether strcasecmp() compares ASCII letters correctly in a multibyte locale (broken on some old systems); a cross build cannot run it. QNX's strcasecmp() is the plain ASCII one. A cross build cannot run gnulib's getcwd() probes and then replaces getcwd() with an implementation that walks ".." with openat(), which QNX refuses (ENOTDIR): every relative name failed with "Not a directory". QNX's own getcwd() is fine, getcwd(NULL, 0) included (hazard 102).
- QNX does not implement SA_RESTART and does not define it; diffutils has code for such hosts (it retries a read() that fails with EINTR itself), selected by SA_RESTART being 0. gnulib has no O_SEARCH on QNX and falls back to O_RDONLY, so it opens directories without O_DIRECTORY, and QNX then refuses fchdir()/openat() on such a descriptor with ENOTDIR ("Not a directory"; the same as in tar).

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH diffutils`.

### 5. What it installs

9 files under `/usr/local`, 4 programs.

```
/usr/local/bin/cmp
/usr/local/bin/diff
/usr/local/bin/diff3
/usr/local/bin/sdiff
```

The complete list is `stage/<arch>/.manifest/diffutils` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa diffutils
ls dists/8.0/*/ | grep '^diffutils-'
```

This writes `diffutils-<ver>-r0.tar.gz` (run time) and `diffutils-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add diffutils
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/diffutils-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/diffutils-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_diffutils`](../../tests/src/) links diffutils the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-diffutils`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-diffutils
/usr/local/bin/qnx-port-tests/test_diffutils
```

```
== diffutils ==
  ok   ...
PASS diffutils
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_diffutils` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_diffutils`](../../tests/src/) -- a program linked against diffutils the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - patch applies the -u output

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | diffutils 3.12-r1 | ✅ PASS | 2026-12-03 | [log](../../tests/logs/8.0.6/aarch64le/diffutils-3.12-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | diffutils 3.12-r2 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/diffutils-3.12-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | diffutils 3.12-r3 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/diffutils-3.12-r3.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | diffutils 3.12-r1 | ✅ PASS | 2026-12-03 | [log](../../tests/logs/8.0.6/x86_64/diffutils-3.12-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | diffutils 3.12-r2 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/diffutils-3.12-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | diffutils 3.12-r3 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/diffutils-3.12-r3.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **3.12**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add diffutils=<version>`), sources in `ported/diffutils/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates diffutils`; port one with `scripts/port-update diffutils`.

<details><summary>recipe.sh</summary>

```bash
# GNU diffutils. The SDP has its own diff and cmp; these install
# in /usr/local/bin (diff3, sdiff, --color, unified-diff options of GNU diff).
VERSION=3.12
TARBALL=https://ftp.gnu.org/gnu/diffutils/diffutils-3.12.tar.xz
SHA256=7c8b7f9fc8609141fdea9cece85249d308624391ff61dedaf528fcb337727dfd
DEPS=""
BUILDSYS=autotools
CONF_ARGS_EXTRA=( --disable-nls )
# configure runs a test program to see whether strcasecmp() compares ASCII
# letters correctly in a multibyte locale (broken on some old systems); a
# cross build cannot run it. QNX's strcasecmp() is the plain ASCII one.
# A cross build cannot run gnulib's getcwd() probes and then replaces getcwd()
# with an implementation that walks ".." with openat(), which QNX refuses
# (ENOTDIR): every relative name failed with "Not a directory". QNX's own
# getcwd() is fine, getcwd(NULL, 0) included (hazard 102).
CONF_ENV=( gl_cv_func_strcasecmp_works=yes gl_cv_func_getcwd_null=yes gl_cv_func_getcwd_path_max=yes HELP2MAN=true )
# QNX does not implement SA_RESTART and does not define it; diffutils has
# code for such hosts (it retries a read() that fails with EINTR itself),
# selected by SA_RESTART being 0.
# gnulib has no O_SEARCH on QNX and falls back to O_RDONLY, so it opens
# directories without O_DIRECTORY, and QNX then refuses fchdir()/openat() on
# such a descriptor with ENOTDIR ("Not a directory"; the same as in tar).
CFLAGS_APPEND="-DSA_RESTART=0 -DO_SEARCH=O_DIRECTORY"
# 0001: a directory named on the command line is opened again with
# O_DIRECTORY (fdopendir() and openat() need it on QNX).
# HELP2MAN=true: patch 0001 makes man/diff.1 out of date, and its rule runs
# the freshly built diff through help2man, which a cross build cannot do; the
# tarball's page is kept (the patch changes no --help text).
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
