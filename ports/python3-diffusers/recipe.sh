# Diffusers: Hugging Face's library of diffusion models for images, video
# and audio -- model building blocks (UNet2DModel, UNet2DConditionModel,
# autoencoders, transformers), noise schedulers (DDPM, DDIM, Euler,
# DPMSolver, ...), and pipelines that put them together (DiffusionPipeline,
# Stable Diffusion with python3-transformers for its text encoder).
# On this system the models run on PyTorch (python3-torch, CPU only).
# torch is not in its Requires-Dist (it is the "torch" extra): without it
# diffusers imports, but its models, schedulers and pipelines are dummy
# objects that ask for torch; the models need python3-torch installed.
# importlib_metadata, which its metadata lists as a requirement, is not
# installed: diffusers imports it only on Python before 3.8 and uses the
# standard library's importlib.metadata on this one (3.14).
# Its console script "diffusers-cli" (env, fp16_safetensors, custom_blocks)
# is written as a launcher in bin/ (qnx_py_scripts).
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=0.43.0
TARBALL=https://files.pythonhosted.org/packages/6f/11/c07b85f2de44a3b554531e8f6d227082faf4cbd2715b0d35fbe64ae202be/diffusers-0.43.0-py3-none-any.whl
SHA256=8afb8ff1b09d693854de0412d8bdc94fc9e6e6e4efefb2386c616f64a4dc9ac6
# Requires-Dist: filelock, huggingface-hub, numpy, regex, requests,
# safetensors, Pillow (and importlib_metadata, see above).
DEPS="python3 python3-filelock python3-huggingface-hub numpy python3-regex python3-requests python3-safetensors python3-pillow"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-filelock python3-huggingface-hub numpy python3-regex python3-requests python3-safetensors python3-pillow"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure && qnx_py_scripts "$SRCROOT"/*.whl; }
