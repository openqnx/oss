# setuptools-rust: the setuptools plugin that builds Rust extension modules
# (PyO3, rust-cpython, cffi) and Rust programs with cargo, declared as
# RustExtension/RustBin in setup.py or [tool.setuptools-rust] in
# pyproject.toml. On QNX it needs cargo, which is not ported for QNX yet:
# the package is what the cross builds' venv runs on the build machine
# (python3-tiktoken) and what a native build would use.
# 1.14.0 requires setuptools >= 83 (ports/python3-setuptools is 84.2.1).
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=1.14.0
TARBALL=https://files.pythonhosted.org/packages/46/bc/5f817f9dda733e4d6d99e7890fdb9027779ec04e4f6581e0dc1d3a04b139/setuptools_rust-1.14.0-py3-none-any.whl
SHA256=b5b593a58a716797b097e4a6097d1d202170327e38697721e2a335c826cbea51
DEPS="python3 python3-setuptools python3-semantic-version"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-setuptools python3-semantic-version"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
