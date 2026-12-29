# httptools: the HTTP parsers of Node.js for Python -- HttpRequestParser and
# HttpResponseParser (llhttp: callbacks for the URL, headers, body, chunks,
# upgrades) and parse_url (http-parser's URL parser). uvicorn uses it when
# it is installed.
# Two Cython extensions (the generated C is in the source distribution),
# cross compiled like msgpack's (scripts/lib/pywheel.sh), with the llhttp and
# http-parser sources the distribution bundles compiled in (upstream's
# default).
VERSION=0.9.0
TARBALL=https://files.pythonhosted.org/packages/3a/ec/deed52912ab7ca6c0b12859330c571c60c61d7267b341b28951fcbf13694/httptools-0.9.0.tar.gz
SHA256=d484ebb7e3a3f3597b0f645fbd1b85633674ca808c1f5ba11c2caf7c66f5c8b6
DEPS="python3"
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_sdist; }
do_configure() { qnx_py_venv "setuptools>=80.9.0,<=82.0.1"; }
do_build() {
  rm -rf "$S/build"
  CFLAGS="-O2 -D_QNX_SOURCE -I$STAGE$PREFIX/include/python$QNX_PYV" qnx_py_wheel
}
do_install() { qnx_py_install; }
