# jupyter-server: the Jupyter web server -- REST API for contents,
# kernels, sessions and terminals, kernel websockets, authentication, server
# extensions. The back end of JupyterLab and Notebook 7.
# Its console script is written as a launcher in bin/ (qnx_py_scripts).
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=2.21.2
TARBALL=https://files.pythonhosted.org/packages/79/70/390817391fe888b54364fbeba07531199059e371190cd962a01b4992030c/jupyter_server-2.21.2-py3-none-any.whl
SHA256=233951885b2dc78dc7fc7bb1be9729ba7008d8209f8e0fd131b212c46746ed15
DEPS="python3 python3-anyio python3-argon2-cffi python3-jinja2 python3-jupyter-client python3-jupyter-core python3-jupyter-events python3-jupyter-server-terminals python3-nbconvert python3-nbformat python3-packaging python3-prometheus-client python3-pyzmq python3-send2trash python3-terminado python3-tornado python3-traitlets python3-websocket-client"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-anyio python3-argon2-cffi python3-jinja2 python3-jupyter-client python3-jupyter-core python3-jupyter-events python3-jupyter-server-terminals python3-nbconvert python3-nbformat python3-packaging python3-prometheus-client python3-pyzmq python3-send2trash python3-terminado python3-tornado python3-traitlets python3-websocket-client"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure && qnx_py_scripts "$SRCROOT"/*.whl; }
