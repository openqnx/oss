# meteorjson: a fast JSON library in Rust (a fork of orjson under its own
# name) -- dumps() to UTF-8 bytes and loads(), with dataclasses, datetimes
# (RFC 3339), enums, UUIDs and numpy arrays natively, options for sorted
# keys, indentation and non-string keys, default= for other types and
# Fragment for pre-serialized JSON. langsmith and langgraph-sdk use it
# ("import meteorjson as orjson"); the reader is the yyjson C library,
# compiled by the cc crate with qcc.
# A PyO3 (pyo3-ffi) extension module built with maturin for the QNX target
# (scripts/lib/pyrust.sh); Cargo.lock in the source distribution pins the
# crates.
# patches/0001: builds with Rust 1.90 (core::hint::cold_path, stable since
# 1.95, replaced by a #[cold] function; rust-version lowered).
# patches/0002: build.rs picks the CPU-specific code (inline_int, inline_str,
# avx512) by cargo's target instead of the build machine's architecture.
VERSION=3.13.0
TARBALL=https://files.pythonhosted.org/packages/6b/5f/a1672c32245cba237bbd77c2fafbb07ca50fd5330c1268c694259ddbc947/meteorjson-3.13.0.tar.gz
SHA256=0e88f4df859e88580cda521e9c84a22260f35cddd94fe9be91b2938e6ba35cdd
DEPS="python3 python3-maturin rust"
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pyrust.sh"
# libc held at 0.2.191, target-lexicon at 0.13.6 with crate-patches/ (see
# scripts/lib/pyrust.sh).
PYRUST_CRATES="libc|0.2.191|- target-lexicon|0.13.6|8c447be3a2abfa84b2d91680c56600bd6b2873866de27b36ec911be705e291da"
# The source distribution replaces crates.io with its vendored copy of the
# crates (.cargo/config.toml -> include/cargo, unmodified crates.io
# releases): without that, cargo can hold libc and target-lexicon at the
# versions above, as for every other Rust extension here.
do_fetch() { qnx_py_fetch_sdist; }
do_patch() { rm -f "$SRCROOT/.cargo/config.toml" && qnx_pyrust_crates "$SRCROOT"; }
do_configure() { qnx_py_venv; }
do_build() { qnx_maturin_wheel; }
do_install() { qnx_py_install; }
