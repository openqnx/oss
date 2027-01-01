# botocore: the low-level, data-driven core of the AWS SDK for Python. Without the optional awscrt extra (the AWS Common Runtime bindings).
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=1.45.11
TARBALL=https://files.pythonhosted.org/packages/83/8b/67ad866223fb88a1f6d30a6f5316a42eeb257366ac2d015c23c2a0cfaa78/botocore-1.45.11-py3-none-any.whl
SHA256=43607ae241b05d5e1b71898ab635a921b42a09bdd91f0406389d4395ed552475
DEPS="python3 python3-jmespath python3-dateutil python3-urllib3"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-jmespath python3-dateutil python3-urllib3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
