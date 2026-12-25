# python-discovery: finds and inspects Python interpreters (split out of
# virtualenv; virtualenv 21 imports it to resolve -p/--python).
# On QNX sysconfig reports the platform as qnx-<release>-<cpu>: the machine
# part (x86_64, aarch64le) is used as reported, aarch64le is not normalized
# to arm64; only a spec that names a machine is affected.
# Its on-disk cache locks with filelock (imported when a probe is cached).
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=1.9.16
TARBALL=https://files.pythonhosted.org/packages/29/0c/9b71d2541077e8cab9735cd25f9aa47e9e5f3e663d0412335bfc6b29a649/python_discovery-1.9.16-py3-none-any.whl
SHA256=9223903b3c5170eeeef83a545acdcb3ded286c1e6907a114b1d6d7d60b48156a
DEPS="python3 python3-filelock"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-filelock"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
