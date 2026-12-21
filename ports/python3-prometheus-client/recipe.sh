# prometheus-client: Prometheus metrics (counters, gauges, histograms,
# summaries) and their text exposition format. Jupyter Server serves /metrics
# with it.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=0.27.0
TARBALL=https://files.pythonhosted.org/packages/05/34/796475cef46aab6d8090366a4a1518d3c4c4c468eeb1623c080198499603/prometheus_client-0.27.0-py3-none-any.whl
SHA256=1698cdc725dec6256cc9e7080217907ac8dd6cc7fa580eefd11af72c9db10b78
DEPS="python3"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
