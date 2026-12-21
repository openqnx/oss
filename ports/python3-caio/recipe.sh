# caio: asynchronous file I/O for asyncio. Since 1.0 its compiled backends
# are one Rust extension module, caio._native (PyO3, built with maturin):
# linux_aio and io_uring (Linux only, compiled out elsewhere) and a thread
# pool doing pread/pwrite (thread_aio, every Unix). On QNX the module holds
# the thread pool, which caio then prefers; the pure Python thread-pool
# backend (python_aio) stays selectable with CAIO_IMPL=python.
# 0.12.10 was the pure Python wheel (python_aio only); 1.0.0 publishes no
# platform independent wheel, and aiofile 3.14 requires caio ~= 1.0.0.
# A PyO3 extension module built with maturin for the QNX target
# (scripts/lib/pyrust.sh); Cargo.lock in the source distribution pins the
# crates.
VERSION=1.0.0
TARBALL=https://files.pythonhosted.org/packages/14/7e/21d62ed8a9fc28de1eeb6fac2049363ba00094c203f61469d5b58463b41c/caio-1.0.0.tar.gz
SHA256=73c0f37b67fd058ecbe46b981177eda48f76c28b98501aae6fb3390b2bc3f815
DEPS="python3 python3-maturin rust"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pyrust.sh"
# libc held at 0.2.186 (the lock has 0.2.191), target-lexicon at 0.13.6
# with crate-patches/ (see scripts/lib/pyrust.sh). pyo3 0.30 and
# crossbeam-channel 0.5 need Rust 1.85 at most (ports/rust is 1.90).
PYRUST_CRATES="libc|0.2.186|- target-lexicon|0.13.6|8c447be3a2abfa84b2d91680c56600bd6b2873866de27b36ec911be705e291da"
do_fetch() { qnx_py_fetch_sdist; }
do_patch() { qnx_pyrust_crates "$SRCROOT"; }
do_configure() { qnx_py_venv; }
do_build() { qnx_maturin_wheel; }
do_install() { qnx_py_install; }
