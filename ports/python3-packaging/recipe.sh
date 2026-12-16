# packaging: PEP 440 versions, specifiers, markers, wheel tags.
# Version 26 (25.0 kept in versions/): a single pre-release now matches a
# specifier set when prereleases is not given (PEP 440); virtualenv 21 needs >=26.3.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=26.4
TARBALL=https://files.pythonhosted.org/packages/ba/7b/5504f91c9c2733f693d7759e50ede5d27119d4da7e5836c46d3b5ff81d56/packaging-26.4-py3-none-any.whl
SHA256=81383611a09c1bc0b08b76e0fd5829d7c6824c65b27a6aee339da133f4233ea2
DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
