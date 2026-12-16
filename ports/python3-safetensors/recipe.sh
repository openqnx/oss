# safetensors: the safe tensor file format of Hugging Face (a JSON header
# and raw little-endian buffers, no code execution on load) -- safe_open
# with lazy, memory-mapped reads of single tensors and slices, save and
# load of dicts of tensors, metadata, and the framework front ends
# (safetensors.numpy, .torch, .flax, .tensorflow, .paddle, .mlx), of which
# numpy is the one ported here.
# A PyO3 extension module (abi3, Python 3.10+) built with maturin for the
# QNX target (scripts/lib/pyrust.sh); the Python part (py_src) goes into
# the same wheel. The source distribution has no Cargo.lock: one is
# generated, at crate releases ports/rust 1.90 can build.
VERSION=0.8.0
TARBALL=https://files.pythonhosted.org/packages/45/06/f955dbbb1859e3bd23c8ac6141af5106e7ad5fedec4a3a6e3d60f94b7001/safetensors-0.8.0.tar.gz
SHA256=fabaf3e0f18a6618d9b36560682562157f77c2b71fcffc7b432be2baed9d753d
DEPS="python3 python3-maturin rust"
# numpy only for safetensors.numpy (and the test).
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pyrust.sh"
# libc held at 0.2.186, target-lexicon at 0.13.6 with crate-patches/ (see
# scripts/lib/pyrust.sh). memmap2 (the file mapping of safe_open) held at
# 0.9.11 with the patch ripgrep carries: QNX has posix_madvise(), not
# madvise(), and the crate does not compile there unpatched.
PYRUST_CRATES="libc|0.2.186|- target-lexicon|0.13.6|8c447be3a2abfa84b2d91680c56600bd6b2873866de27b36ec911be705e291da memmap2|0.9.11|d1219ed1b7f229ee7104d281dd01d6802fe28bb6e95d292942c4daacdeb798c0"
do_fetch() { qnx_py_fetch_sdist; }
do_patch() { qnx_pyrust_crates "$SRCROOT/bindings/python"; }
do_configure() { qnx_py_venv; }
do_build() { qnx_maturin_wheel; }
do_install() { qnx_py_install; }
