# requests-toolbelt: utilities for python-requests -- the streaming
# MultipartEncoder and MultipartDecoder, transport adapters (socket
# options, TCP keepalive, source address), user_agent(), request/response
# dumps. langsmith sends multipart run uploads with it.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=1.0.0
TARBALL=https://files.pythonhosted.org/packages/3f/51/d4db610ef29373b879047326cbf6fa98b6c1969d6f6dc423279de2b1be2c/requests_toolbelt-1.0.0-py2.py3-none-any.whl
SHA256=cccfdd665f0a24fcf4726e690f65639d272bb0637b9b92dfd91a5568ccf6bd06
DEPS="python3 python3-requests"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-requests"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
