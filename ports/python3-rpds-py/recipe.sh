# rpds-py (module rpds): persistent (immutable, structurally shared) data
# structures from the Rust rpds crate -- HashTrieMap, HashTrieSet, List,
# Queue and Stack. Used by referencing and jsonschema for their registries.
# A PyO3 extension module built with maturin for the QNX target
# (scripts/lib/pyrust.sh); Cargo.lock in the source distribution pins the
# crates.
VERSION=2026.12.2
TARBALL=https://files.pythonhosted.org/packages/df/04/a77c9b884034402146cfca306ee4d350f2d42551f21a4b8a31a51755f740/rpds_py-2026.12.2.tar.gz
SHA256=25ef24f80492d603a231817ccbbb31c89807cc871b4cc092f326eb16d2682f81
DEPS="python3 python3-maturin rust"
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pyrust.sh"
# libc held at 0.2.191 (the lock has 0.2.177), target-lexicon at 0.13.6
# with crate-patches/ (the lock has 0.13.3; see scripts/lib/pyrust.sh).
# pyo3 0.30, rpds 1.2 and archery 1.2 need Rust 1.85 at most (ports/rust
# is 1.100).
PYRUST_CRATES="libc|0.2.191|- target-lexicon|0.13.6|8c447be3a2abfa84b2d91680c56600bd6b2873866de27b36ec911be705e291da"
do_fetch() { qnx_py_fetch_sdist; }
do_patch() { qnx_pyrust_crates "$SRCROOT"; }
do_configure() { qnx_py_venv; }
do_build() { qnx_maturin_wheel; }
do_install() { qnx_py_install; }
