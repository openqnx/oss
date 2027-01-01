# coreutils 9.13

> GNU coreutils: ls, cp, sort, date and the other basic file, text and shell tools

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://ftp.gnu.org/gnu/coreutils/coreutils-9.13.tar.xz |
| SHA-256 | `10eecd69e248a3c78c8103acbedb28eaa40e8d411f0f2bc779ba1c016daa78f9` |
| Build system | GNU Autotools |
| QNX patches | 4 |
| Build dependencies | [`gmp`](../gmp/) [`libiconv`](../libiconv/) |
| Run-time dependencies | [`gmp`](../gmp/) [`libiconv`](../libiconv/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_coreutils`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `coreutils` (programs, shared libraries, run-time data) and `coreutils-dev` (headers, pkg-config/CMake files, static libraries; needs `coreutils`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`coreutils`](https://openqnx.github.io/oss/package/x86_64/coreutils.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/coreutils.html)) · [`coreutils-dev`](https://openqnx.github.io/oss/package/x86_64/coreutils-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/coreutils-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add coreutils` (dependencies come along); one version: `apk add coreutils=<version>` | `apk del coreutils` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install coreutils` (dependencies first) | `oss-get remove coreutils` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`coreutils-dev` the same way, by its own name (`apk add coreutils-dev`, `oss-get install coreutils-dev`, by hand with its own file and list `coreutils-dev.list`); remove it before `coreutils`, which it needs.

```sh
# on the QNX target, as root
apk add coreutils coreutils-dev
apk add qnx-test-coreutils && /usr/local/bin/qnx-port-tests/test_coreutils    # its on-target test, from tests-8.0.6-<arch>
apk del coreutils coreutils-dev qnx-test-coreutils
```

By hand (B-2), from the release `packages-8.0.6-<arch>`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/coreutils.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/coreutils.list
rm var/lib/manual/coreutils.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild coreutils` performs exactly the same steps (2–5) in one command.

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
./scripts/qnxbuild gmp libiconv
```

### 2. Get the upstream source

```bash
URL=https://ftp.gnu.org/gnu/coreutils/coreutils-9.13.tar.xz
mkdir -p dist src/coreutils
curl -fL -o dist/$(basename $URL) $URL
echo "10eecd69e248a3c78c8103acbedb28eaa40e8d411f0f2bc779ba1c016daa78f9  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/coreutils --strip-components=1
```

### 3. Apply the QNX patches

4 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/coreutils < ports/coreutils/patches/0001-qnx-list-mounted-file-systems.patch
patch -p1 -d src/coreutils < ports/coreutils/patches/0002-qnx-sys-time-for-boot-time.patch
patch -p1 -d src/coreutils < ports/coreutils/patches/0003-qnx-mknod-makedev.patch
patch -p1 -d src/coreutils < ports/coreutils/patches/0004-qnx-numfmt-copy-nl-langinfo.patch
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

Touches: `configure`, `lib/mountlist.c` · Upstream status: QNX-specific

**[`0002-qnx-sys-time-for-boot-time.patch`](patches/0002-qnx-sys-time-for-boot-time.patch)** — Include <sys/time.h> for struct timeval in the boot-time code.

> gnulib's boot-time code (used by uptime and who -b) declares a struct
> timeval for the KERN_BOOTTIME sysctl without including <sys/time.h>. On QNX
> nothing else brings the header in at that point: "storage size of 'result'
> isn't known".

Touches: `lib/boot-time-aux.h` · Upstream status: QNX-specific

**[`0003-qnx-mknod-makedev.patch`](patches/0003-qnx-mknod-makedev.patch)** — mknod: makedev() takes three arguments on QNX.

> QNX's makedev() takes three arguments (node, major, minor); mknod calls it
> with two and did not compile. Node 0 is the local node.

Touches: `src/mknod.c` · Upstream status: QNX-specific

**[`0004-qnx-numfmt-copy-nl-langinfo.patch`](patches/0004-qnx-numfmt-copy-nl-langinfo.patch)** — numfmt: copy the strings nl_langinfo() returns.

> numfmt keeps the pointer nl_langinfo (RADIXCHAR) returns and then asks for
> THOUSEP. QNX's nl_langinfo() answers in one static buffer, so the decimal
> point became the empty string while its length stayed 1: every number given
> as an argument was "invalid number" (numbers read from standard input
> happened to pass). Keep copies of both strings.

Touches: `src/numfmt.c` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

```bash
mkdir -p build/$QNX_ARCH/coreutils && cd build/$QNX_ARCH/coreutils
CC="qcc -V$QCC_TARGET -D_QNX_SOURCE" CXX="q++ -V${QCC_TARGET}_cxx -D_QNX_SOURCE" \
CPP="$QNX_HOST/usr/bin/$QNX_TRIPLE-gcc -E" \
CPPFLAGS="-D_QNX_SOURCE -I$STAGE/usr/local/include -I$QNX_TARGET/usr/include" \
CFLAGS="$CPPFLAGS" CXXFLAGS="$CPPFLAGS" \
LDFLAGS="-L$STAGE/usr/local/lib -Wl,-rpath-link,$STAGE/usr/local/lib \
         -lsocket -lm -leventfd -lepoll -lsignalfd -ltimerfd -lfsnotify" \
LIBS="-lsocket -lm" \
ac_cv_func_inotify_init=no \
ac_cv_header_sys_inotify_h=no \
ac_cv_func_faccessat=no \
gl_cv_func_getcwd_null=yes \
gl_cv_func_getcwd_path_max=yes \
$OLDPWD/src/coreutils/configure --host=$QNX_TRIPLE --prefix=/usr/local \
    --disable-nls \
    --without-selinux \
    --disable-acl \
    --disable-xattr \
    --disable-libcap \
    --without-openssl \
    --enable-no-install-program=pinky
make -j$(nproc)
make DESTDIR=$STAGE install
cd -
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- GNU coreutils. The SDP has its own versions of most of these; these install in /usr/local/bin with the GNU options scripts written on Linux expect.
- gmp: expr and factor work on numbers of any size, as on Linux; libiconv: gnulib's character-set conversion (unicode output of printf, ls and others).
- pinky is not built: without a host field in the utmp record (QNX has none), pinky.c 9.12 does not compile ('include_where' undeclared). 0001: QNX has no mount table; list the mounted file systems from /proc/mount (df, stat, and the mount-point checks of cp, du, rm). 0002: <sys/time.h> for struct timeval in gnulib's boot-time code (uptime, who -b). 0003: mknod: makedev() takes three arguments on QNX. configure's link tests see libm and libsocket in LDFLAGS and conclude that frexp(), ldexp(), copysign() and sysctl() need no library; the programs are then linked with those libraries ahead of the objects and libcoreutils.a, where the linker drops them again. Name them in LIBS, which comes last. tail -f polls the file instead of using inotify: QNX's inotify works only while the fsevmgr service runs, which a target need not have started. QNX's faccessat() fails with flags (AT_EACCESS): gnulib's canonicalize (realpath, readlink -f, cp, ...) then takes every directory in a path with ".." as missing. Without HAVE_FACCESSAT gnulib uses stat() there and its own faccessat() elsewhere. A cross build cannot run gnulib's getcwd() probes and then replaces getcwd() with an implementation that walks ".." with openat(), which QNX refuses (ENOTDIR): every relative name failed with "Not a directory". QNX's own getcwd() is fine, getcwd(NULL, 0) included (hazard 102). wc -l crashed (SIGSEGV): wc, like other programs here, keeps its 256 KiB I/O buffer (IO_BUFSIZE) on the stack, more than half of the 512 KiB main stack a QNX program gets by default. -z stack-size gives the programs the 8 MiB they have on Linux (with -z noexecstack, as in ports/cups).
- gnulib has no O_SEARCH on QNX and falls back to O_RDONLY, so it opens directories without O_DIRECTORY, and QNX then refuses fchdir()/openat() on such a descriptor with ENOTDIR ("Not a directory"; the same as in tar).

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH coreutils`.

### 5. What it installs

201 files under `/usr/local`, 100 programs.

```
/usr/local/bin/[
/usr/local/bin/b2sum
/usr/local/bin/base32
/usr/local/bin/base64
/usr/local/bin/basename
/usr/local/bin/basenc
/usr/local/bin/cat
/usr/local/bin/chgrp
/usr/local/bin/chmod
/usr/local/bin/chown
/usr/local/bin/chroot
/usr/local/bin/cksum
/usr/local/bin/comm
/usr/local/bin/cp
/usr/local/bin/csplit
/usr/local/bin/cut
...
```

The complete list is `stage/<arch>/.manifest/coreutils` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa coreutils
ls dists/8.0/*/ | grep '^coreutils-'
```

This writes `coreutils-<ver>-r0.tar.gz` (run time) and `coreutils-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add coreutils
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/coreutils-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/coreutils-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_coreutils`](../../tests/src/) links coreutils the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-coreutils`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-coreutils
/usr/local/bin/qnx-port-tests/test_coreutils
```

```
== coreutils ==
  ok   ...
PASS coreutils
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_coreutils` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_coreutils`](../../tests/src/) -- a program linked against coreutils the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - cat of the pieces is the file again
   - sha256sum -c accepts the file
   - mkdir -p
   - rm -rf
   - mktemp
   - df (QNX mount list) knows the root file system
   - df lists … mounted file systems
   - test
   - sleep 0.3 took … ms (date +%N)
   - nproc: …

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | coreutils 9.12-r1 | ✅ PASS | 2026-12-03 | [log](../../tests/logs/8.0.6/aarch64le/coreutils-9.12-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | coreutils 9.12-r2 | ✅ PASS | 2026-12-07 | [log](../../tests/logs/8.0.6/aarch64le/coreutils-9.12-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | coreutils 9.12-r3 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/coreutils-9.12-r3.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | coreutils 9.13-r0 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/aarch64le/coreutils-9.13-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | coreutils 9.13-r1 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/aarch64le/coreutils-9.13-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | coreutils 9.13-r2 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/coreutils-9.13-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | coreutils 9.12-r1 | ✅ PASS | 2026-12-03 | [log](../../tests/logs/8.0.6/x86_64/coreutils-9.12-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | coreutils 9.12-r2 | ✅ PASS | 2026-12-07 | [log](../../tests/logs/8.0.6/x86_64/coreutils-9.12-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | coreutils 9.12-r3 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/coreutils-9.12-r3.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | coreutils 9.13-r0 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/x86_64/coreutils-9.13-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | coreutils 9.13-r1 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/x86_64/coreutils-9.13-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | coreutils 9.13-r2 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/coreutils-9.13-r2.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **9.13**. Kept from earlier: `9.12` ([recipe and patches](versions/9.12/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add coreutils=<version>`), sources in `ported/coreutils/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates coreutils`; port one with `scripts/port-update coreutils`.

