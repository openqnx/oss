# opentelemetry-api: the OpenTelemetry API -- tracers and spans, meters and
# instruments, the logs API, context (contextvars) and baggage, and the W3C
# trace context and baggage propagators. Without an SDK installed every
# call goes to a no-op implementation. Implementations are found through
# entry points (importlib.metadata).
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=1.46.2
TARBALL=https://files.pythonhosted.org/packages/df/7a/5fb1f2575720f2eede57a24fa0b30a44b12e38d3ca1ca1268a4df2b6475b/opentelemetry_api-1.46.2-py3-none-any.whl
SHA256=fabde235081afc2c5a5203d5df75e15297720295c423a6258ac729b60d6ac15e
DEPS="python3 python3-typing-extensions"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-typing-extensions"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
