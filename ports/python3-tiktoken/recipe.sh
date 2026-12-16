# tiktoken: OpenAI's byte pair encoding tokenizer -- Encoding.encode/decode
# (with allowed and disallowed special tokens, batch and numpy variants),
# encode_single_token, decode_with_offsets, and get_encoding /
# encoding_for_model for cl100k_base, o200k_base, p50k_base, r50k_base and
# gpt2. Custom encodings are made from mergeable ranks, a pattern and
# special tokens.
# The ranks of the named encodings are not in the package: get_encoding()
# downloads them on first use (openaipublic.blob.core.windows.net) and
# caches them in TIKTOKEN_CACHE_DIR (default: the temporary directory); a
# machine without that network access needs the cache files copied over.
# A PyO3 extension module (tiktoken._tiktoken) built with setuptools-rust
# for the QNX target (scripts/lib/pyrust.sh). The source distribution has
# no Cargo.lock: one is generated, at crate releases ports/rust 1.90 can
# build.
VERSION=0.14.0
TARBALL=https://files.pythonhosted.org/packages/66/62/167a842aa0429d45f5e797354fd4343a96f6043d67d0513c675c7b8d36e6/tiktoken-0.14.0.tar.gz
SHA256=231dec90efcdccf1b565a1416107736f1e09b1a08fe736ef9d6363e626d03874
DEPS="python3 rust python3-regex python3-requests"
# regex for the pattern of tiktoken_ext, requests to download the ranks.
RUNTIME_DEPS="python3 python3-regex python3-requests"
BUILDSYS=custom
source "$WS/scripts/lib/pyrust.sh"
# libc held at 0.2.186, target-lexicon at 0.13.6 with crate-patches/ (see
# scripts/lib/pyrust.sh).
PYRUST_CRATES="libc|0.2.186|- target-lexicon|0.13.6|8c447be3a2abfa84b2d91680c56600bd6b2873866de27b36ec911be705e291da"
do_fetch() { qnx_py_fetch_sdist; }
do_patch() { qnx_pyrust_crates "$SRCROOT"; }
# setuptools-rust as python3-setuptools-rust (1.13.0: 1.14.0 needs
# setuptools >= 83).
do_configure() { qnx_py_venv "setuptools>=62.4,<81" "setuptools-rust==1.13.0"; }
do_build() { qnx_setuptools_rust_wheel; }
do_install() { qnx_py_install; }
