# urwid: a library for full-screen text interfaces in Python: widgets, layout,
# mouse and keyboard input, several event loops (s-tui is built with it).
VERSION=5.4.0
TARBALL=https://files.pythonhosted.org/packages/43/ae/b34b10f248babacb75cee8f28dacbbc0f24549dd9522c7ea1a22419e8fb6/urwid-5.4.0-py3-none-any.whl
SHA256=2cafece490910fc2b5af4ac2a97139edc5b87c51b6a08a172e89301e1b7feab8
DEPS="python3 python3-wcwidth"
RUNTIME_DEPS="python3 python3-wcwidth"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
# The patches are for the installed files (patches/ is for source trees).
do_install() {
  local p sp="$STAGE$PREFIX/lib/python$QNX_PYV/site-packages"
  qnx_py_install_pure || return 1
  for p in "$RECIPE_DIR/python3-urwid/wheel-patches"/*.patch; do
    patch -p1 -d "$sp" < "$p" || return 1
  done
}
