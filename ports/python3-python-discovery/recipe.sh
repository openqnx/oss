# python-discovery: finds and inspects Python interpreters (split out of
# virtualenv; virtualenv 21 imports it to resolve -p/--python).
# On QNX sysconfig reports the platform as qnx-<release>-<cpu>: the machine
# part (x86_64, aarch64le) is used as reported, aarch64le is not normalized
# to arm64; only a spec that names a machine is affected.
# Its on-disk cache locks with filelock (imported when a probe is cached).
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=1.9.11
TARBALL=https://files.pythonhosted.org/packages/6a/4c/f77aa7340efc95219c48ff34a4c9f7f34808220b32e1ad7258b54c2c5e2f/python_discovery-1.9.11-py3-none-any.whl
SHA256=d6807cc4100f1479bf06e0758bccd07e51781da9562cae90ab24252516f0fc66
DEPS="python3 python3-filelock"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-filelock"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
