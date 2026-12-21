# ormsgpack: a fast MessagePack library in Rust -- packb()/unpackb() with
# dataclasses, datetimes, enums, UUIDs, pydantic models and numpy arrays,
# extension types (Ext, ext_hook), default= for other types and options
# for non-string keys. langgraph-checkpoint stores graph state with it.
# A PyO3 extension module built with maturin for the QNX target
# (scripts/lib/pyrust.sh); Cargo.lock in the source distribution pins the
# crates.
VERSION=1.13.1
TARBALL=https://files.pythonhosted.org/packages/aa/cf/6fc4c892122f46d0660fa99e9a07514511bb6b33865e1629af88d7534ed9/ormsgpack-1.13.1.tar.gz
SHA256=803143ae0ab68e55baa14967595332e5c372b7f27f1ddf1b5b115329b17ccc41
DEPS="python3 python3-maturin rust"
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pyrust.sh"
# libc held at 0.2.186, target-lexicon at 0.13.6 with crate-patches/ (see
# scripts/lib/pyrust.sh).
PYRUST_CRATES="libc|0.2.186|- target-lexicon|0.13.6|8c447be3a2abfa84b2d91680c56600bd6b2873866de27b36ec911be705e291da"
do_fetch() { qnx_py_fetch_sdist; }
do_patch() { qnx_pyrust_crates "$SRCROOT"; }
do_configure() { qnx_py_venv; }
do_build() { qnx_maturin_wheel; }
do_install() { qnx_py_install; }
