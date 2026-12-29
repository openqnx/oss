# s-tui: processor load and temperature as moving graphs in the terminal,
# with a built-in stress test to watch how the machine behaves under load
# (it also drives stress-ng when that is installed). "s-tui -t" and "-j"
# print the values once. Temperatures come from the service sensorsd (port
# qnx-sensors).
VERSION=1.5.1
TARBALL=https://files.pythonhosted.org/packages/f7/01/11b3b1d0db21cec68c1a68179e75b89588f98313d5b05291652b75a6ea00/s_tui-1.5.1.tar.gz
SHA256=656819e1c9d6be08a697f926c43915d0da3407ba11fb83b0d85bbb2d01eaf93f
DEPS="python3 psutil python3-urwid"
RUNTIME_DEPS="python3 psutil python3-urwid"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_sdist; }
do_build() { qnx_py_wheel_pure; }
do_install() { qnx_py_install && qnx_py_scripts "$B"/wheel/*.whl; }
