# findutils 4.11.0

> GNU findutils: find, xargs, locate and updatedb

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://ftp.gnu.org/gnu/findutils/findutils-4.11.0.tar.xz |
| SHA-256 | `bfd19cb06cc71f3352d567e90284d8cdac02ac89774bbeadf0b533b0c11432fd` |
| Build system | GNU Autotools |
| QNX patches | 1 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_findutils`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `findutils` (programs, shared libraries, run-time data) and `findutils-dev` (headers, pkg-config/CMake files, static libraries; needs `findutils`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`findutils`](https://openqnx.github.io/oss/package/x86_64/findutils.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/findutils.html)) · [`findutils-dev`](https://openqnx.github.io/oss/package/x86_64/findutils-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/findutils-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add findutils` (dependencies come along); one version: `apk add findutils=<version>` | `apk del findutils` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install findutils` (dependencies first) | `oss-get remove findutils` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`findutils-dev` the same way, by its own name (`apk add findutils-dev`, `oss-get install findutils-dev`, by hand with its own file and list `findutils-dev.list`); remove it before `findutils`, which it needs.

```sh
# on the QNX target, as root
apk add findutils findutils-dev
apk add qnx-test-findutils && /usr/local/bin/qnx-port-tests/test_findutils    # its on-target test, from tests-8.0.6-<arch>
apk del findutils findutils-dev qnx-test-findutils
```

By hand (B-2), from the release `packages-8.0.6-<arch>`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/findutils.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/findutils.list
rm var/lib/manual/findutils.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild findutils` performs exactly the same steps (2–5) in one command.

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
URL=https://ftp.gnu.org/gnu/findutils/findutils-4.11.0.tar.xz
mkdir -p dist src/findutils
curl -fL -o dist/$(basename $URL) $URL
echo "bfd19cb06cc71f3352d567e90284d8cdac02ac89774bbeadf0b533b0c11432fd  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/findutils --strip-components=1
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/findutils < ports/findutils/patches/0001-qnx-list-mounted-file-systems.patch
```

**[`0001-qnx-list-mounted-file-systems.patch`](patches/0001-qnx-list-mounted-file-systems.patch)** — List the mounted file systems on QNX (gnulib mountlist).

> gnulib's mountlist.c knows no way to list the mounted file systems on QNX
> ("Please port gnulib mountlist.c to your platform!"): QNX has no mount
> table, neither getmntent() nor getmntinfo().
>
> The pathname space is shown under /proc/mount: a directory there that holds
> entries named "node,pid,channel,handle,type" is a path a resource manager is
> attached to. Of those, the directories for which the devctl
> DCMD_FSYS_MOUNTED_ON answers are the mounted file systems; the answer is the
> device, statvfs() gives the file system type (f_basetype). This is what the
> QNX mount utility prints. configure accepts nto-qnx* as a host with a way
> to list the file systems (only the generated configure is changed, not
> m4/mountlist.m4: that would need the autotools to regenerate it).
>
>
> Paths below /dev are left out: they are devices, not file systems a program
> wants listed, and stat() on one opens it -- a driver may block or fail there.

Touches: `configure`, `gl/lib/mountlist.c` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

```bash
mkdir -p build/$QNX_ARCH/findutils && cd build/$QNX_ARCH/findutils
CC="qcc -V$QCC_TARGET -D_QNX_SOURCE" CXX="q++ -V${QCC_TARGET}_cxx -D_QNX_SOURCE" \
CPP="$QNX_HOST/usr/bin/$QNX_TRIPLE-gcc -E" \
CPPFLAGS="-D_QNX_SOURCE -I$STAGE/usr/local/include -I$QNX_TARGET/usr/include" \
CFLAGS="$CPPFLAGS" CXXFLAGS="$CPPFLAGS" \
LDFLAGS="-L$STAGE/usr/local/lib -Wl,-rpath-link,$STAGE/usr/local/lib \
         -lsocket -lm -leventfd -lepoll -lsignalfd -ltimerfd -lfsnotify" \
gl_cv_func_mbrtowc_C_locale_sans_EILSEQ=yes \
gl_cv_func_mbrtoc32_C_locale_sans_EILSEQ=yes \
ac_cv_func_faccessat=no \
gl_cv_func_getcwd_null=yes \
gl_cv_func_getcwd_path_max=yes \
$OLDPWD/src/findutils/configure --host=$QNX_TRIPLE --prefix=/usr/local \
    --disable-nls \
    --without-selinux
