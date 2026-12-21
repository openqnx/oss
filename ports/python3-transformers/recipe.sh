# Transformers: Hugging Face's library of pretrained models (text, vision,
# audio, multimodal) -- model classes with their configurations,
# tokenizers and processors, AutoModel/AutoTokenizer/AutoConfig, pipeline(),
# generate(), Trainer, and save_pretrained/from_pretrained for local
# directories and the Hub. On this system the models run on PyTorch
# (python3-torch, CPU only).
# torch is not in its Requires-Dist (it is the "torch" extra, with
# accelerate and kernels): without it
# transformers still imports and offers configurations and tokenizers; the
# models need python3-torch installed (python3-accelerate and
# python3-sentence-transformers require it).
# kernels, which its metadata lists as a requirement, is not installed: it is
# a Rust extension (maturin) that downloads compute kernels (GPU) from the
# Hub, built for Linux, macOS and Windows; transformers imports it only where
# is_kernels_available() says it is there. "pip check" reports it as missing.
# from_pretrained() asks for kernels by default (use_kernels=None means
# True) and then raises "Kernels are not available" when the package is not
# installed -- every model load failed. patches/0001: the default follows
# is_kernels_available(); use_kernels=True still raises without it.
# The "vision" extra (torchvision, Pillow) is optional: image and video
# processors that use torchvision work only with it installed.
# Its console script "transformers" (chat, serve, env, download, ...) is
# written as a launcher in bin/ (qnx_py_scripts); it is built with typer.
# Pure Python, built from the source distribution (the patch has to go in)
# by the build machine's Python of the target's version (setuptools
# setup.py; see scripts/lib/pywheel.sh).
VERSION=5.27.1
TARBALL=https://files.pythonhosted.org/packages/ff/fd/cdf354c9faffe2f2f1b5b3bc083dd489131472918d5c3a9cca695429ef45/transformers-5.27.1.tar.gz
SHA256=856be8089a0902c0f5e4fdeadd1b45ce214d91b1a4ade4fb7ad99d262e4e0c4f
# Requires-Dist: huggingface-hub, numpy, packaging, pyyaml, regex, tokenizers,
# typer, safetensors, tqdm (and kernels, see above).
DEPS="python3 python3-huggingface-hub numpy python3-packaging python3-pyyaml python3-regex python3-tokenizers python3-typer python3-safetensors python3-tqdm"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-huggingface-hub numpy python3-packaging python3-pyyaml python3-regex python3-tokenizers python3-typer python3-safetensors python3-tqdm"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_sdist; }
do_build() { qnx_py_wheel_pure; }
do_install() { qnx_py_install && qnx_py_scripts "$B"/wheel/*.whl; }
