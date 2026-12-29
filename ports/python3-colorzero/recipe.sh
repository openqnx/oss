# colorzero: colour manipulation for Python -- the Color class (a tuple of
# red, green and blue) built from and converted to RGB, RGB bytes, HTML
# "#rrggbb", YUV, YIQ, HLS, HSV, CIE XYZ/Lab/Luv and colour names, with the
# Red/Green/Blue, Hue/Lightness/Saturation and Luma operators and the CIE
# 1976/1994/2000 colour differences. gpiozero's RGBLED and its colour tools
# use it. Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=2.0
TARBALL=https://files.pythonhosted.org/packages/7e/a6/ddd0f130e44a7593ac6c55aa93f6e256d2270fd88e9d1b64ab7f22ab8fde/colorzero-2.0-py2.py3-none-any.whl
SHA256=0e60d743a6b8071498a56465f7719c96a5e92928f858bab1be2a0d606c9aa0f8
DEPS="python3"
# Python modules are imported, not linked: what they need is named here.
# The wheel's metadata asks for setuptools (pkg_resources); the module
# imports nothing outside the standard library.
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
