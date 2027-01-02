# lnav 0.14.1

> Log file viewer for the terminal with filters and SQL queries

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/tstack/lnav/releases/download/v0.14.1/lnav-0.14.1.tar.gz |
| SHA-256 | `870c896a6973e1e973007be1d66bba3aef23b2aa68411fb5cc85bb7dd21a7fb0` |
| Build system | GNU Autotools |
| QNX patches | 2 |
| Build dependencies | [`pcre2`](../pcre2/) [`sqlite`](../sqlite/) [`curl`](../curl/) [`libarchive`](../libarchive/) [`libunistring`](../libunistring/) [`bzip2`](../bzip2/) [`zlib`](../zlib/) |
| Run-time dependencies | [`bzip2`](../bzip2/) [`curl`](../curl/) [`libarchive`](../libarchive/) [`libunistring`](../libunistring/) [`pcre2`](../pcre2/) [`sqlite`](../sqlite/) [`zlib`](../zlib/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_lnav`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `lnav` (programs, shared libraries, run-time data) and `lnav-dev` (headers, pkg-config/CMake files, static libraries; needs `lnav`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`lnav`](https://openqnx.github.io/oss/package/x86_64/lnav.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/lnav.html)) · [`lnav-dev`](https://openqnx.github.io/oss/package/x86_64/lnav-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/lnav-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add lnav` (dependencies come along); one version: `apk add lnav=<version>` | `apk del lnav` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install lnav` (dependencies first) | `oss-get remove lnav` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`lnav-dev` the same way, by its own name (`apk add lnav-dev`, `oss-get install lnav-dev`, by hand with its own file and list `lnav-dev.list`); remove it before `lnav`, which it needs.

```sh
# on the QNX target, as root
apk add lnav lnav-dev
apk add qnx-test-lnav && /usr/local/bin/qnx-port-tests/test_lnav    # its on-target test, from tests-8.0.6-<arch>-l
apk del lnav lnav-dev qnx-test-lnav
```

By hand (B-2), from the release `packages-8.0.6-<arch>-l`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-l/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/lnav.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/lnav.list
rm var/lib/manual/lnav.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild lnav` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (25 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild pcre2 sqlite curl libarchive libunistring bzip2 zlib
```

<details><summary>Full build chain (25)</summary>

[`brotli`](../brotli/) [`bzip2`](../bzip2/) [`c-ares`](../c-ares/) [`curl`](../curl/) [`expat`](../expat/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`libarchive`](../libarchive/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libunistring`](../libunistring/) [`libxml2`](../libxml2/) [`lz4`](../lz4/) [`ncurses`](../ncurses/) [`nghttp2`](../nghttp2/) [`nghttp3`](../nghttp3/) [`ngtcp2`](../ngtcp2/) [`openssl`](../openssl/) [`pcre2`](../pcre2/) [`python3`](../python3/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
URL=https://github.com/tstack/lnav/releases/download/v0.14.1/lnav-0.14.1.tar.gz
mkdir -p dist src/lnav
curl -fL -o dist/$(basename $URL) $URL
echo "870c896a6973e1e973007be1d66bba3aef23b2aa68411fb5cc85bb7dd21a7fb0  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/lnav --strip-components=1
```

### 3. Apply the QNX patches

2 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/lnav < ports/lnav/patches/0001-qnx.patch
patch -p1 -d src/lnav < ports/lnav/patches/0002-log-null-strings.patch
```

**[`0001-qnx.patch`](patches/0001-qnx.patch)** — Build on QNX.

> - QNX has no SA_RESTART: a handler never restarts the interrupted call. The
>   screen timer is installed without the flag.
> - There is no <endian.h> and no <sys/endian.h>. bswap32() is in
>   <net/netbyte.h>; the number parser inside rapidyaml needs only the
>   compiler's own __BYTE_ORDER__.
> - /proc/self/exe does not exist; _cmdname() gives the path of the program.
> - va_list needs <stdarg.h>; elsewhere <stdio.h> happens to bring it.
> - There is no wcswidth() (sum of the wcwidth() of the characters) and no
>   futimes(); futimens() does the same.
> - struct timeval needs <sys/time.h>.

Touches: `src/base/fs_util.cc`, `src/base/lnav_log.hh`, `src/input_dispatcher.hh`, `src/piper.looper.cc`, `src/statusview_curses.cc`, `src/third-party/notcurses/include/notcurses/ncport.h` … · Upstream status: suitable for upstream

**[`0002-log-null-strings.patch`](patches/0002-log-null-strings.patch)** — Do not pass a null pointer to a "%s" conversion in the log.

> The log prints values that can be missing: environment variables that are not
> set, the format name of a file that is no archive. glibc prints "(null)" for a
> null pointer; the QNX C library reads the address, and the program ended with a
> signal before it showed anything. On QNX the log macros replace a null string
> by that text.

Touches: `src/base/lnav_log.hh` · Upstream status: suitable for upstream

### 4. Configure, build and install into the staging tree

```bash
mkdir -p build/$QNX_ARCH/lnav && cd build/$QNX_ARCH/lnav
CC="qcc -V$QCC_TARGET -D_QNX_SOURCE" CXX="q++ -V${QCC_TARGET}_cxx -D_QNX_SOURCE" \
CPP="$QNX_HOST/usr/bin/$QNX_TRIPLE-gcc -E" \
CPPFLAGS="-D_QNX_SOURCE -I$STAGE/usr/local/include -I$QNX_TARGET/usr/include" \
CFLAGS="$CPPFLAGS" CXXFLAGS="$CPPFLAGS" \
LDFLAGS="-L$STAGE/usr/local/lib -Wl,-rpath-link,$STAGE/usr/local/lib \
         -lsocket -lm -leventfd -lepoll -lsignalfd -ltimerfd -lfsnotify" \
LIBS="-lregex" \
LIBCURL=-lcurl \
LIBCURL_CPPFLAGS=-D_QNX_SOURCE \
_libcurl_config="$STAGE$PREFIX/bin/curl-config" \
ac_cv_path_CARGO_CMD= \
ac_cv_path_CXXBRIDGE= \
ac_cv_path_RE2C_CMD= \
ac_cv_path_WINDRES= \
$OLDPWD/src/lnav/configure --host=$QNX_TRIPLE --prefix=/usr/local \
    --disable-dependency-tracking \
    --without-cargo \
    --with-pcre2="$STAGE$PREFIX" \
    --without-jemalloc \
    --disable-system-paths \
    --disable-static
make -j$(nproc)
make DESTDIR=$STAGE install
cd -
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- lnav: a viewer for log files in the terminal. It recognises the formats, merges several files by time, filters, colours, and answers SQL queries about the messages (SQLite).
- --without-cargo: no Rust parts (queries written in PRQL). LIBCURL_CPPFLAGS comes before the directories of the bundled libraries: with the directory of all ports there, another version of fmt would be used. curl: the library named here, not what a curl-config of the build machine says; pcre2 likewise (it would add /usr/include). re2c: the generated scanners come with the release.
- qcc does not take the options that write dependency files.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH lnav`.

### 5. What it installs

2 files under `/usr/local`, 1 programs.

```
/usr/local/bin/lnav
```

The complete list is `stage/<arch>/.manifest/lnav` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa lnav
ls dists/8.0/*/ | grep '^lnav-'
```

This writes `lnav-<ver>-r0.tar.gz` (run time) and `lnav-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add lnav
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/lnav-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/lnav-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_lnav`](../../tests/src/) links lnav the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-lnav`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-l`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-lnav
/usr/local/bin/qnx-port-tests/test_lnav
```

```
== lnav ==
  ok   ...
PASS lnav
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_lnav` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_lnav`](../../tests/src/) -- a program linked against lnav the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - two files merged by time
   - SQL: messages by level
   - filter
   - gzip file
   - screen
   - ends with q

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | lnav 0.14.1-r0 | ❌ FAIL | 2026-12-31 | [log](../../tests/logs/8.0.6/aarch64le/lnav-0.14.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | lnav 0.14.1-r1 | ❌ FAIL | 2026-12-31 | [log](../../tests/logs/8.0.6/aarch64le/lnav-0.14.1-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | lnav 0.14.1-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/aarch64le/lnav-0.14.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | lnav 0.14.1-r2 | ❌ FAIL | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/lnav-0.14.1-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | lnav 0.14.1-r3 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/lnav-0.14.1-r3.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | lnav 0.14.1-r4 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/lnav-0.14.1-r4.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | lnav 0.14.1-r0 | ❌ FAIL | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/lnav-0.14.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | lnav 0.14.1-r1 | ❌ FAIL | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/lnav-0.14.1-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | lnav 0.14.1-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/lnav-0.14.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | lnav 0.14.1-r2 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/lnav-0.14.1-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | lnav 0.14.1-r3 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/lnav-0.14.1-r3.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | lnav 0.14.1-r4 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/lnav-0.14.1-r4.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **0.14.1**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add lnav=<version>`), sources in `ported/lnav/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates lnav`; port one with `scripts/port-update lnav`.

<details><summary>recipe.sh</summary>

```bash
# lnav: a viewer for log files in the terminal. It recognises the formats,
# merges several files by time, filters, colours, and answers SQL queries
# about the messages (SQLite).
VERSION=0.14.1
TARBALL=https://github.com/tstack/lnav/releases/download/v0.14.1/lnav-0.14.1.tar.gz
SHA256=870c896a6973e1e973007be1d66bba3aef23b2aa68411fb5cc85bb7dd21a7fb0
DEPS="pcre2 sqlite curl libarchive libunistring bzip2 zlib"
BUILDSYS=autotools
# --without-cargo: no Rust parts (queries written in PRQL).
# LIBCURL_CPPFLAGS comes before the directories of the bundled libraries: with
# the directory of all ports there, another version of fmt would be used.
# curl: the library named here, not what a curl-config of the build machine
# says; pcre2 likewise (it would add /usr/include). re2c: the generated
# scanners come with the release.
CONF_ENV=( LIBS="-lregex" LIBCURL=-lcurl LIBCURL_CPPFLAGS=-D_QNX_SOURCE _libcurl_config="$STAGE$PREFIX/bin/curl-config"
           ac_cv_path_CARGO_CMD= ac_cv_path_CXXBRIDGE= ac_cv_path_RE2C_CMD= ac_cv_path_WINDRES= )
# qcc does not take the options that write dependency files.
CONF_ARGS_EXTRA=( --disable-dependency-tracking --without-cargo --with-pcre2="$STAGE$PREFIX" --without-jemalloc --disable-system-paths --disable-static )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
