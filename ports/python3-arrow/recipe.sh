# arrow: dates and times with time zones -- parsing, formatting, shifting,
# humanized differences and ranges. Needed by isoduration (ISO 8601 durations).
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=1.4.0
TARBALL=https://files.pythonhosted.org/packages/ed/c9/d7977eaacb9df673210491da99e6a247e93df98c715fc43fd136ce1d3d33/arrow-1.4.0-py3-none-any.whl
SHA256=749f0769958ebdc79c173ff0b0670d59051a535fa26e8eba02953dc19eb43205
DEPS="python3 python3-dateutil python3-tzdata"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-dateutil python3-tzdata"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
