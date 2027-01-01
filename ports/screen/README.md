# screen 5.0.4

> Terminal multiplexer (GNU Screen)

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://ftp.gnu.org/gnu/screen/screen-5.0.4.tar.gz |
| SHA-256 | `8abd465f20e7f5e0eb506557bfdb8f9dea411667a34403aad20b6391c718aa21` |
| Build system | GNU Autotools |
| QNX patches | 5 |
| Build dependencies | [`ncurses`](../ncurses/) [`libxcrypt`](../libxcrypt/) |
| Run-time dependencies | [`libxcrypt`](../libxcrypt/) [`ncurses`](../ncurses/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_screen`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `screen` (programs, shared libraries, run-time data) and `screen-dev` (headers, pkg-config/CMake files, static libraries; needs `screen`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`screen`](https://openqnx.github.io/oss/package/x86_64/screen.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/screen.html)) · [`screen-dev`](https://openqnx.github.io/oss/package/x86_64/screen-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/screen-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add screen` (dependencies come along); one version: `apk add screen=<version>` | `apk del screen` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install screen` (dependencies first) | `oss-get remove screen` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`screen-dev` the same way, by its own name (`apk add screen-dev`, `oss-get install screen-dev`, by hand with its own file and list `screen-dev.list`); remove it before `screen`, which it needs.

```sh
# on the QNX target, as root
apk add screen screen-dev
apk add qnx-test-screen && /usr/local/bin/qnx-port-tests/test_screen    # its on-target test, from tests-8.0.6-<arch>-s-z
apk del screen screen-dev qnx-test-screen
```

By hand (B-2), from the release `packages-8.0.6-<arch>-s-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-s-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/screen.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/screen.list
rm var/lib/manual/screen.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild screen` performs exactly the same steps (2–5) in one command.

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
./scripts/qnxbuild ncurses libxcrypt
```

### 2. Get the upstream source

```bash
URL=https://ftp.gnu.org/gnu/screen/screen-5.0.4.tar.gz
mkdir -p dist src/screen
curl -fL -o dist/$(basename $URL) $URL
echo "8abd465f20e7f5e0eb506557bfdb8f9dea411667a34403aad20b6391c718aa21  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/screen --strip-components=1
```

### 3. Apply the QNX patches

5 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/screen < ports/screen/patches/0001-qnx-openpty.patch
patch -p1 -d src/screen < ports/screen/patches/0002-termcap-strchr.patch
patch -p1 -d src/screen < ports/screen/patches/0003-qnx-no-explicit-bzero.patch
patch -p1 -d src/screen < ports/screen/patches/0004-qnx-no-tioccons.patch
patch -p1 -d src/screen < ports/screen/patches/0005-qnx-no-pty-packet-mode.patch
```

**[`0001-qnx-openpty.patch`](patches/0001-qnx-openpty.patch)** — Declare openpty() on QNX.

> QNX declares openpty() and forkpty() in <unix.h>; it has no <pty.h>,
> <util.h> or <libutil.h>. configure finds openpty() in libc, but pty.c then
> calls it with no prototype. An implicit declaration is an error from GCC 14
> on and hides argument type mistakes before that. <unix.h> itself cannot be
> included: it pulls in the SDP's <termcap.h>, whose tgetent()/tgoto()/tputs()
> prototypes (char *) conflict with the const ones screen declares in term.h.
> Declare openpty() with the prototype from <unix.h> instead.

Touches: `pty.c` · Upstream status: QNX-specific

**[`0002-termcap-strchr.patch`](patches/0002-termcap-strchr.patch)** — Use strchr() instead of the legacy index() in termcap.c.

> QNX's C library has no index() at all (not in <strings.h>, not in libc):
> termcap.c compiled with an implicit int-returning declaration, which on a
> 64-bit target truncates the returned pointer, and the link fails. strchr()
> is the standard C function with the same meaning.

Touches: `termcap.c` · Upstream status: QNX-specific

**[`0003-qnx-no-explicit-bzero.patch`](patches/0003-qnx-no-explicit-bzero.patch)** — Clear the password structure without explicit_bzero() on QNX.

> screen 5.0.4 clears the structure that holds the "su" passwords with
> explicit_bzero() before freeing it (process.c, suFin()), on every system
> but NetBSD and macOS. QNX 8.0's C library has no explicit_bzero() (it is
> only declared for io-sock driver code in <devs/sys/systm.h>), so the
> compile has an implicit declaration and the link fails. On QNX clear the
> bytes through a volatile pointer, which the compiler may not drop, instead
> of skipping the clearing as the NetBSD/macOS branch does.
>
> This replaces the 5.0.3 patch 0003 (getspnam): 5.0.4 selects the password
> database by system macro and QNX now takes the <shadow.h>/getspnam() path
> by default, so that patch is no longer needed.

Touches: `process.c` · Upstream status: QNX-specific

**[`0004-qnx-no-tioccons.patch`](patches/0004-qnx-no-tioccons.patch)** — Report "console on" as unsupported where TIOCCONS does not exist.

> The "console" command redirects the system console into a screen window
> with either Solaris' SRIOCSREDIR or the BSD/Linux TIOCCONS ioctl. QNX has
> neither (<sys/ioctl.h> lists TIOCCONS only as a comment), so tty.c does not
> compile. Where TIOCCONS is missing, "console on" now reports that console
> redirection is not supported instead of failing to build; everything else
> in screen is unaffected.

Touches: `tty.c` · Upstream status: QNX-specific

**[`0005-qnx-no-pty-packet-mode.patch`](patches/0005-qnx-no-pty-packet-mode.patch)** — Do not use pseudo terminal packet mode on QNX.

> QNX's <sys/ioctl.h> defines TIOCPKT, but its pseudo terminal driver
> (devc-pty) does not implement packet mode: the ioctl fails with ENOTTY.
> screen treats that as a fatal error, so no window could be opened and every
> new session ended at once, with exit status 0 and no message. Undefine
> TIOCPKT in the two files that test for it: window.c, which turns packet mode
> on and strips the packet header from what it reads, and ansi.c, which then
> takes the flow control rules screen has for systems without packet mode.

Touches: `ansi.c`, `window.c` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/screen; B=build/$QNX_ARCH/screen; mkdir -p $B
```

```bash
do_build() { make -C "$B" -j"$(nproc)" SOURCE_DATE_EPOCH=1797885737; }
```

```bash
do_install() {
  make -C "$B" DESTDIR="$STAGE" SOURCE_DATE_EPOCH=1797885737 install || return 1
  chmod 0755 "$STAGE$PREFIX/bin/screen-$VERSION"
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- screen: GNU Screen, the terminal multiplexer (detachable sessions, several windows on one terminal). Tarball checked against its GNU signature (key 7832918905C6D316DFB54313898D726C87C5AFE3, Alexander Naumov).
- ncurses: the terminal database screen reads through tgetent(). libxcrypt: QNX's <unistd.h> declares crypt() but libc does not implement it; the screen lock (C-a x) checks the password with it.
- --disable-pam: QNX has no libpam for applications. The lock falls back to getspnam(). utmp stays off (the default): QNX 8 has no utmpx, so windows are not registered as logins. The socket directory stays the default $HOME/.screen (mode 0700, created on first use, $SCREENDIR overrides it): writable by every user, no system directory or setuid needed.
- configure takes the first library with tgetent(): the SDP's own libtermcap would win. Use the ncursesw built here. crypt() comes from libxcrypt (see DEPS).
- "screen -v" prints the build date: pin it to the release (2026-12-21) so rebuilds are identical.
- The upstream install chowns the binary to root and makes it setuid 4755 when the build runs as root (as it does in the build container). Without utmp and with the socket in $HOME screen needs no privileges, so the package installs an ordinary 0755 binary.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH screen`.

### 5. What it installs

22 files under `/usr/local`, 2 programs.

```
/usr/local/bin/screen
/usr/local/bin/screen-5.0.4
```

The complete list is `stage/<arch>/.manifest/screen` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa screen
ls dists/8.0/*/ | grep '^screen-'
```

This writes `screen-<ver>-r0.tar.gz` (run time) and `screen-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add screen
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/screen-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/screen-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_screen`](../../tests/src/) links screen the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-screen`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-s-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-screen
/usr/local/bin/qnx-port-tests/test_screen
```

```
== screen ==
  ok   ...
PASS screen
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_screen` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_screen`](../../tests/src/) -- a program linked against screen the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - -v: …
   - --help prints the usage ($(echo
   - -dmS qnx /bin/sh: detached session started
   - socket directory created, mode 0700
   - -ls shows the detached session
   - -X stuff ran a command; -X hardcopy shows sum=42
   - -X screen opened window 1; its output read back
   - -X title
   - -X sessionname renamed the session
   - -X quit ended the session

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | screen 5.0.4-r0 | ❌ FAIL | 2026-12-25 | [log](../../tests/logs/8.0.6/aarch64le/screen-5.0.4-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | screen 5.0.4-r1 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/aarch64le/screen-5.0.4-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | screen 5.0.4-r2 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/screen-5.0.4-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | screen 5.0.4-r0 | ❌ FAIL | 2026-12-25 | [log](../../tests/logs/8.0.6/x86_64/screen-5.0.4-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | screen 5.0.4-r1 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/x86_64/screen-5.0.4-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | screen 5.0.4-r2 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/screen-5.0.4-r2.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **5.0.4**. Kept from earlier: `5.0.3` ([recipe and patches](versions/5.0.3/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add screen=<version>`), sources in `ported/screen/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates screen`; port one with `scripts/port-update screen`.

<details><summary>recipe.sh</summary>

```bash
# screen: GNU Screen, the terminal multiplexer (detachable sessions, several windows on one terminal).
# Tarball checked against its GNU signature (key 7832918905C6D316DFB54313898D726C87C5AFE3, Alexander Naumov).
VERSION=5.0.4
TARBALL=https://ftp.gnu.org/gnu/screen/screen-5.0.4.tar.gz
SHA256=8abd465f20e7f5e0eb506557bfdb8f9dea411667a34403aad20b6391c718aa21
# ncurses: the terminal database screen reads through tgetent().
# libxcrypt: QNX's <unistd.h> declares crypt() but libc does not implement it; the
# screen lock (C-a x) checks the password with it.
DEPS="ncurses libxcrypt"
BUILDSYS=autotools
# --disable-pam: QNX has no libpam for applications. The lock falls back to getspnam().
# utmp stays off (the default): QNX 8 has no utmpx, so windows are not registered as logins.
# The socket directory stays the default $HOME/.screen (mode 0700, created on first use,
# $SCREENDIR overrides it): writable by every user, no system directory or setuid needed.
CONF_ARGS_EXTRA=( --disable-pam )
# configure takes the first library with tgetent(): the SDP's own libtermcap would win.
# Use the ncursesw built here. crypt() comes from libxcrypt (see DEPS).
CONF_ENV=( ac_cv_search_tgetent=-lncursesw ac_cv_search_crypt=-lcrypt )
# "screen -v" prints the build date: pin it to the release (2026-12-21) so rebuilds are identical.
do_build() { make -C "$B" -j"$(nproc)" SOURCE_DATE_EPOCH=1797885737; }
# The upstream install chowns the binary to root and makes it setuid 4755 when the build
# runs as root (as it does in the build container). Without utmp and with the socket in
# $HOME screen needs no privileges, so the package installs an ordinary 0755 binary.
do_install() {
  make -C "$B" DESTDIR="$STAGE" SOURCE_DATE_EPOCH=1797885737 install || return 1
  chmod 0755 "$STAGE$PREFIX/bin/screen-$VERSION"
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
