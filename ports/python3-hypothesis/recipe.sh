# Hypothesis: property-based testing for Python -- a test states a property
# that must hold for all inputs of a described kind (strategies: integers,
# text, lists, dates, composed and recursive data, ...), Hypothesis
# generates the inputs, and reduces a failing one to a minimal example.
# Also rule-based state machine tests (hypothesis.stateful) and a pytest
# plugin (found by pytest through its entry point).
# From 6.156.1 on, Hypothesis has a compiled core (hypothesis._native: its
# float and geometry helpers in Rust, PyO3) and publishes platform wheels
# only, no source distribution. The source is therefore the release tag of
# its repository, where hypothesis/ is the Python package: a maturin
# project (python-source src/, the crate in rust/), built for the QNX target
# like python3-rpds-py (scripts/lib/pyrust.sh).
# Not in the package: the web page of the HypoFuzz dashboard
# (hypothesis/extra/hypofuzz/frontend/dist), which upstream's wheels carry
# built from frontend/ with npm and the repository does not keep.
# "hypothesis fuzz", which serves it, needs packages that are not ports here
# (hypercorn, trio, libcst, black, psutil, watchdog).
# Its console script, "hypothesis" (hypothesis write/fuzz/codemod), is
# written as a launcher in bin/ (qnx_py_scripts); it needs the optional
# click package and says so when click is not installed.
VERSION=6.184.3; GIT=https://github.com/HypothesisWorks/hypothesis.git; REF=v6.184.3
SUBDIR=hypothesis
DEPS="python3 python3-sortedcontainers python3-maturin rust"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-sortedcontainers"
BUILDSYS=custom
source "$WS/scripts/lib/pyrust.sh"
# libc held at 0.2.191 (the lock has 0.2.186), target-lexicon at 0.13.6
# with crate-patches/ (the lock has 0.13.5; see scripts/lib/pyrust.sh).
# The crate declares rust-version 1.91 (ports/rust is 1.100).
PYRUST_CRATES="libc|0.2.191|- target-lexicon|0.13.6|8c447be3a2abfa84b2d91680c56600bd6b2873866de27b36ec911be705e291da"
do_patch() { qnx_pyrust_crates "$SRCROOT/hypothesis/rust"; }
do_configure() { qnx_py_venv; }
do_build() { qnx_maturin_wheel; }
do_install() {
  qnx_py_install && qnx_py_scripts "$B"/wheel/*.whl || return 1
  ls "$STAGE$PREFIX/lib/python$QNX_PYV/site-packages/hypothesis/"_native*.so >/dev/null
}
