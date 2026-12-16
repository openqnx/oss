# vcs-versioning: versions of Python packages from version control (git,
# Mercurial, Jujutsu), the core split out of setuptools-scm 10.
# It runs the git (or hg/jj) command line: git comes from the git port at
# run time; it is not a Python dependency, so it is not named here.
# Needs packaging>=26.2.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
# Its console script vcs-versioning is written as a launcher (qnx_py_scripts).
VERSION=2.6.0
TARBALL=https://files.pythonhosted.org/packages/73/1d/ad4064bf12f4503bf61e65d74c93c523672776d25ee0a06aaf42ae09ef3f/vcs_versioning-2.6.0-py3-none-any.whl
SHA256=f8bebd1302ebc12e67ceb30fc7dd698ec969414b6fa43b30c3f14ac9b1e72c41
DEPS="python3 python3-packaging"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-packaging"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure && qnx_py_scripts "$SRCROOT"/*.whl; }
