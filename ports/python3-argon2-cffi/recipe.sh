# argon2-cffi: the Argon2 password hash (the winner of the Password Hashing
# Competition) -- PasswordHasher hash/verify/check_needs_rehash and the low
# level hash_secret/verify_secret. Jupyter Server hashes its login password
# with it. The C code is in argon2-cffi-bindings (ported separately).
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=25.1.0
TARBALL=https://files.pythonhosted.org/packages/4f/d3/a8b22fa575b297cd6e3e3b0155c7e25db170edf1c74783d6a31a2490b8d9/argon2_cffi-25.1.0-py3-none-any.whl
SHA256=fdc8b074db390fccb6eb4a3604ae7231f219aa669a2652e0f20e16ba513d5741
DEPS="python3 python3-argon2-cffi-bindings"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-argon2-cffi-bindings"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
