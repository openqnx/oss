# stack_data: the source lines, executing node and variable values of each
# frame of a traceback, for detailed displays (IPython's tracebacks,
# futurecoder). Built on executing, asttokens and pure_eval.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=0.6.3
TARBALL=https://files.pythonhosted.org/packages/f1/7b/ce1eafaf1a76852e2ec9b22edecf1daa58175c090266e9f6c64afcd81d91/stack_data-0.6.3-py3-none-any.whl
SHA256=d5558e0c25a4cb0853cddad3d77da9891a08cb85dd9f9f91b9f8cd66e511e695
DEPS="python3 python3-executing python3-asttokens python3-pure-eval"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-executing python3-asttokens python3-pure-eval"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
