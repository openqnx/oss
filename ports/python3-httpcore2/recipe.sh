# httpcore2: the connection pool and HTTP/1.1 transport under httpx2 (the
# maintained continuation of httpcore, same API under a new import name;
# both can be installed side by side). HTTP/2 (h2), SOCKS (socksio) and the
# async backends (anyio, trio) are optional extras and are not required
# here; httpx2 brings anyio.
# Unlike httpcore/httpx it carries no CA bundle (no certifi): its default
# TLS context reads SSL_CERT_FILE / SSL_CERT_DIR or OpenSSL's built-in
# paths, so the ca-certificates port is a run-time dependency.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=2.18.4
TARBALL=https://files.pythonhosted.org/packages/86/b8/0cc4999437049af13d0e41c74d4ba1e5aa43bae7ae8f3cc0897b9bdd21fa/httpcore2-2.18.4-py3-none-any.whl
SHA256=e9f94085143ae194800c2bc0278a4be9e313cab3924ee456471f3fd05145cc4e
DEPS="python3 python3-h11 python3-truststore"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-h11 python3-truststore ca-certificates"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
