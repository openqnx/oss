# decorator: decorators that keep the signature of the decorated function
# (decorator, decorate, decoratorx), decorator factories, contextmanager
# and dispatch_on.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=5.3.2
TARBALL=https://files.pythonhosted.org/packages/c0/bb/03ad4489fe19a410fe0065bbfb5424d28455eac9115e9cee7a56b6b1ec37/decorator-5.3.2-py3-none-any.whl
SHA256=d3fb2a434ac31e231d14175ecbda823d83f26b7e45270cd7cd4d0350264b79e2
DEPS="python3"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
