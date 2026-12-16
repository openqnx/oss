# isoduration: ISO 8601 durations (parse, format, add to dates). A
# jsonschema format checker (jupyter-events).
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=20.11.0
TARBALL=https://files.pythonhosted.org/packages/7b/55/e5326141505c5d5e34c5e0935d2908a74e4561eca44108fbfb9c13d2911a/isoduration-20.11.0-py3-none-any.whl
SHA256=b2904c2a4228c3d44f409c8ae8e2370eb21a26f7ac2ec5446df141dde3452042
DEPS="python3 python3-arrow"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-arrow"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
