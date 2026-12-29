# python3-tkinter 3.14.0

> Python's Tk interface: the _tkinter module for tkinter, turtle and IDLE

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://www.python.org/ftp/python/3.14.0/Python-3.14.0.tar.xz |
| SHA-256 | `2299dae542d395ce3883aca00d3c910307cd68e0b2f7336098c8e7b7eee9f3e9` |
| Build system | custom (see recipe) |
| QNX patches | 1 |
| Build dependencies | [`python3`](../python3/) [`tcl`](../tcl/) [`tk`](../tk/) |
| Run-time dependencies | [`tcl`](../tcl/) [`tk`](../tk/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_python3_tkinter`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `python3-tkinter` (programs, shared libraries, run-time data) and `python3-tkinter-dev` (headers, pkg-config/CMake files, static libraries; needs `python3-tkinter`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`python3-tkinter`](https://openqnx.github.io/oss/package/x86_64/python3-tkinter.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/python3-tkinter.html)) · [`python3-tkinter-dev`](https://openqnx.github.io/oss/package/x86_64/python3-tkinter-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/python3-tkinter-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add python3-tkinter` (dependencies come along); one version: `apk add python3-tkinter=<version>` | `apk del python3-tkinter` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install python3-tkinter` (dependencies first) | `oss-get remove python3-tkinter` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`python3-tkinter-dev` the same way, by its own name (`apk add python3-tkinter-dev`, `oss-get install python3-tkinter-dev`, by hand with its own file and list `python3-tkinter-dev.list`); remove it before `python3-tkinter`, which it needs.

```sh
# on the QNX target, as root
apk add python3-tkinter python3-tkinter-dev
apk add qnx-test-python3-tkinter && /usr/local/bin/qnx-port-tests/test_python3_tkinter    # its on-target test, from tests-8.0.6-<arch>-p
apk del python3-tkinter python3-tkinter-dev qnx-test-python3-tkinter
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/python3-tkinter.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/python3-tkinter.list
rm var/lib/manual/python3-tkinter.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild python3-tkinter` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (31 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild python3 tcl tk
```

<details><summary>Full build chain (31)</summary>

[`brotli`](../brotli/) [`bzip2`](../bzip2/) [`expat`](../expat/) [`fontconfig`](../fontconfig/) [`freetype`](../freetype/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libpng`](../libpng/) [`libunistring`](../libunistring/) [`libx11`](../libx11/) [`libxau`](../libxau/) [`libxcb`](../libxcb/) [`libxdmcp`](../libxdmcp/) [`libxft`](../libxft/) [`libxrender`](../libxrender/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`pthread-stubs`](../pthread-stubs/) [`python3`](../python3/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`tcl`](../tcl/) [`tk`](../tk/) [`xcb-proto`](../xcb-proto/) [`xorgproto`](../xorgproto/) [`xtrans`](../xtrans/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
URL=https://www.python.org/ftp/python/3.14.0/Python-3.14.0.tar.xz
mkdir -p dist src/python3-tkinter
curl -fL -o dist/$(basename $URL) $URL
echo "2299dae542d395ce3883aca00d3c910307cd68e0b2f7336098c8e7b7eee9f3e9  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/python3-tkinter --strip-components=1
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/python3-tkinter < ports/python3-tkinter/patches/0001-tkinter-include-sys-select-h.patch
```

**[`0001-tkinter-include-sys-select-h.patch`](patches/0001-tkinter-include-sys-select-h.patch)** — _tkinter: include <sys/select.h> and <sys/time.h> for select().

> _tkinter.c's Sleep() waits with select() on a struct timeval, but the file
> includes neither <sys/select.h> nor <sys/time.h>; it relies on <stdlib.h>
> or <sys/types.h> bringing them along, as glibc's do. QNX's headers do not,
> and the module stops with "storage size of 't' isn't known" and an
> implicit declaration of select(). POSIX names these two headers for
> select(), fd_set and struct timeval; configure has already looked for both.

Touches: `Modules/_tkinter.c` · Upstream status: Pending

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/python3-tkinter; B=build/$QNX_ARCH/python3-tkinter; mkdir -p $B
```

```bash
do_configure() { :; }
```

```bash
do_build() {
  cd "$B" || return 1
  local f CC="$QNX_HOST/usr/bin/qcc -V$QCC_TARGET" CFLAGS="-O2 -D_QNX_SOURCE"
  # WITH_APPINIT: as CPython's own build (Modules/Setup.stdlib.in) has it
  for f in _tkinter tkappinit; do
    $CC $CFLAGS -fPIC -DNDEBUG -DWITH_APPINIT=1 -I"$STAGE_SYSROOT$PREFIX/include" \
      -I"$STAGE_SYSROOT$PREFIX/include/python3.14" -I"$STAGE_SYSROOT$PREFIX/include/python3.14/internal" \
      -c "$S/Modules/$f.c" -o "$f.o" || return 1
  done
  $CC -shared -o _tkinter.cpython-314.so _tkinter.o tkappinit.o \
    -L"$STAGE_SYSROOT$PREFIX/lib" -ltk8.6 -ltcl8.6 || return 1
}
```

```bash
do_install() {
  install -Dm755 "$B/_tkinter.cpython-314.so" "$STAGE$PREFIX/lib/python3.14/lib-dynload/_tkinter.cpython-314.so" || return 1
  install -Dm644 "$S/LICENSE" "$STAGE$PREFIX/share/doc/python3-tkinter/LICENSE"
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- python3-tkinter: Python's _tkinter extension module, which tkinter, turtle and IDLE need. The python3 component carries their Python files but is built without this module, so that Python itself does not depend on Tk and the X11 client libraries. The module is compiled here from the same CPython source, against the installed python3 headers. Tk draws through Xlib: a tkinter program needs an X server (Xwayland on a Wayland desktop). tkinter.Tcl(), the interpreter alone, needs no display. apk add python3-tkinter python3 -m tkinter          # Tk's own demonstration window Keep the version equal to ports/python3 (test_python3_tkinter checks it).

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH python3-tkinter`.

### 5. What it installs

2 files under `/usr/local`.

The complete list is `stage/<arch>/.manifest/python3-tkinter` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa python3-tkinter
ls dists/8.0/*/ | grep '^python3-tkinter-'
```

This writes `python3-tkinter-<ver>-r0.tar.gz` (run time) and `python3-tkinter-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add python3-tkinter
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/python3-tkinter-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/python3-tkinter-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_python3_tkinter`](../../tests/src/) links python3-tkinter the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-python3-tkinter`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-p`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-python3-tkinter
/usr/local/bin/qnx-port-tests/test_python3_tkinter
```

```
== python3-tkinter ==
  ok   ...
PASS python3-tkinter
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_python3_tkinter` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_python3_tkinter`](../../tests/src/) -- a program linked against python3-tkinter the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - headless X server :… up
   - import _tkinter, tkinter
   - TclVersion and TkVersion are 8.6
   - Tcl() interpreter: info patchlevel 8.6.17
   - 2**100
   - fig
   - a Tcl error is raised as TclError with its message
   - encoding and clock commands (script library loaded)
   - Tk() without a display raises TclError
   - windowingsystem
   - screen is 640x480
   - label, entry, button, checkbutton packed and mapped
   - geometry('300x260'): the window is 300 wide
   - StringVar follows the entry; the label shows it
   - button command and checkbutton variable
   - a virtual event reaches its Python binding
   - after() timers run in mainloop(); quit() ends it
   - Canvas items: coords, bbox, find_all
   - 2.5
   - fonts: measure, metrics, families
   - PhotoImage: put and get pixels
   - ttk themes include clam and default
   - ttk button, combobox, progressbar
   - size
   - clipboard append/get
   - ... and 1 more

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-tkinter 3.14.0-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/python3-tkinter-3.14.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-tkinter 3.14.0-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/python3-tkinter-3.14.0-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **3.14.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add python3-tkinter=<version>`), sources in `ported/python3-tkinter/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates python3-tkinter`; port one with `scripts/port-update python3-tkinter`.

<details><summary>recipe.sh</summary>

```bash
# python3-tkinter: Python's _tkinter extension module, which tkinter, turtle
# and IDLE need. The python3 component carries their Python files but is built
# without this module, so that Python itself does not depend on Tk and the X11
# client libraries. The module is compiled here from the same CPython source,
# against the installed python3 headers.
#
# Tk draws through Xlib: a tkinter program needs an X server (Xwayland on a
# Wayland desktop). tkinter.Tcl(), the interpreter alone, needs no display.
#
#   apk add python3-tkinter
#   python3 -m tkinter          # Tk's own demonstration window
#
# Keep the version equal to ports/python3 (test_python3_tkinter checks it).
VERSION=3.14.0
TARBALL=https://www.python.org/ftp/python/3.14.0/Python-3.14.0.tar.xz
SHA256=2299dae542d395ce3883aca00d3c910307cd68e0b2f7336098c8e7b7eee9f3e9
DEPS="python3 tcl tk"
RUNTIME_DEPS="python3 tk"   # tk: the script library Tk_Init reads
BUILDSYS=custom
do_configure() { :; }
do_build() {
  cd "$B" || return 1
  local f CC="$QNX_HOST/usr/bin/qcc -V$QCC_TARGET" CFLAGS="-O2 -D_QNX_SOURCE"
  # WITH_APPINIT: as CPython's own build (Modules/Setup.stdlib.in) has it
  for f in _tkinter tkappinit; do
    $CC $CFLAGS -fPIC -DNDEBUG -DWITH_APPINIT=1 -I"$STAGE_SYSROOT$PREFIX/include" \
      -I"$STAGE_SYSROOT$PREFIX/include/python3.14" -I"$STAGE_SYSROOT$PREFIX/include/python3.14/internal" \
      -c "$S/Modules/$f.c" -o "$f.o" || return 1
  done
  $CC -shared -o _tkinter.cpython-314.so _tkinter.o tkappinit.o \
    -L"$STAGE_SYSROOT$PREFIX/lib" -ltk8.6 -ltcl8.6 || return 1
}
do_install() {
  install -Dm755 "$B/_tkinter.cpython-314.so" "$STAGE$PREFIX/lib/python3.14/lib-dynload/_tkinter.cpython-314.so" || return 1
  install -Dm644 "$S/LICENSE" "$STAGE$PREFIX/share/doc/python3-tkinter/LICENSE"
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
