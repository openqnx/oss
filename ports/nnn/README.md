# nnn 5.3

> Small and fast terminal file manager

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/jarun/nnn/releases/download/v5.3/nnn-v5.3.tar.gz |
| SHA-256 | `c626d57d0aaa5effe04a7e8c24ec9000bc3aca012461b821ecd3c81f5131bb6d` |
| Build system | custom (see recipe) |
| QNX patches | 2 |
| Build dependencies | [`ncurses`](../ncurses/) |
| Run-time dependencies | [`ncurses`](../ncurses/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_nnn`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `nnn` (programs, shared libraries, run-time data) and `nnn-dev` (headers, pkg-config/CMake files, static libraries; needs `nnn`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`nnn`](https://openqnx.github.io/oss/package/x86_64/nnn.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/nnn.html)) · [`nnn-dev`](https://openqnx.github.io/oss/package/x86_64/nnn-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/nnn-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add nnn` (dependencies come along); one version: `apk add nnn=<version>` | `apk del nnn` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install nnn` (dependencies first) | `oss-get remove nnn` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`nnn-dev` the same way, by its own name (`apk add nnn-dev`, `oss-get install nnn-dev`, by hand with its own file and list `nnn-dev.list`); remove it before `nnn`, which it needs.

```sh
# on the QNX target, as root
apk add nnn nnn-dev
apk add qnx-test-nnn && /usr/local/bin/qnx-port-tests/test_nnn    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del nnn nnn-dev qnx-test-nnn
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/nnn.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/nnn.list
rm var/lib/manual/nnn.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild nnn` performs exactly the same steps (2–5) in one command.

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
URL=https://github.com/jarun/nnn/releases/download/v5.3/nnn-v5.3.tar.gz
mkdir -p dist src/nnn
curl -fL -o dist/$(basename $URL) $URL
echo "c626d57d0aaa5effe04a7e8c24ec9000bc3aca012461b821ecd3c81f5131bb6d  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/nnn --strip-components=1
```

### 3. Apply the QNX patches

2 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/nnn < ports/nnn/patches/0001-no-d_type-no-fts.patch
patch -p1 -d src/nnn < ports/nnn/patches/0002-qnx-wcswidth.patch
```

**[`0001-no-d_type-no-fts.patch`](patches/0001-no-d_type-no-fts.patch)** — Build where struct dirent has no d_type, and without <fts.h>.

> QNX's struct dirent does not carry the type of an entry. The directory list
> already had a branch for such systems (Solaris, Haiku), which asks fstatat()
> for every entry; use it on QNX too, and give the disk usage count the same
> choice: it read d_type on every system.
>
> <fts.h>, which QNX does not have, is a leftover: directories are walked with
> readdir() since the fts functions were dropped.

Touches: `src/nnn.c` · Upstream status: suitable for upstream

**[`0002-qnx-wcswidth.patch`](patches/0002-qnx-wcswidth.patch)** — Provide wcswidth() on QNX.

> QNX's C library has wcwidth() but no wcswidth(). Add it for this file as
> POSIX defines it: the sum of the widths, -1 if a character cannot be printed.

Touches: `src/nnn.c` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/nnn; B=build/$QNX_ARCH/nnn; mkdir -p $B
```

```bash
do_configure() { cp -a "$S/." "$B/"; }
```

```bash
do_build() { _make_nnn nnn; }
```

```bash
do_install() {
  _make_nnn DESTDIR="$STAGE" install
  local d="$STAGE$PREFIX/share" c="$B/misc/auto-completion"
  install -Dm644 "$c/bash/nnn-completion.bash" "$d/bash-completion/completions/nnn"
  install -Dm644 "$c/zsh/_nnn" "$d/zsh/site-functions/_nnn"
  install -Dm644 "$c/fish/nnn.fish" "$d/fish/vendor_completions.d/nnn.fish"
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- nnn: a small, fast file manager for the terminal: tabs, bookmarks, filter as you type, batch rename, disk usage view. It opens files with xdg-open (NNN_OPENER names another program) and uses other programs only for single actions: file, tar, sed. A directory shown is not refreshed by itself when another program changes it: nnn does that with Linux's inotify or the BSDs' kqueue. QNX's inotify needs a service to be running, without which nnn would not start; ^L reads the directory again.
- The headers of the ncurses this links with are in include/ncursesw; without that directory the SDP's own <curses.h> is found, of another ncurses. NCURSES_WIDECHAR: nnn sets it for Linux only. regcomp() is in libregex. Not in CPPFLAGS: the Makefile adds its own options to that.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH nnn`.

### 5. What it installs

5 files under `/usr/local`, 1 programs.

```
/usr/local/bin/nnn
```

The complete list is `stage/<arch>/.manifest/nnn` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa nnn
ls dists/8.0/*/ | grep '^nnn-'
```

This writes `nnn-<ver>-r0.tar.gz` (run time) and `nnn-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add nnn
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/nnn-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/nnn-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_nnn`](../../tests/src/) links nnn the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-nnn`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-nnn
/usr/local/bin/qnx-port-tests/test_nnn
```

```
== nnn ==
  ok   ...
PASS nnn
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_nnn` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_nnn`](../../tests/src/) -- a program linked against nnn the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - files on the screen
   - hidden file not shown
   - directory marked
   - ends with q
   - -H shows hidden files
   - -d shows the size

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | nnn 5.3-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/aarch64le/nnn-5.3-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | nnn 5.3-r0 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/nnn-5.3-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | nnn 5.3-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/nnn-5.3-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | nnn 5.3-r0 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/nnn-5.3-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **5.3**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add nnn=<version>`), sources in `ported/nnn/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates nnn`; port one with `scripts/port-update nnn`.

<details><summary>recipe.sh</summary>

```bash
# nnn: a small, fast file manager for the terminal: tabs, bookmarks, filter as
# you type, batch rename, disk usage view.
# It opens files with xdg-open (NNN_OPENER names another program) and uses
# other programs only for single actions: file, tar, sed.
# A directory shown is not refreshed by itself when another program changes it:
# nnn does that with Linux's inotify or the BSDs' kqueue. QNX's inotify needs a
# service to be running, without which nnn would not start; ^L reads the
# directory again.
VERSION=5.3
TARBALL=https://github.com/jarun/nnn/releases/download/v5.3/nnn-v5.3.tar.gz
SHA256=c626d57d0aaa5effe04a7e8c24ec9000bc3aca012461b821ecd3c81f5131bb6d
DEPS="ncurses"
BUILDSYS=custom
do_configure() { cp -a "$S/." "$B/"; }
# The headers of the ncurses this links with are in include/ncursesw; without
# that directory the SDP's own <curses.h> is found, of another ncurses.
# NCURSES_WIDECHAR: nnn sets it for Linux only. regcomp() is in libregex.
# Not in CPPFLAGS: the Makefile adds its own options to that.
_make_nnn() {
  make -C "$B" CC="qcc -V$QCC_TARGET -D_QNX_SOURCE -DNCURSES_WIDECHAR=1 $QNX_PREFIX_MAP_FLAGS" PREFIX="$PREFIX" \
    CFLAGS_CURSES="-I$STAGE_SYSROOT$PREFIX/include/ncursesw -I$STAGE_SYSROOT$PREFIX/include" \
    LDLIBS_CURSES="-L$STAGE_SYSROOT$PREFIX/lib -lncursesw -lregex" "$@"
}
do_build() { _make_nnn nnn; }
do_install() {
  _make_nnn DESTDIR="$STAGE" install
  local d="$STAGE$PREFIX/share" c="$B/misc/auto-completion"
  install -Dm644 "$c/bash/nnn-completion.bash" "$d/bash-completion/completions/nnn"
  install -Dm644 "$c/zsh/_nnn" "$d/zsh/site-functions/_nnn"
  install -Dm644 "$c/fish/nnn.fish" "$d/fish/vendor_completions.d/nnn.fish"
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
