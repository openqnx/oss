# w3m 0.5.3+git20230121

> w3m: text-mode web browser and pager

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/tats/w3m/archive/refs/tags/v0.5.3%2Bgit20230121.tar.gz |
| SHA-256 | `fdc7d55d3c0104db26aa9759db34f37e5eee03f44c868796e3bbfb8935c96e39` |
| Build system | GNU Autotools |
| QNX patches | 1 |
| Build dependencies | [`bdwgc`](../bdwgc/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`zlib`](../zlib/) |
| Run-time dependencies | [`bdwgc`](../bdwgc/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`zlib`](../zlib/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_w3m`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `w3m` (programs, shared libraries, run-time data) and `w3m-dev` (headers, pkg-config/CMake files, static libraries; needs `w3m`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`w3m`](https://openqnx.github.io/oss/package/x86_64/w3m.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/w3m.html)) · [`w3m-dev`](https://openqnx.github.io/oss/package/x86_64/w3m-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/w3m-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add w3m` (dependencies come along); one version: `apk add w3m=<version>` | `apk del w3m` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install w3m` (dependencies first) | `oss-get remove w3m` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`w3m-dev` the same way, by its own name (`apk add w3m-dev`, `oss-get install w3m-dev`, by hand with its own file and list `w3m-dev.list`); remove it before `w3m`, which it needs.

```sh
# on the QNX target, as root
apk add w3m w3m-dev
apk add qnx-test-w3m && /usr/local/bin/qnx-port-tests/test_w3m    # its on-target test, from tests-8.0.6-<arch>-s-z
apk del w3m w3m-dev qnx-test-w3m
```

By hand (B-2), from the release `packages-8.0.6-<arch>-s-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-s-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/w3m.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/w3m.list
rm var/lib/manual/w3m.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild w3m` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (4 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild bdwgc ncurses openssl zlib
```

### 2. Get the upstream source

```bash
URL=https://github.com/tats/w3m/archive/refs/tags/v0.5.3%2Bgit20230121.tar.gz
mkdir -p dist src/w3m
curl -fL -o dist/$(basename $URL) $URL
echo "fdc7d55d3c0104db26aa9759db34f37e5eee03f44c868796e3bbfb8935c96e39  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/w3m --strip-components=1
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/w3m < ports/w3m/patches/0001-no-build-machine-libraries.patch
```

**[`0001-no-build-machine-libraries.patch`](patches/0001-no-build-machine-libraries.patch)** — Do not look for libraries on the build machine

> This is a change for QNX, which w3m is cross-compiled for. configure looks for
> libbsd, libsocket, libnsl, libdl and others by their file names in /lib and
> /usr/lib, the directories of the build machine, and links those it finds.
> Leave the search out in a cross build.

Touches: `configure.ac`, `configure` · Upstream status: Pending

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/w3m; B=build/$QNX_ARCH/w3m; mkdir -p $B
```

```bash
do_build() {
  local h="$B/buildhost"; mkdir -p "$h"
  cat > "$h/gc.h" <<'EOF'
#include <stdlib.h>
#define GC_INIT() ((void)0)
#define GC_malloc(n) calloc(1, n)
#define GC_MALLOC(n) calloc(1, n)
#define GC_MALLOC_ATOMIC(n) calloc(1, n)
#define GC_REALLOC(p, n) realloc(p, n)
#define GC_free(p) free(p)
EOF
  gcc -w -O1 -I"$h" -I"$B" -I"$S" -I"$S/libwc" -DDUMMY -o "$B/mktable" \
    "$S/mktable.c" "$S/entity.c" "$S/Str.c" "$S/hash.c" "$S/myctype.c" || return 1
  make -k -C "$B" -o mktable all
}
```

```bash
do_install() {
  make -C "$B" -o mktable DESTDIR="$STAGE" install
  install -Dm644 "$S/COPYING" "$STAGE$PREFIX/share/licenses/w3m/COPYING"
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- w3m: a web browser and pager for the terminal: tables, frames, forms, tabs, cookies, HTTPS; "w3m -dump page.html" prints a page as text. The source is the w3m that Debian maintains (tats/w3m): the last release of the original project, 0.5.3, is of 2011.
- A run test: QNX has the POSIX setpgrp(void).
- mktable makes tables during the build and has to run on the build machine: compile it there, with malloc() in place of the garbage collector, and tell make (-o) not to make it again.
- include <stdlib.h> define GC_INIT() ((void)0) define GC_malloc(n) calloc(1, n) define GC_MALLOC(n) calloc(1, n) define GC_MALLOC_ATOMIC(n) calloc(1, n) define GC_REALLOC(p, n) realloc(p, n) define GC_free(p) free(p)

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH w3m`.

### 5. What it installs

22 files under `/usr/local`, 2 programs.

```
/usr/local/bin/w3m
/usr/local/bin/w3mman
```

The complete list is `stage/<arch>/.manifest/w3m` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa w3m
ls dists/8.0/*/ | grep '^w3m-'
```

This writes `w3m-<ver>-r0.tar.gz` (run time) and `w3m-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add w3m
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/w3m-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/w3m-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_w3m`](../../tests/src/) links w3m the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-w3m`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-s-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-w3m
/usr/local/bin/qnx-port-tests/test_w3m
```

```
== w3m ==
  ok   ...
PASS w3m
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_w3m` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_w3m`](../../tests/src/) -- a program linked against w3m the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - heading and entity
   - list
   - table row on one line
   - link text, <end>, UTF-8
   - links numbered
   - 20000 table rows
   - gzip
   - -dump_source

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | w3m 0.5.3_git-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/aarch64le/w3m-0.5.3_git-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | w3m 0.5.3_git-r0 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/w3m-0.5.3_git-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | w3m 0.5.3_git-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/w3m-0.5.3_git-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | w3m 0.5.3_git-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/w3m-0.5.3_git-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **0.5.3+git20230121**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add w3m=<version>`), sources in `ported/w3m/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates w3m`; port one with `scripts/port-update w3m`.

