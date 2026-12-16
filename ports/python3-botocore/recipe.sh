# botocore: the low-level, data-driven core of the AWS SDK for Python. Without the optional awscrt extra (the AWS Common Runtime bindings).
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=1.44.22
TARBALL=https://files.pythonhosted.org/packages/86/20/8221d03c7af7a8f8a6f323858938fdcd63ec81cbff7de9409a360f3b1834/botocore-1.44.22-py3-none-any.whl
SHA256=fa327eefd8859c23fd0c0bc9868044f7ae60c180044c88fca077f54d37679d54
DEPS="python3 python3-jmespath python3-dateutil python3-urllib3"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-jmespath python3-dateutil python3-urllib3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
