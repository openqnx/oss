# Meson, the build system, for the target (runs on the target's Python).
# Pure Python: the published wheel is installed as released. Version as in the
# QNX Everywhere 8.0.4r1 image.
VERSION=1.13.1
TARBALL=https://files.pythonhosted.org/packages/03/61/c3c6dffe016ccdbb39811912124207cbc184720c37db79fc16536c738038/meson-1.13.1-py3-none-any.whl
SHA256=a00d772ab99f1388b360f9641563927261b27856f61d0f34e3efee791967acf7
DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
# The wheel's console script entry point is written as a small launcher.
do_install() { qnx_py_install_pure && install -d "$STAGE$PREFIX/bin" && \
  printf '#!/usr/local/bin/python3\nimport sys\nfrom mesonbuild.mesonmain import main\nsys.exit(main())\n' > "$STAGE$PREFIX/bin/meson" && \
  chmod 755 "$STAGE$PREFIX/bin/meson"; }
