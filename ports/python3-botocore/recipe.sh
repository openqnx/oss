# botocore: the low-level, data-driven core of the AWS SDK for Python. Without the optional awscrt extra (the AWS Common Runtime bindings).
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=1.45.5
TARBALL=https://files.pythonhosted.org/packages/0b/39/c2b410dfe5b0dec393efd422091fa9c92000ac1b75a4e9489c44e1e8c011/botocore-1.45.5-py3-none-any.whl
SHA256=61c8dfd2c779b772305c3abb41f070424215eec602fb6ef2449ae5843982c3e4
DEPS="python3 python3-jmespath python3-dateutil python3-urllib3"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-jmespath python3-dateutil python3-urllib3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
