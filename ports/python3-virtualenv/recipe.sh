# virtualenv: isolated Python environments.
# Version 21 (20.39.1 kept in versions/): it finds interpreters with
# python-discovery and parses versions with packaging>=26.3 -- both are
# imported at run time (virtualenv/create/via_global_ref/venv.py,
# virtualenv/seed/wheels/util.py), so both are dependencies.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
# Its console scripts are written as launchers (qnx_py_scripts).
VERSION=21.19.0
TARBALL=https://files.pythonhosted.org/packages/03/a2/03d05e41314b1367e214637e4a0fd1d9da95f419fe79207302cb6f5635ea/virtualenv-21.19.0-py3-none-any.whl
SHA256=184ab6a8b4653ad148ab9bedab2c8b5c79c83736b3a7ece1d5c629780cccbb5b
DEPS="python3 python3-distlib python3-filelock python3-platformdirs python3-packaging python3-python-discovery"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-distlib python3-filelock python3-platformdirs python3-packaging python3-python-discovery"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure && qnx_py_scripts "$SRCROOT"/*.whl; }
