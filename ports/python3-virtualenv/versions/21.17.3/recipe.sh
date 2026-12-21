# virtualenv: isolated Python environments.
# Version 21 (20.39.1 kept in versions/): it finds interpreters with
# python-discovery and parses versions with packaging>=26.3 -- both are
# imported at run time (virtualenv/create/via_global_ref/venv.py,
# virtualenv/seed/wheels/util.py), so both are dependencies.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
# Its console scripts are written as launchers (qnx_py_scripts).
VERSION=21.17.3
TARBALL=https://files.pythonhosted.org/packages/16/83/2823838178d413f0df94897a26da827f539fbb40b139f86c6fcbb17d3d09/virtualenv-21.17.3-py3-none-any.whl
SHA256=f5b1a2beba2fcb0c0c2a2eed7ba25af330f213d67b31eb6ffca64a3151fe7997
DEPS="python3 python3-distlib python3-filelock python3-platformdirs python3-packaging python3-python-discovery"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-distlib python3-filelock python3-platformdirs python3-packaging python3-python-discovery"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure && qnx_py_scripts "$SRCROOT"/*.whl; }
