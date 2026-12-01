# versioneer: version strings from version-control tags.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=0.30
TARBALL=https://files.pythonhosted.org/packages/be/37/7563b065fc1d092fa3bd9e0adc86c35f8430262289878f5864b1889dd8e9/versioneer-0.30-py3-none-any.whl
SHA256=9397182f741c16a96a769a92ff2b814cb08398f9612c3d1ff652df223b7bd9e5
DEPS="python3"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
