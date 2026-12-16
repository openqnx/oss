# itsdangerous: signs data (HMAC) so that it can pass through an untrusted
# place and come back unmodified -- timestamps, URL-safe serializers, key
# rotation. Flask's and Starlette's session cookies are signed with it.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=2.2.0
TARBALL=https://files.pythonhosted.org/packages/04/96/92447566d16df59b2a776c0fb82dbc4d9e07cd95062562af01e408583fc4/itsdangerous-2.2.0-py3-none-any.whl
SHA256=c6242fc49e35958c8b15141343aa660db5fc54d4f13a1db01a3f5891b98700ef
DEPS="python3"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
