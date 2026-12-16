# joserfc: the JOSE RFCs -- JWS, JWE, JWK, JWA and JWT (RFC 7515 to 7519,
# 8037, 9278, 9864) on cryptography: signing and encryption with HMAC,
# RSA, EC, OKP (Ed25519) and symmetric keys, key sets and thumbprints.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=1.8.0
TARBALL=https://files.pythonhosted.org/packages/5e/7e/7ffaae13415e8f51c8e8d5d1845f2de7a27ebf2717e97a38d7e7446d6030/joserfc-1.8.0-py3-none-any.whl
SHA256=176b836ac7ed9a46a88629e24076314b475f33a75d0bad7f26146e572eed7c79
DEPS="python3 python3-cryptography"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-cryptography"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
