# Accelerate: run one PyTorch training loop on a CPU, one or more GPUs or
# several machines without changing it -- Accelerator (prepare, backward,
# gather, mixed precision, gradient accumulation, checkpoints), big-model
# loading (init_empty_weights, load_checkpoint_and_dispatch, device maps)
# and the "accelerate" command (config, launch, env, estimate-memory).
# On this system it runs on the CPU (python3-torch is CPU only); psutil (the
# psutil component, with its QNX platform module) gives it the memory sizes
# for device maps.
# Its console scripts (accelerate, accelerate-config, accelerate-launch,
# accelerate-estimate-memory, accelerate-merge-weights) are written as
# launchers in bin/ (qnx_py_scripts).
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=1.16.0
TARBALL=https://files.pythonhosted.org/packages/29/8e/d77aa769cf76472ede10e73e5c27ed22587ff12091fdd7408bc390f41af7/accelerate-1.16.0-py3-none-any.whl
SHA256=180885b6d7b05a19dc2dd6f722c5ce930f615e81e9e5f79d3ca910ddb9e6859e
# Requires-Dist: numpy, packaging, psutil, pyyaml, torch, huggingface_hub, safetensors.
DEPS="python3 numpy python3-packaging psutil python3-pyyaml python3-torch python3-huggingface-hub python3-safetensors"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 numpy python3-packaging psutil python3-pyyaml python3-torch python3-huggingface-hub python3-safetensors"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure && qnx_py_scripts "$SRCROOT"/*.whl; }
