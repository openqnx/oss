# opentelemetry-api: the OpenTelemetry API -- tracers and spans, meters and
# instruments, the logs API, context (contextvars) and baggage, and the W3C
# trace context and baggage propagators. Without an SDK installed every
# call goes to a no-op implementation. Implementations are found through
# entry points (importlib.metadata).
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=1.46.1
TARBALL=https://files.pythonhosted.org/packages/f1/f0/20152aa78eaed1f3546b5ab5694084370244c562f930f74c4ad8a31170dd/opentelemetry_api-1.46.1-py3-none-any.whl
SHA256=d1250d198381c8e55dc42239e073a9c413cd4149281419971ab766f9e8e2e4b5
DEPS="python3 python3-typing-extensions"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-typing-extensions"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
