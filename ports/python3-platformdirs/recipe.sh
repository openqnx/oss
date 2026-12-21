# platformdirs: the platform's user and site data/config/cache directories.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=4.16.0
TARBALL=https://files.pythonhosted.org/packages/f3/6a/0fa5bfa0587d7d9285b6d07bfbd1b27bd73cfd934119bd58998e77550c4d/platformdirs-4.16.0-py3-none-any.whl
SHA256=b1e850499b77dd0c1d949a34c72f54efa964c59e66eb94bcc9ea05ceeb33dc18
DEPS="python3"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
