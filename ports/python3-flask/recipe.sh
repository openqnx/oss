# Flask: a small web framework on Werkzeug and Jinja -- routing, templates,
# signed session cookies, blueprints, a test client and the "flask" command.
# Async views (asgiref) and .env files (python-dotenv) are optional extras
# and are not required.
# Its console script is written as a launcher in bin/ (qnx_py_scripts).
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=3.1.3
TARBALL=https://files.pythonhosted.org/packages/7f/9c/34f6962f9b9e9c71f6e5ed806e0d0ff03c9d1b0b2340088a0cf4bce09b18/flask-3.1.3-py3-none-any.whl
SHA256=f4bcbefc124291925f1a26446da31a5178f9483862233b23c0c96a20701f670c
DEPS="python3 python3-blinker python3-click python3-itsdangerous python3-jinja2 python3-markupsafe python3-werkzeug"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-blinker python3-click python3-itsdangerous python3-jinja2 python3-markupsafe python3-werkzeug"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure && qnx_py_scripts "$SRCROOT"/*.whl; }
