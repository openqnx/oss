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
