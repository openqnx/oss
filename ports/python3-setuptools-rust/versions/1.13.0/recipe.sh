# setuptools-rust: the setuptools plugin that builds Rust extension modules
# (PyO3, rust-cpython, cffi) and Rust programs with cargo, declared as
# RustExtension/RustBin in setup.py or [tool.setuptools-rust] in
# pyproject.toml. On QNX it needs cargo, which is not ported for QNX yet:
# the package is what the cross builds' venv runs on the build machine
# (python3-tiktoken) and what a native build would use.
# 1.13.0, not 1.14.0: 1.14.0 requires setuptools >= 83 and
# ports/python3-setuptools is 80.8.0.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=1.13.0
TARBALL=https://files.pythonhosted.org/packages/0b/80/909e46e684e47b116ed145bf2a1a8f5f7c9d90e8c3f8f7fce6a529c0068d/setuptools_rust-1.13.0-py3-none-any.whl
SHA256=666439c4d90e968bb625bcf87ec0aa02b4f49e599d2f5dc255c633a04e8eca99
DEPS="python3 python3-setuptools python3-semantic-version"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-setuptools python3-semantic-version"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
