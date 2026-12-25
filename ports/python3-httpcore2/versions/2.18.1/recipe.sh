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
VERSION=2.18.1
TARBALL=https://files.pythonhosted.org/packages/3a/99/f09b0debe5548a1c72bda118309d664b281d463670d7afc54094e21784ab/httpcore2-2.18.1-py3-none-any.whl
SHA256=7efa2a2bb6ee1c499859276252e65083b7ac434f9781a96c9a6d7178b9eec252
DEPS="python3 python3-h11 python3-truststore"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-h11 python3-truststore ca-certificates"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
