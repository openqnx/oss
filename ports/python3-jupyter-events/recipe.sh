# jupyter-events: structured, schema-validated event logging for
# Jupyter applications (Jupyter Server). Its jsonschema[format-nongpl]
# format checkers are the ports listed in RUNTIME_DEPS.
# Its console script is written as a launcher in bin/ (qnx_py_scripts);
# it needs the "cli" extra, click and rich, which are named here too.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=0.12.1
TARBALL=https://files.pythonhosted.org/packages/eb/6c/6fcde0c8f616ed360ffd3587f7db9e225a7e62b583a04494d2f069cf64ea/jupyter_events-0.12.1-py3-none-any.whl
SHA256=c366585253f537a627da52fa7ca7410c5b5301fe893f511e7b077c2d93ec8bcf
DEPS="python3 python3-click python3-rich python3-jsonschema python3-packaging python3-python-json-logger python3-pyyaml python3-referencing python3-rfc3339-validator python3-rfc3986-validator python3-traitlets python3-fqdn python3-idna python3-isoduration python3-jsonpointer python3-rfc3987-syntax python3-uri-template python3-webcolors"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-click python3-rich python3-jsonschema python3-packaging python3-python-json-logger python3-pyyaml python3-referencing python3-rfc3339-validator python3-rfc3986-validator python3-traitlets python3-fqdn python3-idna python3-isoduration python3-jsonpointer python3-rfc3987-syntax python3-uri-template python3-webcolors"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure && qnx_py_scripts "$SRCROOT"/*.whl; }
