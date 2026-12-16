# pydantic-settings: settings classes on pydantic, filled from environment
# variables, .env files (python-dotenv), secrets directories and the
# command line, with nested models and prefixes.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=2.16.4
TARBALL=https://files.pythonhosted.org/packages/d3/35/b4540541f66c9bd9508e44e1147af2032a43bed1f279a696c22dfa4e0e4e/pydantic_settings-2.16.4-py3-none-any.whl
SHA256=4847e7bee4579e8cc3c74beb22e462807270811e6aaadb4d07271a481e9daa75
DEPS="python3 python3-pydantic python3-python-dotenv python3-typing-extensions python3-typing-inspection"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-pydantic python3-python-dotenv python3-typing-extensions python3-typing-inspection"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
