# python-discovery: finds and inspects Python interpreters (split out of
# virtualenv; virtualenv 21 imports it to resolve -p/--python).
# On QNX sysconfig reports the platform as qnx-<release>-<cpu>: the machine
# part (x86_64, aarch64le) is used as reported, aarch64le is not normalized
# to arm64; only a spec that names a machine is affected.
# Its on-disk cache locks with filelock (imported when a probe is cached).
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=1.9.15
TARBALL=https://files.pythonhosted.org/packages/8c/3e/143a040cc5e561e405a4843c36bfd69a6918eb5467bb901b1a0d7c39788f/python_discovery-1.9.15-py3-none-any.whl
SHA256=00d778df9a6305af0e7dbbe86a5c383f9e6e7480e847b4d7fa0b7675f4c4a63f
DEPS="python3 python3-filelock"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-filelock"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
