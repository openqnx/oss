# opentelemetry-sdk: the reference implementation of the OpenTelemetry API
# -- TracerProvider with span processors, samplers and span limits,
# MeterProvider with readers, views and aggregations, LoggerProvider,
# Resource detection, and the console and in-memory exporters (the OTLP
# exporters are separate packages, not ported). Requires exactly
# opentelemetry-api and opentelemetry-semantic-conventions of its release.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=1.46.2
TARBALL=https://files.pythonhosted.org/packages/d6/c7/68a49e841ce753490b6ce27f3d7ff4d7826cbf720bc41207d5e6c6f097c9/opentelemetry_sdk-1.46.2-py3-none-any.whl
SHA256=97eb8db96090b74ef5532ffff5fa3af44ab2ff1bdf5406dca74940b499860af6
DEPS="python3 python3-opentelemetry-api python3-opentelemetry-semantic-conventions python3-typing-extensions"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-opentelemetry-api python3-opentelemetry-semantic-conventions python3-typing-extensions"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
