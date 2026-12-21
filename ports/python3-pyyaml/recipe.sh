# PyYAML: YAML parser and emitter for Python (colcon-defaults, colcon-metadata).
# The pure-Python implementation: PYYAML_FORCE_LIBYAML=0 leaves out the
# optional libyaml-based C accelerator (yaml.CLoader), which would need
# Cython on the build machine; yaml.load/dump do not use it unless asked.
# Built from the source distribution into a platform-independent wheel
# (scripts/lib/pywheel.sh).
VERSION=6.0.5
TARBALL=https://files.pythonhosted.org/packages/e8/84/61687654a726c5a28b92f74c70745ee9bf769167e0222135399fe183abbe/pyyaml-6.0.5.tar.gz
SHA256=0a4ff1cc504d5eb9d6b29df2b701379809d9a98a6d30c09a0ae135feb9b3b5f4
DEPS="python3"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_sdist; }
do_build() { PYYAML_FORCE_LIBYAML=0 qnx_py_wheel_pure; }
do_install() { qnx_py_install; }
