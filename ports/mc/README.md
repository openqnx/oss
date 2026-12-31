# mc 4.8.33

> Midnight Commander, a two-panel file manager with editor and viewer

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | http://ftp.midnight-commander.org/mc-4.8.33.tar.xz |
| SHA-256 | `cae149d42f844e5185d8c81d7db3913a8fa214c65f852200a9d896b468af164c` |
| Build system | GNU Autotools |
| QNX patches | 4 |
| Build dependencies | [`glib`](../glib/) [`gettext`](../gettext/) [`ncurses`](../ncurses/) [`libssh2`](../libssh2/) |
| Run-time dependencies | [`gettext`](../gettext/) [`glib`](../glib/) [`libssh2`](../libssh2/) [`ncurses`](../ncurses/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_mc`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `mc` (programs, shared libraries, run-time data) and `mc-dev` (headers, pkg-config/CMake files, static libraries; needs `mc`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`mc`](https://openqnx.github.io/oss/package/x86_64/mc.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/mc.html)) · [`mc-dev`](https://openqnx.github.io/oss/package/x86_64/mc-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/mc-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add mc` (dependencies come along); one version: `apk add mc=<version>` | `apk del mc` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install mc` (dependencies first) | `oss-get remove mc` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`mc-dev` the same way, by its own name (`apk add mc-dev`, `oss-get install mc-dev`, by hand with its own file and list `mc-dev.list`); remove it before `mc`, which it needs.

```sh
# on the QNX target, as root
apk add mc mc-dev
apk add qnx-test-mc && /usr/local/bin/qnx-port-tests/test_mc    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del mc mc-dev qnx-test-mc
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/mc.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/mc.list
rm var/lib/manual/mc.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild mc` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (11 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild glib gettext ncurses libssh2
```

<details><summary>Full build chain (11)</summary>

[`bzip2`](../bzip2/) [`gettext`](../gettext/) [`glib`](../glib/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libssh2`](../libssh2/) [`libunistring`](../libunistring/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`pcre2`](../pcre2/) [`zlib`](../zlib/)
</details>

### 2. Get the upstream source

```bash
URL=http://ftp.midnight-commander.org/mc-4.8.33.tar.xz
mkdir -p dist src/mc
curl -fL -o dist/$(basename $URL) $URL
echo "cae149d42f844e5185d8c81d7db3913a8fa214c65f852200a9d896b468af164c  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/mc --strip-components=1
```

### 3. Apply the QNX patches

4 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/mc < ports/mc/patches/0001-qnx-openpty-statvfs.patch
patch -p1 -d src/mc < ports/mc/patches/0002-qnx-no-photon.patch
patch -p1 -d src/mc < ports/mc/patches/0003-qnx-makedev.patch
patch -p1 -d src/mc < ports/mc/patches/0004-mcdiff-pclose-interrupted.patch
```

**[`0001-qnx-openpty-statvfs.patch`](patches/0001-qnx-openpty-statvfs.patch)** — Subshell and free space on QNX.

> - openpty() is in QNX's libc and declared in <unix.h>, which is none of the
>   headers included for it.
> - QNX has no function that lists the mounted file systems, so the panels
>   showed no free space (the option "Show free space") and the information
>   panel only "unknown", with an uninitialised type. statvfs() gives the size,
>   the free space and the type of the file system a directory is on: use it.
>   (The code here that is marked QNX is for QNX 4.)

Touches: `src/filemanager/mountlist.c`, `src/subshell/common.c` · Upstream status: suitable for upstream

**[`0002-qnx-no-photon.patch`](patches/0002-qnx-no-photon.patch)** — No Photon on QNX.

> The code marked __QNXNTO__ in the keyboard module is for Photon, the
> windowing system of QNX 6 (<Ph.h>), which is gone since QNX 7. Give it a
> symbol of its own, which nothing defines.
>
> In ext.c, setvbuf() with a size of 0 on the output of file(1) was a
> workaround for an old C library, and a failure would lose the file type.

Touches: `lib/tty/key.c`, `src/filemanager/ext.c` · Upstream status: suitable for upstream

**[`0003-qnx-makedev.patch`](patches/0003-qnx-makedev.patch)** — makedev() of QNX takes three arguments.

> The first is the number of the network node, 0 for this machine. The replaced
> macro packs major and minor number the way <sys/types.h> takes them apart.

Touches: `lib/unixcompat.h` · Upstream status: suitable for upstream

**[`0004-mcdiff-pclose-interrupted.patch`](patches/0004-mcdiff-pclose-interrupted.patch)** — mcdiff: wait for diff without being interrupted by its SIGCHLD.

> mcdiff runs diff through popen(). QNX has no SA_RESTART: when diff ends while
> pclose() waits for it, the SIGCHLD handler of mc interrupts the wait, pclose()
> returns -1 and mcdiff says "Two files are needed to compare", now and then.
> Hold the signal back until pclose() is done.

Touches: `src/diffviewer/ydiff.c` · Upstream status: suitable for upstream

### 4. Configure, build and install into the staging tree

```bash
mkdir -p build/$QNX_ARCH/mc && cd build/$QNX_ARCH/mc
CC="qcc -V$QCC_TARGET -D_QNX_SOURCE" CXX="q++ -V${QCC_TARGET}_cxx -D_QNX_SOURCE" \
CPP="$QNX_HOST/usr/bin/$QNX_TRIPLE-gcc -E" \
CPPFLAGS="-D_QNX_SOURCE -I$STAGE/usr/local/include -I$QNX_TARGET/usr/include" \
CFLAGS="$CPPFLAGS" CXXFLAGS="$CPPFLAGS" \
LDFLAGS="-L$STAGE/usr/local/lib -Wl,-rpath-link,$STAGE/usr/local/lib \
         -lsocket -lm -leventfd -lepoll -lsignalfd -ltimerfd -lfsnotify" \
LIBS="-lregex" \
ac_cv_path_PERL="$PREFIX/bin/perl" \
ac_cv_path_PYTHON="$PREFIX/bin/python3" \
ac_cv_path_RUBY="$PREFIX/bin/ruby" \
mc_cv_file_z=yes \
mc_cv_file_b=yes \
mc_cv_file_L=yes \
mc_cv_file_S=yes \
$OLDPWD/src/mc/configure --host=$QNX_TRIPLE --prefix=/usr/local \
    --sysconfdir="$PREFIX/etc" \
    --with-screen=ncurses \
    --disable-nls \
    --disable-configure-args \
    --without-x \
    --with-search-engine=glib \
    --with-subshell \
    --enable-vfs-sftp \
    --disable-doxygen-doc \
    --disable-static
make -j$(nproc)
make DESTDIR=$STAGE install
cd -
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- mc: GNU Midnight Commander, the two-panel file manager with its editor (mcedit), viewer (mcview) and diff viewer (mcdiff); archives and FTP/SFTP servers open like directories. Tags on GitHub mix old release names in; releases are published on ftp.midnight-commander.org.
- file: mc asks it for the type of a file when the name does not tell; diffutils: mcdiff runs diff.
- configure stops where it finds no function that lists the mounted file systems (gnulib's check, made for df); mc gets by without, see patches/0001. ext2 file attributes need the ioctls of Linux; the library alone is not enough.
- regcomp() is in libregex. The interpreters of the archive scripts are those of the target, not the ones found on the build machine; PERL_FOR_BUILD stays the build machine's. The options of file(1) are those of the file package. --disable-configure-args: they hold directories of the build machine.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH mc`.

### 5. What it installs

236 files under `/usr/local`, 4 programs.

```
/usr/local/bin/mc
/usr/local/bin/mcdiff
/usr/local/bin/mcedit
/usr/local/bin/mcview
```

The complete list is `stage/<arch>/.manifest/mc` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa mc
ls dists/8.0/*/ | grep '^mc-'
```

This writes `mc-<ver>-r0.tar.gz` (run time) and `mc-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add mc
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/mc-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/mc-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_mc`](../../tests/src/) links mc the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-mc`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-mc
/usr/local/bin/qnx-port-tests/test_mc
```

```
== mc ==
  ok   ...
PASS mc
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_mc` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_mc`](../../tests/src/) -- a program linked against mc the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - --version
   - --help
   - SFTP built in
   - both panels
   - ends with F10
   - with the subshell
   - ends with F10 (subshell)
   - mcview
   - mcedit
   - mcdiff
   - configuration and skins installed

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mc 4.8.33-r0 | ❌ FAIL | 2026-12-31 | [log](../../tests/logs/8.0.6/aarch64le/mc-4.8.33-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mc 4.8.33-r1 | ❌ FAIL | 2026-12-31 | [log](../../tests/logs/8.0.6/aarch64le/mc-4.8.33-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mc 4.8.33-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/aarch64le/mc-4.8.33-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mc 4.8.33-r2 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/mc-4.8.33-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mc 4.8.33-r3 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/mc-4.8.33-r3.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mc 4.8.33-r0 | ❌ FAIL | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/mc-4.8.33-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mc 4.8.33-r1 | ❌ FAIL | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/mc-4.8.33-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mc 4.8.33-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/mc-4.8.33-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mc 4.8.33-r2 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/mc-4.8.33-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mc 4.8.33-r3 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/mc-4.8.33-r3.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **4.8.33**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add mc=<version>`), sources in `ported/mc/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates mc`; port one with `scripts/port-update mc`.

<details><summary>recipe.sh</summary>

```bash
# mc: GNU Midnight Commander, the two-panel file manager with its editor
# (mcedit), viewer (mcview) and diff viewer (mcdiff); archives and FTP/SFTP
# servers open like directories.
# Tags on GitHub mix old release names in; releases are published on
# ftp.midnight-commander.org.
VERSION=4.8.33
TARBALL=http://ftp.midnight-commander.org/mc-4.8.33.tar.xz
SHA256=cae149d42f844e5185d8c81d7db3913a8fa214c65f852200a9d896b468af164c
DEPS="glib gettext ncurses libssh2"
# file: mc asks it for the type of a file when the name does not tell; diffutils:
# mcdiff runs diff.
RUNTIME_DEPS="file diffutils"
BUILDSYS=autotools
# configure stops where it finds no function that lists the mounted file
# systems (gnulib's check, made for df); mc gets by without, see patches/0001.
# ext2 file attributes need the ioctls of Linux; the library alone is not enough.
do_patch() {
  sed -i 's/as_fn_error $? "could not determine how to read list of mounted file systems" "$LINENO" 5/:/' "$SRCROOT/configure"
  sed -i 's/found_ext2fs=yes/found_ext2fs=no/' "$SRCROOT/configure"
  ! grep -q 'as_fn_error.*list of mounted file systems' "$SRCROOT/configure"
}
# regcomp() is in libregex. The interpreters of the archive scripts are those
# of the target, not the ones found on the build machine; PERL_FOR_BUILD stays
# the build machine's. The options of file(1) are those of the file package.
# --disable-configure-args: they hold directories of the build machine.
CONF_ENV=( LIBS="-lregex" ac_cv_path_PERL="$PREFIX/bin/perl" ac_cv_path_PYTHON="$PREFIX/bin/python3" ac_cv_path_RUBY="$PREFIX/bin/ruby"
           mc_cv_file_z=yes mc_cv_file_b=yes mc_cv_file_L=yes mc_cv_file_S=yes )
CONF_ARGS_EXTRA=( --sysconfdir="$PREFIX/etc" --with-screen=ncurses --disable-nls --disable-configure-args --without-x --with-search-engine=glib
                  --with-subshell --enable-vfs-sftp --disable-doxygen-doc --disable-static )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
