# opentelemetry-semantic-conventions: the generated constants of the
# OpenTelemetry semantic conventions (attribute, metric and resource names
# such as "service.name" and "http.request.method"). Released together with
# opentelemetry-sdk, which requires exactly this version (0.67b1).
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=0.67b1
TARBALL=https://files.pythonhosted.org/packages/86/79/f9dd026aae9d361774fcf697c8494dd89f9817636bbccb23bc884ef92f02/opentelemetry_semantic_conventions-0.67b1-py3-none-any.whl
SHA256=d791e8a68949c606b1e47c0eaadca2ea7e100923852e7cd0d2957f5c6b46b19c
DEPS="python3 python3-opentelemetry-api python3-typing-extensions"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-opentelemetry-api python3-typing-extensions"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
