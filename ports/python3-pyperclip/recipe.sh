# pyperclip: copy() and paste() of plain text through the system clipboard.
# Under X11 (DISPLAY set) it runs xclip or xsel from PATH, under Wayland
# wl-copy/wl-paste; with neither, copy() and paste() raise
# PyperclipException. FastMCP's command imports it.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=1.11.0
TARBALL=https://files.pythonhosted.org/packages/df/80/fc9d01d5ed37ba4c42ca2b55b4339ae6e200b456be3a1aaddf4a9fa99b8c/pyperclip-1.11.0-py3-none-any.whl
SHA256=299403e9ff44581cb9ba2ffeed69c7aa96a008622ad0c46cb575ca75b5b84273
DEPS="python3"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
