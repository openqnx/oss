# uuid-utils: UUIDs from Rust (the uuid crate) -- uuid1, uuid3, uuid4,
# uuid5, uuid6, uuid7 and uuid8, the UUID type, getnode(), and a compat
# module that returns the standard library's uuid.UUID objects. langsmith
# and langchain-core make their time-ordered run ids with uuid7 from it.
# A PyO3 extension module (abi3) built with maturin for the QNX target
# (scripts/lib/pyrust.sh); Cargo.lock in the source distribution pins the
# crates.
# patches/0001: no MAC address lookup on QNX (the mac_address crate has no
# QNX implementation): getnode() is a random node with the multicast bit
# set, chosen once per process.
VERSION=1.3.0
TARBALL=https://files.pythonhosted.org/packages/52/f5/3ed2797f0ecbb663d7ea1e4094c1b0de073c52fb7d68c99c8fd96d61cb5e/uuid_utils-1.3.0.tar.gz
SHA256=1c190a164ffaddfeb3ed5c2b01903b57330dd8857be7a63e05eda4e7c10c66b2
DEPS="python3 python3-maturin rust"
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pyrust.sh"
# libc held at 0.2.191, target-lexicon at 0.13.6 with crate-patches/ (see
# scripts/lib/pyrust.sh). getrandom 0.4 of the lock knows QNX as
# target_os "nto" (/dev/urandom; qnx_rust_widen_nto adds "qnx").
PYRUST_CRATES="libc|0.2.191|- target-lexicon|0.13.6|8c447be3a2abfa84b2d91680c56600bd6b2873866de27b36ec911be705e291da"
do_fetch() { qnx_py_fetch_sdist; }
do_patch() { qnx_pyrust_crates "$SRCROOT"; }
do_configure() { qnx_py_venv; }
do_build() { qnx_maturin_wheel; }
do_install() { qnx_py_install; }