<details><summary>recipe.sh</summary>

```bash
# w3m: a web browser and pager for the terminal: tables, frames, forms, tabs,
# cookies, HTTPS; "w3m -dump page.html" prints a page as text.
#
# The source is the w3m that Debian maintains (tats/w3m): the last release of
# the original project, 0.5.3, is of 2011.
VERSION=0.5.3+git20230121
TARBALL=https://github.com/tats/w3m/archive/refs/tags/v0.5.3%2Bgit20230121.tar.gz
SHA256=fdc7d55d3c0104db26aa9759db34f37e5eee03f44c868796e3bbfb8935c96e39
DEPS="bdwgc ncurses openssl zlib"
BUILDSYS=autotools
# A run test: QNX has the POSIX setpgrp(void).
CONF_ENV=( ac_cv_func_setpgrp_void=yes )
CONF_ARGS_EXTRA=( --with-gc="$STAGE$PREFIX" --with-ssl="$STAGE$PREFIX" --with-termlib=ncurses
  --sysconfdir=/usr/local/etc
  # Pictures in the terminal need imlib2 or GTK 2 and X11.
  --disable-image --disable-nls
  --with-editor=/usr/local/bin/nano --with-browser=/usr/local/bin/xdg-open )
# mktable makes tables during the build and has to run on the build machine:
# compile it there, with malloc() in place of the garbage collector, and tell
# make (-o) not to make it again.
do_build() {
  local h="$B/buildhost"; mkdir -p "$h"
  cat > "$h/gc.h" <<'EOF'
#include <stdlib.h>
#define GC_INIT() ((void)0)
#define GC_malloc(n) calloc(1, n)
#define GC_MALLOC(n) calloc(1, n)
#define GC_MALLOC_ATOMIC(n) calloc(1, n)
#define GC_REALLOC(p, n) realloc(p, n)
#define GC_free(p) free(p)
EOF
  gcc -w -O1 -I"$h" -I"$B" -I"$S" -I"$S/libwc" -DDUMMY -o "$B/mktable" \
    "$S/mktable.c" "$S/entity.c" "$S/Str.c" "$S/hash.c" "$S/myctype.c" || return 1
  make -k -C "$B" -o mktable all
}
do_install() {
  make -C "$B" -o mktable DESTDIR="$STAGE" install
  install -Dm644 "$S/COPYING" "$STAGE$PREFIX/share/licenses/w3m/COPYING"
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
