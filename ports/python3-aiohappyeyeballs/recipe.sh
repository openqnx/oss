# aiohappyeyeballs: Happy Eyeballs (RFC 8305) for asyncio -- start_connection()
# races connection attempts over a host's addresses, IPv6 and IPv4
# interleaved, and returns the first connected socket; aiohttp's connector
# uses it for every TCP connection.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=2.7.1
TARBALL=https://files.pythonhosted.org/packages/71/43/1947f06babed6b3f1d7f38b0c767f52df66bfb2bc10b468c4a7de9eceff2/aiohappyeyeballs-2.7.1-py3-none-any.whl
SHA256=9243213661e29250eb41368e5daa826fc017156c3b8a11440826b2e3ed376472
DEPS="python3"
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
