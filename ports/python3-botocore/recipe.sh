# botocore: the low-level, data-driven core of the AWS SDK for Python. Without the optional awscrt extra (the AWS Common Runtime bindings).
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=1.45.10
TARBALL=https://files.pythonhosted.org/packages/31/6e/79166496fab2331d9e5fa06215fb2e09927eac1dd6c00e0451bdc1fa4966/botocore-1.45.10-py3-none-any.whl
SHA256=67dfd98caae4a7ded91be14dfb1c162e520b51e557e6e4a5d755d131bb758a39
DEPS="python3 python3-jmespath python3-dateutil python3-urllib3"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-jmespath python3-dateutil python3-urllib3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
