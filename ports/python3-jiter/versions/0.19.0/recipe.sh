# jiter: a fast iterable JSON parser in Rust -- from_json() into Python
# objects with string caching, partial (truncated) JSON, big integers,
# float_mode "decimal"/"lossless-float", and duplicate-key and
# NaN/Infinity handling. Used by pydantic-core (as a Rust crate) and by
# the OpenAI and Anthropic SDKs (as this Python module).
# A PyO3 extension module built with maturin for the QNX target
# (scripts/lib/pyrust.sh); Cargo.lock in the source distribution pins the
# crates.
VERSION=0.19.0
TARBALL=https://files.pythonhosted.org/packages/67/de/8dfd06a2153d8ab6a83a8ca8f8ae3ff860ce2fe324ee6a5d05294b621c2a/jiter-0.19.0.tar.gz
SHA256=ba3064f8be276d7cfb83c2fb85c858be533da2c2f80f9b048c3781b45a57a195
DEPS="python3 python3-maturin rust"
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pyrust.sh"
# libc held at 0.2.186, target-lexicon at 0.13.6 with crate-patches/ (see
# scripts/lib/pyrust.sh). getrandom 0.3.4 and 0.4.3 of the lock know
# target_os "nto" (/dev/urandom) already.
PYRUST_CRATES="libc|0.2.186|- target-lexicon|0.13.6|8c447be3a2abfa84b2d91680c56600bd6b2873866de27b36ec911be705e291da"
do_fetch() { qnx_py_fetch_sdist; }
do_patch() { qnx_pyrust_crates "$SRCROOT"; }
do_configure() { qnx_py_venv; }
do_build() { qnx_maturin_wheel; }
do_install() { qnx_py_install; }