make -j$(nproc)
make DESTDIR=$STAGE install
cd -
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- GNU findutils. The SDP has its own find and xargs; these install in /usr/local/bin (-printf, -regex, -newerXY, -execdir, xargs -P).
- 0001: QNX has no mount table; list the mounted file systems from /proc/mount (find -fstype, -mount, -xdev). QNX does not implement SA_RESTART and does not define it. xargs asks for it only on the SIGUSR1/SIGUSR2 handlers that change -P at run time; 0 leaves those handlers without it. gnulib has no O_SEARCH on QNX and falls back to O_RDONLY, so it opens directories without O_DIRECTORY, and QNX then refuses fchdir()/openat() on such a descriptor with ENOTDIR ("Not a directory"; the same as in tar).
- QNX's faccessat() fails with flags (AT_EACCESS): use gnulib's own. A cross build cannot run gnulib's getcwd() probes and then replaces getcwd() with an implementation that walks ".." with openat(), which QNX refuses (ENOTDIR): every relative name failed with "Not a directory". QNX's own getcwd() is fine, getcwd(NULL, 0) included (hazard 102). In QNX the "C" locale is UTF-8 too (MB_CUR_MAX 6). configure guesses, when cross-compiling, that mbrtowc() needs the replacement that takes each byte of the C locale as a character; with it a regular expression with a character outside ASCII matched nothing.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH findutils`.

### 5. What it installs

12 files under `/usr/local`, 4 programs.

```
/usr/local/bin/find
/usr/local/bin/locate
/usr/local/bin/updatedb
/usr/local/bin/xargs
```

The complete list is `stage/<arch>/.manifest/findutils` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa findutils
ls dists/8.0/*/ | grep '^findutils-'
```

This writes `findutils-<ver>-r0.tar.gz` (run time) and `findutils-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add findutils
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/findutils-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/findutils-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_findutils`](../../tests/src/) links findutils the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-findutils`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-findutils
/usr/local/bin/qnx-port-tests/test_findutils
```

```
== findutils ==
  ok   ...
PASS findutils
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_findutils` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_findutils`](../../tests/src/) -- a program linked against findutils the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - -delete

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | findutils 4.11.0-r1 | ✅ PASS | 2026-12-02 | [log](../../tests/logs/8.0.6/aarch64le/findutils-4.11.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | findutils 4.11.0-r2 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/findutils-4.11.0-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | findutils 4.11.0-r3 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/aarch64le/findutils-4.11.0-r3.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | findutils 4.11.0-r4 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/findutils-4.11.0-r4.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | findutils 4.11.0-r1 | ✅ PASS | 2026-12-02 | [log](../../tests/logs/8.0.6/x86_64/findutils-4.11.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | findutils 4.11.0-r2 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/findutils-4.11.0-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | findutils 4.11.0-r3 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/x86_64/findutils-4.11.0-r3.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | findutils 4.11.0-r4 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/findutils-4.11.0-r4.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **4.11.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add findutils=<version>`), sources in `ported/findutils/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates findutils`; port one with `scripts/port-update findutils`.

<details><summary>recipe.sh</summary>

```bash
# GNU findutils. The SDP has its own find and xargs; these
# install in /usr/local/bin (-printf, -regex, -newerXY, -execdir, xargs -P).
VERSION=4.11.0
TARBALL=https://ftp.gnu.org/gnu/findutils/findutils-4.11.0.tar.xz
SHA256=bfd19cb06cc71f3352d567e90284d8cdac02ac89774bbeadf0b533b0c11432fd
DEPS=""
BUILDSYS=autotools
CONF_ARGS_EXTRA=( --disable-nls --without-selinux )
# 0001: QNX has no mount table; list the mounted file systems from
# /proc/mount (find -fstype, -mount, -xdev).
# QNX does not implement SA_RESTART and does not define it. xargs asks for it
# only on the SIGUSR1/SIGUSR2 handlers that change -P at run time; 0 leaves
# those handlers without it.
# gnulib has no O_SEARCH on QNX and falls back to O_RDONLY, so it opens
# directories without O_DIRECTORY, and QNX then refuses fchdir()/openat() on
# such a descriptor with ENOTDIR ("Not a directory"; the same as in tar).
CFLAGS_APPEND="-DSA_RESTART=0 -DO_SEARCH=O_DIRECTORY"
# QNX's faccessat() fails with flags (AT_EACCESS): use gnulib's own.
# A cross build cannot run gnulib's getcwd() probes and then replaces getcwd()
# with an implementation that walks ".." with openat(), which QNX refuses
# (ENOTDIR): every relative name failed with "Not a directory". QNX's own
# getcwd() is fine, getcwd(NULL, 0) included (hazard 102).
# In QNX the "C" locale is UTF-8 too (MB_CUR_MAX 6). configure guesses, when
# cross-compiling, that mbrtowc() needs the replacement that takes each byte of
# the C locale as a character; with it a regular expression with a character
# outside ASCII matched nothing.
CONF_ENV=( gl_cv_func_mbrtowc_C_locale_sans_EILSEQ=yes gl_cv_func_mbrtoc32_C_locale_sans_EILSEQ=yes
  ac_cv_func_faccessat=no gl_cv_func_getcwd_null=yes gl_cv_func_getcwd_path_max=yes )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