<details><summary>recipe.sh</summary>

```bash
# GNU coreutils. The SDP has its own versions of most of these; these install in /usr/local/bin with the GNU options scripts
# written on Linux expect.
VERSION=9.13
TARBALL=https://ftp.gnu.org/gnu/coreutils/coreutils-9.13.tar.xz
SHA256=10eecd69e248a3c78c8103acbedb28eaa40e8d411f0f2bc779ba1c016daa78f9
DEPS="gmp libiconv"
# gmp: expr and factor work on numbers of any size, as on Linux; libiconv: gnulib's
# character-set conversion (unicode output of printf, ls and others).
BUILDSYS=autotools
CONF_ARGS_EXTRA=( --disable-nls --without-selinux --disable-acl --disable-xattr --disable-libcap --without-openssl --enable-no-install-program=pinky )
# pinky is not built: without a host field in the utmp record (QNX has
# none), pinky.c 9.12 does not compile ('include_where' undeclared).
# 0001: QNX has no mount table; list the mounted file systems from
# /proc/mount (df, stat, and the mount-point checks of cp, du, rm).
# 0002: <sys/time.h> for struct timeval in gnulib's boot-time code (uptime,
# who -b).
# 0003: mknod: makedev() takes three arguments on QNX.
# configure's link tests see libm and libsocket in LDFLAGS and conclude that
# frexp(), ldexp(), copysign() and sysctl() need no library; the programs are
# then linked with those libraries ahead of the objects and libcoreutils.a,
# where the linker drops them again. Name them in LIBS, which comes last.
# tail -f polls the file instead of using inotify: QNX's inotify works only
# while the fsevmgr service runs, which a target need not have started.
# QNX's faccessat() fails with flags (AT_EACCESS): gnulib's canonicalize
# (realpath, readlink -f, cp, ...) then takes every directory in a path with
# ".." as missing. Without HAVE_FACCESSAT gnulib uses stat() there and its
# own faccessat() elsewhere.
# A cross build cannot run gnulib's getcwd() probes and then replaces getcwd()
# with an implementation that walks ".." with openat(), which QNX refuses
# (ENOTDIR): every relative name failed with "Not a directory". QNX's own
# getcwd() is fine, getcwd(NULL, 0) included (hazard 102).
# wc -l crashed (SIGSEGV): wc, like other programs here, keeps its 256 KiB
# I/O buffer (IO_BUFSIZE) on the stack, more than half of the 512 KiB main
# stack a QNX program gets by default. -z stack-size gives the programs the
# 8 MiB they have on Linux (with -z noexecstack, as in ports/cups).
CONF_ENV=( LIBS="-lsocket -lm" ac_cv_func_inotify_init=no ac_cv_header_sys_inotify_h=no ac_cv_func_faccessat=no gl_cv_func_getcwd_null=yes gl_cv_func_getcwd_path_max=yes )
# gnulib has no O_SEARCH on QNX and falls back to O_RDONLY, so it opens
# directories without O_DIRECTORY, and QNX then refuses fchdir()/openat() on
# such a descriptor with ENOTDIR ("Not a directory"; the same as in tar).
CFLAGS_APPEND="-DO_SEARCH=O_DIRECTORY"
LDFLAGS_APPEND="-Wl,-z,stack-size=8388608 -Wl,-z,noexecstack"
# 0004: numfmt keeps copies of nl_langinfo()'s answers (one static buffer on QNX).
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
