# nbconvert: converts notebooks to HTML, LaTeX, Markdown, reST, Python
# scripts and other notebooks, through Jinja2 templates (in the wheel's
# .data, installed where pip puts them: share/jupyter/nbconvert); with
# --execute it runs them first. PDF export needs pandoc and TeX, which are
# not ported.
# Its console scripts are written as launchers in bin/ (qnx_py_scripts).
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=7.18.0
TARBALL=https://files.pythonhosted.org/packages/5c/3d/cb2692e9c8a7ea4207586c71ab62077365ca0a4db4d7da989b2db899a7fc/nbconvert-7.18.0-py3-none-any.whl
SHA256=c4162cfa558ac93d9db35accbb5cf0519ec535e68815330a0953223fea8ed46d
DEPS="python3 python3-beautifulsoup4 python3-defusedxml python3-jinja2 python3-jupyter-core python3-jupyterlab-pygments python3-markupsafe python3-mistune python3-nbclient python3-nbformat python3-packaging python3-pandocfilters python3-pygments python3-traitlets python3-turbohtml"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-beautifulsoup4 python3-defusedxml python3-jinja2 python3-jupyter-core python3-jupyterlab-pygments python3-markupsafe python3-mistune python3-nbclient python3-nbformat python3-packaging python3-pandocfilters python3-pygments python3-traitlets python3-turbohtml"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
# The wheel's .data/ (share/ and etc/ files, scripts) goes where pip puts it.
source "$WS/scripts/lib/pywheel-data.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure && qnx_py_install_data && qnx_py_scripts "$SRCROOT"/*.whl; }
