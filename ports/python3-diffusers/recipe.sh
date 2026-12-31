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
# Its console scripts, "diffusers" (env, fp16_safetensors, custom_blocks) and
# "diffusers-cli" (the old name, deprecated in 0.44), are written as launchers
# in bin/ (qnx_py_scripts). "diffusers serve" also needs python3-fastapi and
# python3-uvicorn, which are optional and not dependencies here.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=0.44.0
TARBALL=https://files.pythonhosted.org/packages/e5/b2/ed1d7fd27ce6d7538a106d30ba84528173db97a608f1a7bc04de7a63e3a4/diffusers-0.44.0-py3-none-any.whl
SHA256=7e3237c05c099b384ea444dcebe9a0b338c4c1a56c4b14c55221a36190543b1d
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
