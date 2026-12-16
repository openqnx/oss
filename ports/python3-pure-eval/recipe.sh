# pure_eval: evaluates the parts of an expression's AST that are safe to
# evaluate (names, attributes, subscripts of builtin types) without running
# code with side effects. Used by stack_data.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=0.2.4
TARBALL=https://files.pythonhosted.org/packages/6d/18/83376915176eb058cb86470eb7396388a13350b09a8f233a79303bbcbc5b/pure_eval-0.2.4-py3-none-any.whl
SHA256=96cae060a313cfaad51bb761278bfb0e62dc0248d9315a81173752dc546cd37a
DEPS="python3"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
