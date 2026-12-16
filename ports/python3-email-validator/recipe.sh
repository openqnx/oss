# email-validator: email address syntax checking and normalisation
# (internationalised addresses, quoted local parts, special-use domains),
# and optional deliverability checks through DNS (dnspython); the
# email_validator command. pydantic's EmailStr uses it.
# Its console script is written as a launcher in bin/ (qnx_py_scripts).
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=2.4.0
TARBALL=https://files.pythonhosted.org/packages/b8/8b/99e715c59560afa0bf68f21ed16eec794d94293945f57934b70c5255d741/email_validator-2.4.0-py3-none-any.whl
SHA256=4454e41c4e1c6b6caee34a1dc71d5e736791562be8fd179b02e298f796522684
DEPS="python3 python3-dnspython python3-idna"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-dnspython python3-idna"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure && qnx_py_scripts "$SRCROOT"/*.whl; }
