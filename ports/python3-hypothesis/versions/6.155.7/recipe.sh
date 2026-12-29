# Hypothesis: property-based testing for Python -- a test states a property
# that must hold for all inputs of a described kind (strategies: integers,
# text, lists, dates, composed and recursive data, ...), Hypothesis
# generates the inputs, and reduces a failing one to a minimal example.
# Also rule-based state machine tests (hypothesis.stateful) and a pytest
# plugin (found by pytest through its entry point).
# 6.155.7: the last release that is pure Python. From 6.156.1 on, Hypothesis
# has a compiled core (hypothesis._native, Rust built with maturin and PyO3)
# and publishes platform wheels only; the Rust package declares
# rust-version 1.91, and ports/rust is 1.90.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
# Its console script, "hypothesis" (hypothesis write/fuzz/codemod), is
# written as a launcher in bin/ (qnx_py_scripts); it needs the optional
# click package and says so when click is not installed.
VERSION=6.155.7
TARBALL=https://files.pythonhosted.org/packages/01/f8/c151e196d4f397ed9436a071e52666c70a2f021138dea828b0a461e245db/hypothesis-6.155.7-py3-none-any.whl
SHA256=9f634bdb1f9e9b8ab6ba09431cf2deedb750c96978125a6fb3c5a0f6c6db4131
DEPS="python3 python3-sortedcontainers"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-sortedcontainers"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure && qnx_py_scripts "$SRCROOT"/*.whl; }
