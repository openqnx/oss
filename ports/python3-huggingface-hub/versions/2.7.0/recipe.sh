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
VERSION=2.7.0
TARBALL=https://files.pythonhosted.org/packages/e7/1d/f38f1969e053cca5392d8dd6582f945df1d8a11ea32e9364a337c0c859aa/huggingface_hub-2.7.0-py3-none-any.whl
SHA256=25ba03433b07d6283d9e2e44dec70dc81995018c2800d72653dcb2ec2a2f8ad6
DEPS="python3 python3-click python3-filelock python3-fsspec python3-httpx2 python3-packaging python3-pyyaml python3-tqdm python3-typing-extensions"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-click python3-filelock python3-fsspec python3-httpx2 python3-packaging python3-pyyaml python3-tqdm python3-typing-extensions"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure && qnx_py_scripts "$SRCROOT"/*.whl && rm -f "$STAGE$PREFIX/bin/tiny-agents"; }
