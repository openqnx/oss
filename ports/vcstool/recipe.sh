# vcstool: works on many version-controlled repositories at once (vcs import
# of a .repos file, vcs status, pull, ...): the ROS 2 workspace tool.
# Pure Python, built from the source distribution so the patch can be applied
# (see scripts/lib/pywheel.sh). patches/0001: the console script lookup of
# "vcs <command>" used pkg_resources, which setuptools 82 removed; it uses
# importlib.metadata now.
# Its console scripts are written as launchers in bin/ (qnx_py_scripts).
VERSION=0.3.0
TARBALL=https://files.pythonhosted.org/packages/84/54/ae7f480b60aaaeb5e68b486136f1a557c352eebdd10603e7b5e9a903542f/vcstool-0.3.0.tar.gz
SHA256=04b3a963e15386660f139e5b95d293e43e3cb414e3b13e14ee36f5223032ee2c
DEPS="python3 python3-pyyaml python3-setuptools"
# Python modules are imported, not linked: what they need is named here
# (setuptools: vcstool's metadata still requires it).
RUNTIME_DEPS="python3 python3-pyyaml python3-setuptools"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_sdist; }
do_build() { qnx_py_wheel_pure; }
do_install() { qnx_py_install && qnx_py_scripts "$B"/wheel/*.whl; }
