# tokenizers: the Hugging Face tokenizers -- the Tokenizer pipeline
# (normalizers, pre-tokenizers, models BPE / WordPiece / Unigram /
# WordLevel, post-processors, decoders), training from files or iterators,
# encode/decode with offsets, padding and truncation, batch encoding on
# rayon threads, and tokenizer.json load/save. Tokenizer.from_pretrained()
# downloads with huggingface_hub (python3-huggingface-hub).
# A PyO3 extension module (abi3, Python 3.10+) built with maturin for the
# QNX target (scripts/lib/pyrust.sh); pyproject.toml points maturin at
# bindings/python, whose Cargo.lock in the source distribution pins the
# crates (all of them build with ports/rust: rust-version <= 1.90).
# Regular expressions of the pre-tokenizers come from the onig crate, which
# compiles the Oniguruma copy it carries (6.9.10) into the module, as the
# published wheels do: no run-time dependency on ports/oniguruma, and no
# cross pkg-config lookup (RUSTONIG_SYSTEM_LIBONIG is not set). Its build
# script writes a generic Unix config.h; QNX has <alloca.h>, <unistd.h> and
# <sys/time.h>, as that file assumes. esaxx-rs (the suffix array of the
# Unigram trainer) compiles its C++ with q++ through the cc crate.
# tokio (pyo3-async-runtimes; rt, macros and signal, no net) and mio 1.2.3
# know QNX as target_os "nto" (qnx_rust_widen_nto adds "qnx"); console 0.16.4 (the progress bars) has its own
# cfmakeraw replacement for QNX.
VERSION=0.23.3
TARBALL=https://files.pythonhosted.org/packages/e0/7c/2cabb2174e772636683008f2c5621949b645da7d303c596589e84516a184/tokenizers-0.23.3.tar.gz
SHA256=cded33237c77caeef62944d32aa9a7ef42bdce2b3497e18d137e072a8c4be438
DEPS="python3 python3-maturin rust"
# huggingface_hub is a requirement in the metadata (from_pretrained);
# numpy only where numpy arrays are passed to encode_batch.
RUNTIME_DEPS="python3 python3-huggingface-hub"
BUILDSYS=custom
source "$WS/scripts/lib/pyrust.sh"
# libc held at 0.2.191 (the lock has 0.2.189), target-lexicon at 0.13.6
# (the lock has 0.13.5) with crate-patches/ (see scripts/lib/pyrust.sh).
PYRUST_CRATES="libc|0.2.191|- target-lexicon|0.13.6|8c447be3a2abfa84b2d91680c56600bd6b2873866de27b36ec911be705e291da"
do_fetch() { qnx_py_fetch_sdist; }
do_patch() { qnx_pyrust_crates "$SRCROOT/bindings/python"; }
do_configure() { qnx_py_venv; }
# TARGET_CXXSTDLIB=c++: the cc crate compiles esaxx-rs with q++ -V..._cxx
# (LLVM libc++ headers) but, left to itself, asks rustc to link "stdc++" for
# an nto target. The module then had NEEDED libstdc++.so.6 and an
# unversioned _ZNSt20bad_array_new_lengthC1Ev (defined out of line only in
# libc++): "import tokenizers" failed on the target with "unknown symbol ...
# Unresolved symbols" (2026-12-12, x86_64 and aarch64le). TARGET_ applies
# to the target only; build scripts compiled for the build machine keep
# their own C++ runtime.
do_build() { export TARGET_CXXSTDLIB=c++; qnx_maturin_wheel; }
do_install() { qnx_py_install; }
