# canmatrix: reads, writes, converts and compares CAN database formats
# (DBC, SYM, DBF, JSON, CSV as they are; ARXML, KCD, FIBEX with python3-lxml;
# YAML with python3-pyyaml), with the commands canconvert and cancompare.
# Pure Python: the published wheel is installed as released (scripts/lib/pywheel.sh).
VERSION=1.3.4
TARBALL=https://files.pythonhosted.org/packages/40/69/7f1e8b8e1d45b0646b7a3e6f7955855595f59ac478d8b7af331aae909b97/canmatrix-1.3.4-py3-none-any.whl
SHA256=a94ab426268c5fc5a3b7be1501a40d68a2fb2c9c1af1bb41393a70a9a777b875
DEPS="python3 python3-attrs python3-click"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-attrs python3-click"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure && qnx_py_scripts $SRCROOT/*.whl; }
