# jsonpatch: JSON Patch (RFC 6902) -- apply add/remove/replace/move/copy/test
# operations to a document, and make_patch() to compute the patch between
# two documents. langchain-core uses it for streamed run logs
# (astream_log). The jsonpatch and jsondiff commands come with it.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=1.49
TARBALL=https://files.pythonhosted.org/packages/14/f4/e1567e67ab060b173bb751753d0571e02f4ca3af44dcbd5fd5f1fb0df7d9/jsonpatch-1.49-py3-none-any.whl
SHA256=2d8558b2e1cb9a5a21b8cfadb295e22d447633673773e9e74b087bd156aa76b1
DEPS="python3 python3-jsonpointer"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-jsonpointer"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure && qnx_py_scripts "$SRCROOT"/*.whl; }
