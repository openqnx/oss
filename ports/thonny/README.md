# thonny 5.0.1

> Python IDE for beginners (tkinter)

**🟡 Runtime-standalone** — Needs other components **to build** (listed below), but what it installs runs on the target **on its own**.

| | |
|---|---|
| Upstream | https://files.pythonhosted.org/packages/28/6a/eaa680dc6b51fd82a4cc33d0f50e02b53714a39b7c1daf5751c4ffefd9bd/thonny-5.0.1-py3-none-any.whl |
| SHA-256 | `94eb9fc3d9f45acffcda51c17e75f56bb4b14427fee0467e14fb4f6210c33041` |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | [`python3`](../python3/) [`python3-tkinter`](../python3-tkinter/) [`python3-jedi`](../python3-jedi/) [`python3-packaging`](../python3-packaging/) [`python3-setuptools`](../python3-setuptools/) [`python3-pyserial`](../python3-pyserial/) [`python3-docutils`](../python3-docutils/) [`python3-asttokens`](../python3-asttokens/) [`python3-send2trash`](../python3-send2trash/) [`python3-wheel`](../python3-wheel/) |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_thonny`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `thonny`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`thonny`](https://openqnx.github.io/oss/package/x86_64/thonny.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/thonny.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add thonny` (dependencies come along); one version: `apk add thonny=<version>` | `apk del thonny` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install thonny` (dependencies first) | `oss-get remove thonny` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-thonny && /usr/local/bin/qnx-port-tests/test_thonny    # its on-target test, from tests-8.0.6-<arch>-s-z
apk del thonny qnx-test-thonny
```

