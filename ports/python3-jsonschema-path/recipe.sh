# jsonschema-path: object-oriented paths into JSON Schema documents
# (pathable) that follow $ref through referencing, read from dicts,
# files or URLs (YAML through pyyaml).
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=0.5.0
TARBALL=https://files.pythonhosted.org/packages/04/2c/9e69d73c4297508be9e3b64a970ea3971b3eb8db64ffc5802d40bd25981f/jsonschema_path-0.5.0-py3-none-any.whl
SHA256=2790a070bc7abb08ea3dbe4d340ece4efadf639223001f020c7503229ba068e2
DEPS="python3 python3-attrs python3-pathable python3-pyyaml python3-referencing"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-attrs python3-pathable python3-pyyaml python3-referencing"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
