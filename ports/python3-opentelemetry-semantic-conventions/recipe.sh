# opentelemetry-semantic-conventions: the generated constants of the
# OpenTelemetry semantic conventions (attribute, metric and resource names
# such as "service.name" and "http.request.method"). Released together with
# opentelemetry-sdk, which requires exactly this version (0.67b2).
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=0.67b2
TARBALL=https://files.pythonhosted.org/packages/2b/49/509e73f2c0836283e7b10257b5d1bc700e932b0ed6cf260db4586509bc1d/opentelemetry_semantic_conventions-0.67b2-py3-none-any.whl
SHA256=aae493a3c8c5947a905bc4ed4983b2a38d149f312e5cf43098bb697abcb3d8c5
DEPS="python3 python3-opentelemetry-api python3-typing-extensions"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-opentelemetry-api python3-typing-extensions"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
