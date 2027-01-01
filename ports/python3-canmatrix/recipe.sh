# canmatrix: reads, writes, converts and compares CAN database formats
# (DBC, SYM, DBF, JSON, CSV as they are; ARXML, KCD, FIBEX with python3-lxml;
# YAML with python3-pyyaml), with the commands canconvert and cancompare.
# Pure Python: the published wheel is installed as released (scripts/lib/pywheel.sh).
VERSION=1.4.0
TARBALL=https://files.pythonhosted.org/packages/23/bd/33a33f0e9373d67a93ad965723d7bbe647df0f8ab68ac2d3daea66bfd59b/canmatrix-1.4.0-py3-none-any.whl
SHA256=a6a47cce866449a9d772f3aee85bc938798b76c4657a765a94b013bc365d554e
DEPS="python3 python3-attrs python3-click"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-attrs python3-click"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure && qnx_py_scripts $SRCROOT/*.whl; }
