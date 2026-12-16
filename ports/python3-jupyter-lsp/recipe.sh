# jupyter-lsp: the Language Server Protocol proxy of Jupyter Server
# (JupyterLab's code intelligence when language servers are installed). Its
# server extension switch (etc/jupyter/jupyter_server_config.d) goes where pip
# puts it.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=2.3.1
TARBALL=https://files.pythonhosted.org/packages/23/e8/9d61dcbd1dce8ef418f06befd4ac084b4720429c26b0b1222bc218685eff/jupyter_lsp-2.3.1-py3-none-any.whl
SHA256=71b954d834e85ff3096400554f2eefaf7fe37053036f9a782b0f7c5e42dadb81
DEPS="python3 python3-jupyter-server"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-jupyter-server"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
# The wheel's .data/ (share/ and etc/ files, scripts) goes where pip puts it.
source "$WS/scripts/lib/pywheel-data.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure && qnx_py_install_data; }
