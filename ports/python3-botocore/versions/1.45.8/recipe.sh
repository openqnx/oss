# botocore: the low-level, data-driven core of the AWS SDK for Python. Without the optional awscrt extra (the AWS Common Runtime bindings).
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=1.45.8
TARBALL=https://files.pythonhosted.org/packages/c1/dd/3afb304bf07b478ba4a4219b28214516d63ff5890e8148945a262a397391/botocore-1.45.8-py3-none-any.whl
SHA256=5f17347946d1d13293c2ffba1b8c3ea614adf7a1e55f15190db1325527f05464
DEPS="python3 python3-jmespath python3-dateutil python3-urllib3"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-jmespath python3-dateutil python3-urllib3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
