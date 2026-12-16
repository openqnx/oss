# botocore: the low-level, data-driven core of the AWS SDK for Python. Without the optional awscrt extra (the AWS Common Runtime bindings).
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=1.44.16
TARBALL=https://files.pythonhosted.org/packages/b6/f2/7ef9121f54d1544549258736080f381ef427644b23ed5f4e945c12b073f2/botocore-1.44.16-py3-none-any.whl
SHA256=ce4214fde5f76d3a154284cd9476c31cbaf36d744215bfde31b2b0a5fbcce385
DEPS="python3 python3-jmespath python3-dateutil python3-urllib3"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-jmespath python3-dateutil python3-urllib3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
