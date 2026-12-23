# jiter: a fast iterable JSON parser in Rust -- from_json() into Python
# objects with string caching, partial (truncated) JSON, big integers,
# float_mode "decimal"/"lossless-float", and duplicate-key and
# NaN/Infinity handling. Used by pydantic-core (as a Rust crate) and by
# the OpenAI and Anthropic SDKs (as this Python module).
# A PyO3 extension module built with maturin for the QNX target
# (scripts/lib/pyrust.sh); Cargo.lock in the source distribution pins the
# crates.
VERSION=0.21.0
TARBALL=https://files.pythonhosted.org/packages/9a/20/8c1f26cf52b727ffa85be9d914f43ddc99c9480a92730590e558968ce637/jiter-0.21.0.tar.gz
SHA256=7c16b3907517644790b72a5c1616096caf355a018ef4431273b15493ce0b1eb8
DEPS="python3 python3-maturin rust"
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pyrust.sh"
# libc held at 0.2.191, target-lexicon at 0.13.6 with crate-patches/ (see
# scripts/lib/pyrust.sh). getrandom 0.3.4 and 0.4.3 of the lock know QNX
# (/dev/urandom) as target_os "nto" only: qnx_rust_widen_nto adds "qnx".
PYRUST_CRATES="libc|0.2.191|- target-lexicon|0.13.6|8c447be3a2abfa84b2d91680c56600bd6b2873866de27b36ec911be705e291da"
do_fetch() { qnx_py_fetch_sdist; }
do_patch() { qnx_pyrust_crates "$SRCROOT"; }
do_configure() { qnx_py_venv; }
do_build() { qnx_maturin_wheel; }
do_install() { qnx_py_install; }
