# jsonschema_specifications: the JSON Schema meta-schemas and vocabularies
# of every draft as a referencing Registry, used by jsonschema.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=2025.9.1
TARBALL=https://files.pythonhosted.org/packages/41/45/1a4ed80516f02155c51f51e8cedb3c1902296743db0bbc66608a0db2814f/jsonschema_specifications-2025.9.1-py3-none-any.whl
SHA256=98802fee3a11ee76ecaca44429fda8a41bff98b00a0f2838151b113f210cc6fe
DEPS="python3 python3-referencing"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-referencing"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