By hand (B-2), from the release `packages-8.0.6-<arch>-s-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-s-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/thonny.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/thonny.list
rm var/lib/manual/thonny.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild thonny` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (41 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild python3 python3-tkinter python3-jedi python3-packaging python3-setuptools python3-pyserial python3-docutils python3-asttokens python3-send2trash python3-wheel
```

<details><summary>Full build chain (41)</summary>

[`brotli`](../brotli/) [`bzip2`](../bzip2/) [`expat`](../expat/) [`fontconfig`](../fontconfig/) [`freetype`](../freetype/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libpng`](../libpng/) [`libunistring`](../libunistring/) [`libx11`](../libx11/) [`libxau`](../libxau/) [`libxcb`](../libxcb/) [`libxdmcp`](../libxdmcp/) [`libxft`](../libxft/) [`libxrender`](../libxrender/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`pthread-stubs`](../pthread-stubs/) [`python3`](../python3/) [`python3-asttokens`](../python3-asttokens/) [`python3-docutils`](../python3-docutils/) [`python3-jedi`](../python3-jedi/) [`python3-packaging`](../python3-packaging/) [`python3-parso`](../python3-parso/) [`python3-pyserial`](../python3-pyserial/) [`python3-send2trash`](../python3-send2trash/) [`python3-setuptools`](../python3-setuptools/) [`python3-tkinter`](../python3-tkinter/) [`python3-wheel`](../python3-wheel/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`tcl`](../tcl/) [`tk`](../tk/) [`xcb-proto`](../xcb-proto/) [`xorgproto`](../xorgproto/) [`xtrans`](../xtrans/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
URL=https://files.pythonhosted.org/packages/28/6a/eaa680dc6b51fd82a4cc33d0f50e02b53714a39b7c1daf5751c4ffefd9bd/thonny-5.0.1-py3-none-any.whl
mkdir -p dist src/thonny
curl -fL -o dist/$(basename $URL) $URL
echo "94eb9fc3d9f45acffcda51c17e75f56bb4b14427fee0467e14fb4f6210c33041  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/thonny --strip-components=1
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/thonny; B=build/$QNX_ARCH/thonny; mkdir -p $B
```

```bash
do_build() { :; }
```

```bash
do_install() {
  qnx_py_install_pure || return 1
  install -d "$STAGE$PREFIX/bin" "$STAGE$PREFIX/share/applications" "$STAGE$PREFIX/share/icons/hicolor/256x256/apps" || return 1
  cat > "$STAGE$PREFIX/bin/thonny" <<SCRIPT || return 1
#!$PREFIX/bin/python3
import sys
from thonny import launch
if __name__ == "__main__":
    sys.exit(launch())
SCRIPT
  chmod 755 "$STAGE$PREFIX/bin/thonny"
  install -m 644 "$STAGE$PREFIX/lib/python$QNX_PYV/site-packages/thonny/res/thonny.png" \
    "$STAGE$PREFIX/share/icons/hicolor/256x256/apps/thonny.png" || return 1
  cat > "$STAGE$PREFIX/share/applications/org.thonny.Thonny.desktop" <<'DESKTOP'
[Desktop Entry]
Type=Application
Name=Thonny
GenericName=Python IDE
Comment=Python IDE for beginners
Exec=thonny %F
Icon=thonny
Terminal=false
StartupWMClass=Thonny
Categories=Development;IDE;Education;
MimeType=text/x-python;
Keywords=programming;education;
DESKTOP
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- Thonny: a Python IDE for beginners -- editor with syntax-error highlighting, a shell, a debugger that steps through expressions, variable and heap views, and MicroPython/CircuitPython support over a serial port. Pure Python on tkinter: its window is drawn by Tk, on an X server (Xwayland on a Wayland desktop). Installed from the published wheel.
- python3-tkinter: the _tkinter module (and tk). jedi: completion. pyserial: the MicroPython back ends. docutils: the help pages. asttokens: the debugger's expression stepping. send2trash: the file browser's delete. pylint and mypy, which the wheel also lists, only feed the optional "Assistant" view (run as "python3 -m pylint/mypy" when installed) and are not components here.
- The wheel declares its launcher as a gui_scripts entry point (thonny = thonny:launch), which pip turns into bin/thonny at install time; unpacking a wheel does not, so the launcher is written here, with a desktop entry and the icon from the package.
- !$PREFIX/bin/python3

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH thonny`.

### 5. What it installs

850 files under `/usr/local`, 1 programs.

```
/usr/local/bin/thonny
```

The complete list is `stage/<arch>/.manifest/thonny` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa thonny
ls dists/8.0/*/ | grep '^thonny-'
```

This writes `thonny-<ver>-r0.tar.gz` (run time), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add thonny
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/thonny-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/thonny-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_thonny`](../../tests/src/) links thonny the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-thonny`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-s-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-thonny
/usr/local/bin/qnx-port-tests/test_thonny
```

```
== thonny ==
  ok   ...
PASS thonny
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_thonny` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_thonny`](../../tests/src/) -- a program linked against thonny the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - import thonny: version …
   - bin/thonny launcher installed
   - desktop entry installed
   - icon installed
   - tkinter, jedi, serial, docutils, asttokens, send2trash and Thonny's modules import
   - headless X server :… up
   - Thonny's main window is registered on the X server (after …s)
   - Thonny keeps running
   - front-end log written
   - the Python back end started (backend.log)

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | thonny 5.0.1-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/thonny-5.0.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | thonny 5.0.1-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/thonny-5.0.1-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **5.0.1**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add thonny=<version>`), sources in `ported/thonny/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates thonny`; port one with `scripts/port-update thonny`.

<details><summary>recipe.sh</summary>

```bash
# Thonny: a Python IDE for beginners -- editor with syntax-error
# highlighting, a shell, a debugger that steps through expressions, variable
# and heap views, and MicroPython/CircuitPython support over a serial port.
# Pure Python on tkinter: its window is drawn by Tk, on an X server
# (Xwayland on a Wayland desktop). Installed from the published wheel.
VERSION=5.0.1
TARBALL=https://files.pythonhosted.org/packages/28/6a/eaa680dc6b51fd82a4cc33d0f50e02b53714a39b7c1daf5751c4ffefd9bd/thonny-5.0.1-py3-none-any.whl
SHA256=94eb9fc3d9f45acffcda51c17e75f56bb4b14427fee0467e14fb4f6210c33041
# python3-tkinter: the _tkinter module (and tk). jedi: completion. pyserial: the
# MicroPython back ends. docutils: the help pages. asttokens: the debugger's
# expression stepping. send2trash: the file browser's delete.
# pylint and mypy, which the wheel also lists, only feed the optional
# "Assistant" view (run as "python3 -m pylint/mypy" when installed) and are
# not components here.
DEPS="python3 python3-tkinter python3-jedi python3-packaging python3-setuptools python3-pyserial python3-docutils python3-asttokens python3-send2trash python3-wheel"
RUNTIME_DEPS="python3 python3-tkinter python3-jedi python3-packaging python3-setuptools python3-pyserial python3-docutils python3-asttokens python3-send2trash python3-wheel"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
# The wheel declares its launcher as a gui_scripts entry point
# (thonny = thonny:launch), which pip turns into bin/thonny at install time;
# unpacking a wheel does not, so the launcher is written here, with a
# desktop entry and the icon from the package.
do_install() {
  qnx_py_install_pure || return 1
  install -d "$STAGE$PREFIX/bin" "$STAGE$PREFIX/share/applications" "$STAGE$PREFIX/share/icons/hicolor/256x256/apps" || return 1
  cat > "$STAGE$PREFIX/bin/thonny" <<SCRIPT || return 1
#!$PREFIX/bin/python3
import sys
from thonny import launch
if __name__ == "__main__":
    sys.exit(launch())
SCRIPT
  chmod 755 "$STAGE$PREFIX/bin/thonny"
  install -m 644 "$STAGE$PREFIX/lib/python$QNX_PYV/site-packages/thonny/res/thonny.png" \
    "$STAGE$PREFIX/share/icons/hicolor/256x256/apps/thonny.png" || return 1
  cat > "$STAGE$PREFIX/share/applications/org.thonny.Thonny.desktop" <<'DESKTOP'
[Desktop Entry]
Type=Application
Name=Thonny
GenericName=Python IDE
Comment=Python IDE for beginners
Exec=thonny %F
Icon=thonny
Terminal=false
StartupWMClass=Thonny
Categories=Development;IDE;Education;
MimeType=text/x-python;
Keywords=programming;education;
DESKTOP
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
