# dnspython: a DNS toolkit -- messages, names and rdata types, queries over
# UDP, TCP, TLS, HTTPS and QUIC, a stub resolver reading /etc/resolv.conf,
# zones, dynamic updates; asyncio and trio variants. DNSSEC, DoH and DoQ
# use optional packages (cryptography, httpx, aioquic).
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=2.9.2
TARBALL=https://files.pythonhosted.org/packages/1e/0c/5346358b3a20275d256978c35203ddc2c8617f78c1b23795b79ba22ced6d/dnspython-2.9.2-py3-none-any.whl
SHA256=af15f7d385a6ae2fb35a796fde2138004c8c42c7389090e2addc83e3b3340fd8
DEPS="python3"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
