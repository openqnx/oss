# referencing: JSON reference resolution ($ref, $id, $anchor, $dynamicRef)
# across JSON Schema drafts, with immutable registries on rpds-py. Used by
# jsonschema and jsonschema-path.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=0.37.0
TARBALL=https://files.pythonhosted.org/packages/2c/58/ca301544e1fa93ed4f80d724bf5b194f6e4b945841c5bfd555878eea9fcb/referencing-0.37.0-py3-none-any.whl
SHA256=381329a9f99628c9069361716891d34ad94af76e461dcb0335825aecc7692231
DEPS="python3 python3-attrs python3-rpds-py"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-attrs python3-rpds-py"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
