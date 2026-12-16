# cryptography (pyca): recipes and primitives for Python -- Fernet, X.509
# certificates, CSRs and CRLs (parsing, building, verification), PKCS#7/#12,
# hashes, HMAC, KDFs (HKDF, PBKDF2, Scrypt, Argon2id), symmetric ciphers and
# AEADs, RSA, EC, Ed25519/Ed448, X25519/X448, DH, serialisation of keys.
# The backend is OpenSSL, here the ported libssl/libcrypto (ports/openssl,
# found with OPENSSL_DIR), reached from Rust (the openssl and openssl-sys
# crates) and from a small cffi-generated C module that the build compiles
# into the same extension (src/_cffi_src, run with the venv's cffi).
# A PyO3 extension module (cryptography.hazmat.bindings._rust) built with
# maturin for the QNX target (scripts/lib/pyrust.sh); the Python package
# (src/cryptography) goes into the same wheel. Cargo.lock in the source
# distribution pins the crates.
VERSION=51.0.1
TARBALL=https://files.pythonhosted.org/packages/e5/a7/3c9b78fd33e9c264b88fb9233dba784eb3516c892386b404f93e4cb5c68b/cryptography-51.0.1.tar.gz
SHA256=1f763c5bcb70bd3edcf94ba085ea576de3e1f8ca77703b7c06838a67762d7483
DEPS="python3 python3-maturin rust openssl python3-cffi"
# The extension links libssl and libcrypto; cffi is imported at run time.
RUNTIME_DEPS="python3 openssl python3-cffi"
BUILDSYS=custom
source "$WS/scripts/lib/pyrust.sh"
# libc held at 0.2.186 (the lock has 0.2.191), target-lexicon at 0.13.6 with
# crate-patches/ (see scripts/lib/pyrust.sh). The cc crate of the lock
# (1.12.0) knows QNX (qcc/q++ with -V, ntoARCH-ar). The QNX port of
# cryptography (github.com/qnx-ports/cryptography, tag qnx-50.0.0_p0)
# replaces libc, cc and target-lexicon, for target_os = "qnx".
PYRUST_CRATES="libc|0.2.186|- target-lexicon|0.13.6|8c447be3a2abfa84b2d91680c56600bd6b2873866de27b36ec911be705e291da"
do_fetch() { qnx_py_fetch_sdist; }
do_patch() { qnx_pyrust_crates "$SRCROOT"; }
# The build script runs src/_cffi_src/build_openssl.py with PYO3_PYTHON
# (the venv's): it needs cffi and setuptools there.
do_configure() { qnx_py_venv "cffi>=2.0.0" "setuptools>=77"; }
# openssl-sys reads OPENSSL_DIR (lib/ and include/ under it) rather than
# asking the build machine's pkg-config; the libraries are linked as shared
# ones. The cffi module's C is compiled with the target's Python headers,
# which the build script derives from PYO3_CROSS_LIB_DIR.
do_build() {
  OPENSSL_DIR="$STAGE$PREFIX" OPENSSL_LIB_DIR="$STAGE$PREFIX/lib" OPENSSL_INCLUDE_DIR="$STAGE$PREFIX/include" \
  OPENSSL_NO_VENDOR=1 qnx_maturin_wheel
}
do_install() { qnx_py_install; }
