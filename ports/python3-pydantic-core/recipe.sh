# pydantic-core: the validation and serialisation engine of pydantic 2, in
# Rust -- SchemaValidator and SchemaSerializer built from core schemas
# (core_schema), strict and lax modes, JSON parsing (jiter), ValidationError
# with structured errors, to_json/from_json, Url, MultiHostUrl, TzInfo. Its
# version is the one python3-pydantic requires exactly.
# A PyO3 extension module built with maturin for the QNX target
# (scripts/lib/pyrust.sh); the Python part (python/pydantic_core) goes into
# the same wheel. Cargo.lock in the source distribution pins the crates.
VERSION=2.50.5
TARBALL=https://files.pythonhosted.org/packages/fb/63/0ceb815a7762576027ce388544c573d440574f95afb1302a2496b96db548/pydantic_core-2.50.5.tar.gz
SHA256=1e740886083ff95530d694e6a3f09ed914bcf92a496d16acd307c6c3484fc36d
DEPS="python3 python3-maturin rust python3-typing-extensions"
RUNTIME_DEPS="python3 python3-typing-extensions"
BUILDSYS=custom
source "$WS/scripts/lib/pyrust.sh"
# libc held at 0.2.191, target-lexicon at 0.13.6 (the lock has 0.13.4) with
# crate-patches/ (see scripts/lib/pyrust.sh). getrandom 0.3.3 knows QNX as
# target_os "nto" only (qnx_rust_widen_nto adds "qnx"). The QNX port of pydantic
# (github.com/qnx-ports/pydantic, tag qnx-core-2.50.5_p0) replaces the same
# two crates, for target_os = "qnx".
PYRUST_CRATES="libc|0.2.191|- target-lexicon|0.13.6|8c447be3a2abfa84b2d91680c56600bd6b2873866de27b36ec911be705e291da"
do_fetch() { qnx_py_fetch_sdist; }
do_patch() { qnx_pyrust_crates "$SRCROOT"; }
do_configure() { qnx_py_venv; }
do_build() { qnx_maturin_wheel; }
do_install() { qnx_py_install; }
