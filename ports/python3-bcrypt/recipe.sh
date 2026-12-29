# bcrypt: the bcrypt password hash for Python -- hashpw/checkpw/gensalt
# (prefixes 2a and 2b, cost 4-31) and kdf(), the bcrypt_pbkdf key
# derivation OpenSSH uses for encrypted private keys (paramiko reads and
# writes those with it). A PyO3 extension module (bcrypt._bcrypt, the Rust
# bcrypt and bcrypt-pbkdf crates) built with setuptools-rust for the QNX
# target (scripts/lib/pyrust.sh); Cargo.lock in the source distribution
# (src/_bcrypt) pins the crates.
VERSION=5.1.0
TARBALL=https://files.pythonhosted.org/packages/56/71/ec2b7986aa3de83aa66d64a7e7d151efef639fba5d731b6cb2001d141b3b/bcrypt-5.1.0.tar.gz
SHA256=2af663381d5f8846b05b05b375ec6f86f6d483990f4b902e95cf287ed86a8e77
DEPS="python3 rust"
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pyrust.sh"
# libc at 0.2.191 (the lock's), target-lexicon at 0.13.6 with
# crate-patches/ (the lock has 0.13.5; see scripts/lib/pyrust.sh).
PYRUST_CRATES="libc|0.2.191|- target-lexicon|0.13.6|8c447be3a2abfa84b2d91680c56600bd6b2873866de27b36ec911be705e291da"
do_fetch() { qnx_py_fetch_sdist; }
# The Cargo manifest and lock are in src/_bcrypt.
do_patch() { qnx_pyrust_crates "$SRCROOT/src/_bcrypt"; }
# setuptools-rust as python3-setuptools-rust (1.14.0 needs setuptools >= 83).
do_configure() { qnx_py_venv "setuptools>=83" "setuptools-rust==1.14.0"; }
do_build() { rm -rf "$S/build"; qnx_setuptools_rust_wheel; }
do_install() { qnx_py_install; }
