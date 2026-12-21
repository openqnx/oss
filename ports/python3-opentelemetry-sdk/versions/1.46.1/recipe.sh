# opentelemetry-sdk: the reference implementation of the OpenTelemetry API
# -- TracerProvider with span processors, samplers and span limits,
# MeterProvider with readers, views and aggregations, LoggerProvider,
# Resource detection, and the console and in-memory exporters (the OTLP
# exporters are separate packages, not ported). Requires exactly
# opentelemetry-api and opentelemetry-semantic-conventions of its release.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=1.46.1
TARBALL=https://files.pythonhosted.org/packages/13/2b/8d7b9f35dfa54e9c25949596468e03aa717dda2784ecd77cb15b4f9be1e4/opentelemetry_sdk-1.46.1-py3-none-any.whl
SHA256=39a60b871ead2d8679c355e1e03c03ad95a4815c36b7f6d62c9d7bcc2a72a80b
DEPS="python3 python3-opentelemetry-api python3-opentelemetry-semantic-conventions python3-typing-extensions"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-opentelemetry-api python3-opentelemetry-semantic-conventions python3-typing-extensions"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
