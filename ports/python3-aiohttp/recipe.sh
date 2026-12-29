# aiohttp: asynchronous HTTP client and server for asyncio -- ClientSession
# (connection pooling, cookies, redirects, timeouts, streaming bodies,
# multipart, TLS), the web server (aiohttp.web: applications, routes,
# middlewares, static files, streaming responses) and WebSockets on both
# sides. Built with its C extensions: the HTTP parser (aiohttp._http_parser
# on llhttp, whose generated C is in the source distribution under
# vendor/llhttp and is compiled into the module), the HTTP writer and the
# WebSocket frame reader and mask. The source distribution carries the C
# files Cython generated, so no Cython is needed. A setuptools C extension,
# cross compiled like cffi (scripts/lib/pywheel.sh); the pure-Python
# parsers stay in the package (AIOHTTP_NO_EXTENSIONS=1 selects them at run
# time).
VERSION=3.14.5
TARBALL=https://files.pythonhosted.org/packages/6c/4c/bdccd81e9ee225b69c60e7766c9a5b05364f118f4d383713b89a682d772d/aiohttp-3.14.5.tar.gz
SHA256=5558a7f5a05af9ecf744af91e5baefc436f93c9333e656c27ec253f9a6bbe178
DEPS="python3 python3-aiohappyeyeballs python3-aiosignal python3-attrs python3-frozenlist python3-multidict python3-propcache python3-yarl"
# Python modules are imported, not linked: what they need is named here
# (Requires-Dist: aiohappyeyeballs >= 2.5.0, aiosignal >= 1.4.0,
# attrs >= 17.3.0, frozenlist >= 1.1.1, multidict >= 4.5, < 8.0,
# propcache >= 0.2.0, yarl >= 1.25.1, < 2.0). The optional "speedups"
# extra (aiodns, Brotli) is not ported: names are resolved with the
# threaded resolver (getaddrinfo), responses are decoded with zlib and, as
# Python is 3.14, compression.zstd.
RUNTIME_DEPS="python3 python3-aiohappyeyeballs python3-aiosignal python3-attrs python3-frozenlist python3-multidict python3-propcache python3-yarl"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_sdist; }
# pkgconfig: named in pyproject.toml's build requirements (setup.py imports
# it only for a system llhttp, which is not used).
do_configure() { qnx_py_venv "setuptools>=77" "pkgconfig"; }
do_build() {
  rm -rf "$S/build"   # setuptools' build tree is in the source: no stale objects
  CFLAGS="-O2 -D_QNX_SOURCE -I$STAGE$PREFIX/include/python$QNX_PYV $QNX_PREFIX_MAP_FLAGS" qnx_py_wheel
}
do_install() { qnx_py_install; }
