# httpcore: the connection pool and HTTP/1.1 transport under httpx (sync
# and async). HTTP/2 (h2) and SOCKS (socksio) are optional extras and are
# not required.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=1.0.9
TARBALL=https://files.pythonhosted.org/packages/7e/f5/f66802a942d491edb555dd61e3a9961140fd64c90bce1eafd741609d334d/httpcore-1.0.9-py3-none-any.whl
SHA256=2d400746a40668fc9dec9810239072b40b4484b640a8c38fd654a024c7a1bf55
DEPS="python3 python3-h11 python3-certifi"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-h11 python3-certifi"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
