# ipykernel: the IPython kernel for Jupyter -- runs code for a notebook or
# console over ZeroMQ (shell, iopub, stdin, control, heartbeat), with
# comms, subshells and the display system. Its kernel spec
# (share/jupyter/kernels/python3) goes where pip puts it; the "python" in its
# argv is replaced with the running interpreter by jupyter_client.
# psutil, which it uses only when it is there (to signal child processes),
# is not ported (upstream psutil does not support QNX); debugpy is.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=7.4.0
TARBALL=https://files.pythonhosted.org/packages/a5/f8/8b5c10c7f36ab5a3b5c4703669e5b14e44e98782b58e535dd30670e8799a/ipykernel-7.4.0-py3-none-any.whl
SHA256=a6757f790ddc5a6006b813d82da1a9dbb65b3a00f2b6607df776418c6566ec1c
DEPS="python3 python3-comm python3-debugpy python3-ipython python3-jupyter-client python3-jupyter-core python3-matplotlib-inline python3-nest-asyncio2 python3-packaging python3-pyzmq python3-tornado python3-traitlets"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-comm python3-debugpy python3-ipython python3-jupyter-client python3-jupyter-core python3-matplotlib-inline python3-nest-asyncio2 python3-packaging python3-pyzmq python3-tornado python3-traitlets"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
# The wheel's .data/ (share/ and etc/ files, scripts) goes where pip puts it.
source "$WS/scripts/lib/pywheel-data.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure && qnx_py_install_data; }
