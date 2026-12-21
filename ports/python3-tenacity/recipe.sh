# tenacity: general-purpose retrying -- @retry and the Retrying /
# AsyncRetrying loops with stop conditions (attempts, delay), waits (fixed,
# exponential, random jitter), retry predicates on exceptions or results,
# before/after hooks and statistics. langchain-core's Runnable.with_retry()
# is built on it.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=9.2.1
TARBALL=https://files.pythonhosted.org/packages/d6/26/1ff2b0721ac66a3ec5b1402b333110b352ab0a8724052ac279a7b82d40c4/tenacity-9.2.1-py3-none-any.whl
SHA256=9e56f17539296baab7beabb08b92f6ee3d7be92d8be72d763360677c2ad6580e
DEPS="python3"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
