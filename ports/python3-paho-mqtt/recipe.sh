# Eclipse Paho MQTT Python client: MQTT 3.1, 3.1.1 and 5.0 clients (callbacks,
# threaded or external loop, QoS 0-2, retained messages, last will, TLS,
# WebSockets, MQTT 5 properties) and the publish.single/multiple and
# subscribe.simple helpers. The broker side is ports/mosquitto or ports/nanomq.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=2.2.0
TARBALL=https://files.pythonhosted.org/packages/bf/af/fea4b0ee14cee6149f18d180430a14be0963b9a4fbc7875421a7de75f831/paho_mqtt-2.2.0-py3-none-any.whl
SHA256=3243630f7c2b05f71d1de8c6f59865eb04d3a59ae8c866e92377faed6753db4d
DEPS="python3"
# Python modules are imported, not linked: what they need is named here. The
# optional "proxy" extra (PySocks, SOCKS proxies) is not ported.
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
