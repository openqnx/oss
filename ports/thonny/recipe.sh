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
