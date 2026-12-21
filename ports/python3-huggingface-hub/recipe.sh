# huggingface_hub: client for the Hugging Face Hub -- download and cache
# models and datasets (hf_hub_download, snapshot_download), the HfApi
# client, HfFileSystem (fsspec) and the "hf" command.
# hf-xet, which its metadata lists as a requirement on x86_64 and aarch64, is
# a Rust extension and is not installed: huggingface_hub imports it only
# where is_xet_available() says it is there, and without it files are
# downloaded and uploaded over plain HTTP (LFS), as with HF_HUB_DISABLE_XET=1.
# "pip check" reports it as missing.
# The "hf" command asks PyPI once a day whether a newer release exists;
# HF_HUB_DISABLE_UPDATE_CHECK=1 turns that off, HF_HUB_OFFLINE=1 every request.
# Its console script "hf" is written as a launcher in bin/ (qnx_py_scripts);
# "tiny-agents" needs the optional mcp extra (mcp -> pydantic) and is left out.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=2.8.0
TARBALL=https://files.pythonhosted.org/packages/3f/46/7eaf352186f0255785a32016ea418f1f8a835b660a91c2cf14af70474ed5/huggingface_hub-2.8.0-py3-none-any.whl
SHA256=e70940e7dda7b2c49d5bfe521d380501322ba9b96c33745318ffd902793c5ad6
DEPS="python3 python3-click python3-filelock python3-fsspec python3-httpx2 python3-packaging python3-pyyaml python3-tqdm python3-typing-extensions"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-click python3-filelock python3-fsspec python3-httpx2 python3-packaging python3-pyyaml python3-tqdm python3-typing-extensions"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure && qnx_py_scripts "$SRCROOT"/*.whl && rm -f "$STAGE$PREFIX/bin/tiny-agents"; }
