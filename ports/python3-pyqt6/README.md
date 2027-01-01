# python3-pyqt6 6.12.2

> Python bindings for Qt 6 (QtCore, QtGui, QtWidgets, QtNetwork, QtQml, QtQuick and more), pyuic6, pylupdate6

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://files.pythonhosted.org/packages/7d/3a/3292d889d083f3edc9604d1a3d9c9b8d418239657c81eb93d55922cc0ae3/pyqt6-6.12.2.tar.gz |
| SHA-256 | `204397b3bdb604f675f196701136891aad757484945b76a69d6545819d07c903` |
| Build system | custom (see recipe) |
| QNX patches | 2 |
| Build dependencies | [`python3`](../python3/) [`python3-pyqt6-sip`](../python3-pyqt6-sip/) [`qt6`](../qt6/) |
| Run-time dependencies | [`libxkbcommon`](../libxkbcommon/) [`python3`](../python3/) [`qt6`](../qt6/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_python3_pyqt6`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `python3-pyqt6`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`python3-pyqt6`](https://openqnx.github.io/oss/package/x86_64/python3-pyqt6.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/python3-pyqt6.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add python3-pyqt6` (dependencies come along); one version: `apk add python3-pyqt6=<version>` | `apk del python3-pyqt6` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install python3-pyqt6` (dependencies first) | `oss-get remove python3-pyqt6` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-python3-pyqt6 && /usr/local/bin/qnx-port-tests/test_python3_pyqt6    # its on-target test, from tests-8.0.6-<arch>-p
apk del python3-pyqt6 qnx-test-python3-pyqt6
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/python3-pyqt6.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/python3-pyqt6.list
rm var/lib/manual/python3-pyqt6.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild python3-pyqt6` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (96 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild python3 python3-pyqt6-sip qt6
```

<details><summary>Full build chain (96)</summary>

[`aom`](../aom/) [`brotli`](../brotli/) [`bzip2`](../bzip2/) [`c-ares`](../c-ares/) [`cairo`](../cairo/) [`curl`](../curl/) [`dav1d`](../dav1d/) [`double-conversion`](../double-conversion/) [`e2fsprogs`](../e2fsprogs/) [`expat`](../expat/) [`fdk-aac`](../fdk-aac/) [`ffmpeg`](../ffmpeg/) [`file`](../file/) [`flac`](../flac/) [`fluidsynth`](../fluidsynth/) [`fontconfig`](../fontconfig/) [`freetype`](../freetype/) [`fribidi`](../fribidi/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`giflib`](../giflib/) [`glib`](../glib/) [`graphite2`](../graphite2/) [`gst-plugins-bad`](../gst-plugins-bad/) [`gst-plugins-base`](../gst-plugins-base/) [`gstreamer`](../gstreamer/) [`harfbuzz`](../harfbuzz/) [`icu`](../icu/) [`krb5`](../krb5/) [`lame`](../lame/) [`libarchive`](../libarchive/) [`libdrm-headers`](../libdrm-headers/) [`libdvdnav`](../libdvdnav/) [`libdvdread`](../libdvdread/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libjpeg-turbo`](../libjpeg-turbo/) [`libnice`](../libnice/) [`libogg`](../libogg/) [`libopenmpt`](../libopenmpt/) [`libpng`](../libpng/) [`libsndfile`](../libsndfile/) [`libsrtp`](../libsrtp/) [`libtheora`](../libtheora/) [`libtiff`](../libtiff/) [`libunistring`](../libunistring/) [`libuuid`](../libuuid/) [`libvorbis`](../libvorbis/) [`libvpx`](../libvpx/) [`libwebp`](../libwebp/) [`libx11`](../libx11/) [`libxau`](../libxau/) [`libxcb`](../libxcb/) [`libxdmcp`](../libxdmcp/) [`libxext`](../libxext/) [`libxft`](../libxft/) [`libxkbcommon`](../libxkbcommon/) [`libxml2`](../libxml2/) [`libxrender`](../libxrender/) [`libxslt`](../libxslt/) [`lz4`](../lz4/) [`lzo`](../lzo/) [`mariadb-connector-c`](../mariadb-connector-c/) [`mpg123`](../mpg123/) [`ncurses`](../ncurses/) [`nghttp2`](../nghttp2/) [`nghttp3`](../nghttp3/) [`ngtcp2`](../ngtcp2/) [`openh264`](../openh264/) [`openssl`](../openssl/) [`opus`](../opus/) [`orc`](../orc/) [`pango`](../pango/) [`pcre2`](../pcre2/) [`pixman`](../pixman/) [`portaudio`](../portaudio/) [`postgresql`](../postgresql/) [`pthread-stubs`](../pthread-stubs/) [`python3`](../python3/) [`python3-pyqt6-sip`](../python3-pyqt6-sip/) [`qt6`](../qt6/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`srt`](../srt/) [`svt-av1`](../svt-av1/) [`usrsctp`](../usrsctp/) [`wayland`](../wayland/) [`wayland-protocols`](../wayland-protocols/) [`x264`](../x264/) [`x265`](../x265/) [`xcb-proto`](../xcb-proto/) [`xorgproto`](../xorgproto/) [`xtrans`](../xtrans/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
URL=https://files.pythonhosted.org/packages/7d/3a/3292d889d083f3edc9604d1a3d9c9b8d418239657c81eb93d55922cc0ae3/pyqt6-6.12.2.tar.gz
mkdir -p dist src/python3-pyqt6
curl -fL -o dist/$(basename $URL) $URL
echo "204397b3bdb604f675f196701136891aad757484945b76a69d6545819d07c903  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/python3-pyqt6 --strip-components=1
```

### 3. Apply the QNX patches

2 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/python3-pyqt6 < ports/python3-pyqt6/patches/0001-qprocess-disablecoredumps-from-qt-6-9.patch
patch -p1 -d src/python3-pyqt6 < ports/python3-pyqt6/patches/0002-clipboard-is-a-qt-feature.patch
```

**[`0001-qprocess-disablecoredumps-from-qt-6-9.patch`](patches/0001-qprocess-disablecoredumps-from-qt-6-9.patch)** — QProcess: UnixProcessFlag::DisableCoreDumps only from Qt 6.9.

> The enumerator was added to QProcess::UnixProcessFlag in Qt 6.9, but the
> sip file lists it for every Qt from 6.6 on, so the generated code does
> not compile against Qt 6.8 ("'DisableCoreDumps' is not a member of
> 'QProcess::UnixProcessFlag'"). Give it the version condition the other
> Qt 6.9 enumerators have.

Touches: `sip/QtCore/qprocess.sip` · Upstream status: Pending

**[`0002-clipboard-is-a-qt-feature.patch`](patches/0002-clipboard-is-a-qt-feature.patch)** — Bind the clipboard only where Qt has one.

> Qt's own configuration turns the "clipboard" feature off for QNX, so
> QClipboard, QGuiApplication::clipboard() and the cut(), copy() and
> paste() slots of QLineEdit, QTextEdit and QPlainTextEdit do not exist
> there, and the generated code does not compile ("incomplete type
> 'QClipboard'"). Add a PyQt_Clipboard feature that the QtGui
> configuration test turns off when QT_NO_CLIPBOARD is defined, as is done
> for the session manager. ports/qt6 enables the feature, and the bindings
> then have the clipboard; a Qt built without it still gets working bindings.

Touches: `config-tests/cfgtest_QtGui.cpp`, `sip/QtCore/QtCoremod.sip`, `sip/QtGui/qclipboard.sip`, `sip/QtGui/qguiapplication.sip`, `sip/QtPdf/qpdflink.sip`, `sip/QtPdf/qpdfselection.sip` … · Upstream status: Pending

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/python3-pyqt6; B=build/$QNX_ARCH/python3-pyqt6; mkdir -p $B
```

```bash
do_configure() {
  local spec; case "$QNX_ARCH" in aarch64le) spec=qnx-aarch64le-qcc ;; x86_64) spec=qnx-x86-64-qcc ;; esac
  qnx_py_venv "sip==6.17.5" "PyQt-builder==1.22.0" || return 1
  cat > "$B/qt.conf" <<Q
[Paths]
Prefix=$STAGE$PREFIX
HostPrefix=$WS/hosttools/qt6-$QT_VER
HostBinaries=bin
HostLibraries=lib
HostLibraryExecutables=libexec
HostData=$STAGE$PREFIX
TargetSpec=$spec
HostSpec=linux-g++
Q
  printf '#!/bin/sh\nexec "%s" -qtconf "%s" "$@"\n' "$WS/hosttools/qt6-$QT_VER/bin/qmake6" "$B/qt.conf" > "$B/qmake" \
    && chmod 755 "$B/qmake" || return 1
  pyqt_cfgtests || return 1
  # PyQt-builder in the venv: take a configuration test's output from
  # $QNX_PYQT_CFGTEST_DIR when that is set, in place of running the test.
  "$B/venv/bin/python" - <<'PY' || return 1
import pyqtbuild.bindings as b
p = b.__file__
s = open(p).read()
old = "        self.project.run_command([test_exe, out_file], fatal=False)\n"
new = ("        if os.environ.get('QNX_PYQT_CFGTEST_DIR'):\n"
       "            import shutil\n"
       "            shutil.copyfile(os.path.join(os.environ['QNX_PYQT_CFGTEST_DIR'], test + '.out'), out_file)\n"
       "        else:\n"
       "            self.project.run_command([test_exe, out_file], fatal=False)\n")
if "QNX_PYQT_CFGTEST_DIR" not in s:
    assert s.count(old) == 1, "pyqtbuild/bindings.py: the line that runs the configuration test was not found"
    open(p, "w").write(s.replace(old, new))
print("pyqtbuild.bindings: configuration test answers come from QNX_PYQT_CFGTEST_DIR")
PY
  # A copy of the source to build in: pyproject.toml gets the target's
  # Python header directory (a project setting without a command line option).
  rm -rf "$B/tree" && cp -a "$S" "$B/tree" || return 1
  printf '\n[tool.sip.project]\npy-include-dir = "%s"\n' "$STAGE$PREFIX/include/python$QNX_PYV" >> "$B/tree/pyproject.toml"
}
```

```bash
do_build() {
  local m dis=()
  # Name the modules left out, not the ones wanted: with --enable sip takes
  # the modules as buildable and skips the configuration tests, and every Qt
  # feature would count as present.
  for m in "$S"/sip/*/; do
    m=$(basename "$m"); [[ " $(echo $PYQT_MODULES) " == *" $m "* ]] || dis+=( --disable "$m" )
  done
  rm -rf "$B/sb"
  cd "$B/tree" && PATH="$B/venv/bin:$PATH" QNX_PYQT_CFGTEST_DIR="$B/cfgtest" \
  "$B/venv/bin/sip-build" --verbose --confirm-license --no-make \
    --build-dir "$B/sb" \
    --qmake "$B/qmake" \
    --target-dir "$PREFIX/lib/python$QNX_PYV/site-packages" \
    --scripts-dir "$PREFIX/bin" \
    --no-designer-plugin --no-qml-plugin --no-dbus-python \
    --qmake-setting "CONFIG += no_qt_rpath" \
    --qmake-setting "QMAKE_CFLAGS += -DNDEBUG $QNX_PREFIX_MAP_FLAGS" \
    --qmake-setting "QMAKE_CXXFLAGS += -DNDEBUG $QNX_PREFIX_MAP_FLAGS" \
    --qmake-setting "QMAKE_LFLAGS += -Wl,-rpath-link,$STAGE$PREFIX/lib" \
    --qmake-setting "LIBS += -L$STAGE$PREFIX/lib -lpython$QNX_PYV" \
    "${dis[@]}" || return 1
  # A module whose configuration test fails is left out without an error.
  for m in $PYQT_MODULES; do
    [ -f "$B/sb/$m/$m.pro" ] || { echo "module not configured: $m"; return 1; }
  done
  grep -q PyQt_XCB "$B/sb/bindings/QtGui/QtGui.toml" || { echo "the configuration test answers were not used"; return 1; }
  # -k: a failed build reports every file that does not compile. The top
  # Makefile builds the modules in order and stops at the first that fails;
  # they do not link to each other, so then each is built on its own.
  PATH="$B/venv/bin:$PATH" make -C "$B/sb" -j"$(nproc)" -k && return 0
  for m in $PYQT_MODULES; do
    PATH="$B/venv/bin:$PATH" make -C "$B/sb/$m" -j"$(nproc)" -k || echo "module failed: $m"
  done
  return 1
}
```

```bash
do_install() {
  PATH="$B/venv/bin:$PATH" make -C "$B/sb" install INSTALL_ROOT="$STAGE"
  # pyuic6 and pylupdate6 are written as "exec <the build's python> -m ...":
  # name the target's interpreter.
  local s
  for s in pyuic6 pylupdate6; do
    [ -f "$STAGE$PREFIX/bin/$s" ] || { echo "missing script: $s"; return 1; }
    sed -i "s|^exec [^ ]* -m |exec $PREFIX/bin/python3 -m |" "$STAGE$PREFIX/bin/$s"
  done
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- PyQt6: Python bindings for Qt 6 -- QtCore, QtGui, QtWidgets, QtNetwork, QtDBus, QtSvg, QtXml, QtPrintSupport, QtOpenGL, QtSql, QtTest, QtQml, QtQuick, QtMultimedia, QtWebSockets and QtSerialPort -- with pyuic6 (turns Qt Designer .ui files into Python) and pylupdate6. Programs written for PyQt6 run on the ported Qt 6 with its Wayland, EGLFS and offscreen platform plugins. PyQt6 is built by PyQt-builder (sip-build): it asks qmake about Qt, has sip generate C++ for each binding module, and builds them with qmake and make. Cross-build specifics: - qmake is the host Qt's, pointed at the ported Qt with a qt.conf (as the qdirstat port does), behind a small wrapper script; - PyQt-builder compiles four configuration tests (config-tests/) and *runs* them to learn which Qt features are off. They cannot run on the build machine. Each only prints names chosen by Qt's feature macros, so do_configure works the answers out from the staged Qt configuration headers, and the copy of PyQt-builder in the build's own virtual environment is told to read them (it is a build tool: the change is not installed anywhere); - the Python headers are the target's (py-include-dir in pyproject.toml). PyQt6 6.12 supports every Qt from 6.0 on: sip leaves out what is newer than the Qt it is built against.
- The binding modules built. Left out: modules of Qt add-ons that are rarely scripted (Qt 3D-like Quick3D, Bluetooth, NFC, Pdf, TextToSpeech, ...); add a name here to build it.
- pyqt_feature <Qt module> <feature>: true when the staged Qt has the feature
- What config-tests/cfgtest_<module>.cpp would print on the target: one PyQt feature name per Qt feature that is off.
- -DNDEBUG and the prefix maps: the assert()s in Python's inline header functions would put the build's header paths in every module.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH python3-pyqt6`.

### 5. What it installs

678 files under `/usr/local`, 2 programs.

```
/usr/local/bin/pylupdate6
/usr/local/bin/pyuic6
```

The complete list is `stage/<arch>/.manifest/python3-pyqt6` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa python3-pyqt6
ls dists/8.0/*/ | grep '^python3-pyqt6-'
```

This writes `python3-pyqt6-<ver>-r0.tar.gz` (run time), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add python3-pyqt6
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/python3-pyqt6-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/python3-pyqt6-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_python3_pyqt6`](../../tests/src/) links python3-pyqt6 the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-python3-pyqt6`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-p`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-python3-pyqt6
/usr/local/bin/qnx-port-tests/test_python3_pyqt6
```

```
== python3-pyqt6 ==
  ok   ...
PASS python3-pyqt6
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_python3_pyqt6` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_python3_pyqt6`](../../tests/src/) -- a program linked against python3-pyqt6 the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - pyuic6 generates class Ui_Form

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-pyqt6 6.12.2-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/python3-pyqt6-6.12.2-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-pyqt6-sip 13.13.2-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/python3-pyqt6-sip-13.13.2-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-pyqt6 6.12.2-r1 | ✅ PASS | 2026-12-30 | [log](../../tests/logs/8.0.6/aarch64le/python3-pyqt6-6.12.2-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-pyqt6 6.12.2-r2 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/python3-pyqt6-6.12.2-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-pyqt6 6.12.2-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/python3-pyqt6-6.12.2-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-pyqt6-sip 13.13.2-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/python3-pyqt6-sip-13.13.2-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-pyqt6 6.12.2-r1 | ✅ PASS | 2026-12-30 | [log](../../tests/logs/8.0.6/x86_64/python3-pyqt6-6.12.2-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-pyqt6 6.12.2-r2 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/python3-pyqt6-6.12.2-r2.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **6.12.2**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add python3-pyqt6=<version>`), sources in `ported/python3-pyqt6/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates python3-pyqt6`; port one with `scripts/port-update python3-pyqt6`.

<details><summary>recipe.sh</summary>

```bash
# PyQt6: Python bindings for Qt 6 -- QtCore, QtGui, QtWidgets, QtNetwork,
# QtDBus, QtSvg, QtXml, QtPrintSupport, QtOpenGL, QtSql, QtTest, QtQml,
# QtQuick, QtMultimedia, QtWebSockets and QtSerialPort -- with pyuic6 (turns
# Qt Designer .ui files into Python) and pylupdate6. Programs written for
# PyQt6 run on the ported Qt 6 with its Wayland, EGLFS and offscreen
# platform plugins.
#
# PyQt6 is built by PyQt-builder (sip-build): it asks qmake about Qt, has
# sip generate C++ for each binding module, and builds them with qmake and
# make. Cross-build specifics:
#  - qmake is the host Qt's, pointed at the ported Qt with a qt.conf (as
#    the qdirstat port does), behind a small wrapper script;
#  - PyQt-builder compiles four configuration tests (config-tests/) and
#    *runs* them to learn which Qt features are off. They cannot run on
#    the build machine. Each only prints names chosen by Qt's feature
#    macros, so do_configure works the answers out from the staged Qt
#    configuration headers, and the copy of PyQt-builder in the build's
#    own virtual environment is told to read them (it is a build tool: the
#    change is not installed anywhere);
#  - the Python headers are the target's (py-include-dir in pyproject.toml).
# PyQt6 6.12 supports every Qt from 6.0 on: sip leaves out what is newer
# than the Qt it is built against.
VERSION=6.12.2
TARBALL=https://files.pythonhosted.org/packages/7d/3a/3292d889d083f3edc9604d1a3d9c9b8d418239657c81eb93d55922cc0ae3/pyqt6-6.12.2.tar.gz
SHA256=204397b3bdb604f675f196701136891aad757484945b76a69d6545819d07c903
DEPS="python3 python3-pyqt6-sip qt6"
RUNTIME_DEPS="python3 python3-pyqt6-sip qt6"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
QT_VER=$(sed -n 's/^VERSION=\([^;]*\).*/\1/p' "$WS/ports/qt6/recipe.sh")
# The binding modules built. Left out: modules of Qt add-ons that are rarely
# scripted (Qt 3D-like Quick3D, Bluetooth, NFC, Pdf, TextToSpeech, ...); add
# a name here to build it.
PYQT_MODULES="QtCore QtGui QtWidgets QtNetwork QtDBus QtXml QtSvg QtSvgWidgets
              QtPrintSupport QtOpenGL QtOpenGLWidgets QtSql QtTest QtQml
              QtQuick QtQuickWidgets QtMultimedia QtMultimediaWidgets
              QtWebSockets QtSerialPort"
do_fetch() { qnx_py_fetch_sdist; }

# pyqt_feature <Qt module> <feature>: true when the staged Qt has the feature
pyqt_feature() {
  local m=$1 f=$2 h
  for h in "$STAGE$PREFIX/include/$m"/*-config.h "$STAGE$PREFIX/include/$m/qconfig.h"; do
    [ -f "$h" ] && grep -q "^#define QT_FEATURE_$f 1\$" "$h" && return 0
  done
  return 1
}
# What config-tests/cfgtest_<module>.cpp would print on the target: one
# PyQt feature name per Qt feature that is off.
pyqt_cfgtests() {
  local d="$B/cfgtest"
  rm -rf "$d" && mkdir -p "$d" || return 1
  {
    pyqt_feature QtCore shared && echo shared || echo static
    pyqt_feature QtCore process || echo PyQt_Process
    pyqt_feature QtCore permissions || echo PyQt_Permissions
  } > "$d/cfgtest_QtCore.out"
  {
    pyqt_feature QtGui accessibility || echo PyQt_Accessibility
    if ! pyqt_feature QtGui opengles2; then
      echo PyQt_OpenGL_ES2
      pyqt_feature QtGui opengl || echo PyQt_OpenGL
    fi
    pyqt_feature QtGui metal || echo PyQt_Metal
    pyqt_feature QtGui sessionmanager || echo PyQt_SessionManager
    pyqt_feature QtGui clipboard || echo PyQt_Clipboard
    pyqt_feature QtGui xcb || echo PyQt_XCB
    pyqt_feature QtGui wayland || echo PyQt_Wayland
    { pyqt_feature QtGui vulkan && [ -f "$STAGE$PREFIX/include/vulkan/vulkan.h" ]; } || echo PyQt_Vulkan
  } > "$d/cfgtest_QtGui.out"
  {
    pyqt_feature QtNetwork ssl || echo PyQt_SSL
    pyqt_feature QtNetwork dtls || echo PyQt_DTLS
  } > "$d/cfgtest_QtNetwork.out"
  {
    pyqt_feature QtPrintSupport printer || echo PyQt_Printer
    pyqt_feature QtPrintSupport printdialog || echo PyQt_PrintDialog
    pyqt_feature QtPrintSupport printpreviewdialog || echo PyQt_PrintPreviewDialog
    pyqt_feature QtPrintSupport printpreviewwidget || echo PyQt_PrintPreviewWidget
  } > "$d/cfgtest_QtPrintSupport.out"
  echo "-- configuration test answers:"; head -n 20 "$d"/*.out
}

do_configure() {
  local spec; case "$QNX_ARCH" in aarch64le) spec=qnx-aarch64le-qcc ;; x86_64) spec=qnx-x86-64-qcc ;; esac
  qnx_py_venv "sip==6.17.5" "PyQt-builder==1.22.0" || return 1
  cat > "$B/qt.conf" <<Q
[Paths]
Prefix=$STAGE$PREFIX
HostPrefix=$WS/hosttools/qt6-$QT_VER
HostBinaries=bin
HostLibraries=lib
HostLibraryExecutables=libexec
HostData=$STAGE$PREFIX
TargetSpec=$spec
HostSpec=linux-g++
Q
  printf '#!/bin/sh\nexec "%s" -qtconf "%s" "$@"\n' "$WS/hosttools/qt6-$QT_VER/bin/qmake6" "$B/qt.conf" > "$B/qmake" \
    && chmod 755 "$B/qmake" || return 1
  pyqt_cfgtests || return 1
  # PyQt-builder in the venv: take a configuration test's output from
  # $QNX_PYQT_CFGTEST_DIR when that is set, in place of running the test.
  "$B/venv/bin/python" - <<'PY' || return 1
import pyqtbuild.bindings as b
p = b.__file__
s = open(p).read()
old = "        self.project.run_command([test_exe, out_file], fatal=False)\n"
new = ("        if os.environ.get('QNX_PYQT_CFGTEST_DIR'):\n"
       "            import shutil\n"
       "            shutil.copyfile(os.path.join(os.environ['QNX_PYQT_CFGTEST_DIR'], test + '.out'), out_file)\n"
       "        else:\n"
       "            self.project.run_command([test_exe, out_file], fatal=False)\n")
if "QNX_PYQT_CFGTEST_DIR" not in s:
    assert s.count(old) == 1, "pyqtbuild/bindings.py: the line that runs the configuration test was not found"
    open(p, "w").write(s.replace(old, new))
print("pyqtbuild.bindings: configuration test answers come from QNX_PYQT_CFGTEST_DIR")
PY
  # A copy of the source to build in: pyproject.toml gets the target's
  # Python header directory (a project setting without a command line option).
  rm -rf "$B/tree" && cp -a "$S" "$B/tree" || return 1
  printf '\n[tool.sip.project]\npy-include-dir = "%s"\n' "$STAGE$PREFIX/include/python$QNX_PYV" >> "$B/tree/pyproject.toml"
}

# -DNDEBUG and the prefix maps: the assert()s in Python's inline header
# functions would put the build's header paths in every module.
do_build() {
  local m dis=()
  # Name the modules left out, not the ones wanted: with --enable sip takes
  # the modules as buildable and skips the configuration tests, and every Qt
  # feature would count as present.
  for m in "$S"/sip/*/; do
    m=$(basename "$m"); [[ " $(echo $PYQT_MODULES) " == *" $m "* ]] || dis+=( --disable "$m" )
  done
  rm -rf "$B/sb"
  cd "$B/tree" && PATH="$B/venv/bin:$PATH" QNX_PYQT_CFGTEST_DIR="$B/cfgtest" \
  "$B/venv/bin/sip-build" --verbose --confirm-license --no-make \
    --build-dir "$B/sb" \
    --qmake "$B/qmake" \
    --target-dir "$PREFIX/lib/python$QNX_PYV/site-packages" \
    --scripts-dir "$PREFIX/bin" \
    --no-designer-plugin --no-qml-plugin --no-dbus-python \
    --qmake-setting "CONFIG += no_qt_rpath" \
    --qmake-setting "QMAKE_CFLAGS += -DNDEBUG $QNX_PREFIX_MAP_FLAGS" \
    --qmake-setting "QMAKE_CXXFLAGS += -DNDEBUG $QNX_PREFIX_MAP_FLAGS" \
    --qmake-setting "QMAKE_LFLAGS += -Wl,-rpath-link,$STAGE$PREFIX/lib" \
    --qmake-setting "LIBS += -L$STAGE$PREFIX/lib -lpython$QNX_PYV" \
    "${dis[@]}" || return 1
  # A module whose configuration test fails is left out without an error.
  for m in $PYQT_MODULES; do
    [ -f "$B/sb/$m/$m.pro" ] || { echo "module not configured: $m"; return 1; }
  done
  grep -q PyQt_XCB "$B/sb/bindings/QtGui/QtGui.toml" || { echo "the configuration test answers were not used"; return 1; }
  # -k: a failed build reports every file that does not compile. The top
  # Makefile builds the modules in order and stops at the first that fails;
  # they do not link to each other, so then each is built on its own.
  PATH="$B/venv/bin:$PATH" make -C "$B/sb" -j"$(nproc)" -k && return 0
  for m in $PYQT_MODULES; do
    PATH="$B/venv/bin:$PATH" make -C "$B/sb/$m" -j"$(nproc)" -k || echo "module failed: $m"
  done
  return 1
}

do_install() {
  PATH="$B/venv/bin:$PATH" make -C "$B/sb" install INSTALL_ROOT="$STAGE"
  # pyuic6 and pylupdate6 are written as "exec <the build's python> -m ...":
  # name the target's interpreter.
  local s
  for s in pyuic6 pylupdate6; do
    [ -f "$STAGE$PREFIX/bin/$s" ] || { echo "missing script: $s"; return 1; }
    sed -i "s|^exec [^ ]* -m |exec $PREFIX/bin/python3 -m |" "$STAGE$PREFIX/bin/$s"
  done
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
