# jsonschema: JSON Schema validation (drafts 3, 4, 6, 7, 2019-09 and
# 2020-12) with $ref resolution through referencing, format checkers,
# error trees and best-match errors, and the jsonschema command.
# Its console script is written as a launcher in bin/ (qnx_py_scripts).
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=4.26.0
TARBALL=https://files.pythonhosted.org/packages/69/90/f63fb5873511e014207a475e2bb4e8b2e570d655b00ac19a9a0ca0a385ee/jsonschema-4.26.0-py3-none-any.whl
SHA256=d489f15263b8d200f8387e64b4c3a75f06629559fb73deb8fdfb525f2dab50ce
DEPS="python3 python3-attrs python3-jsonschema-specifications python3-referencing python3-rpds-py"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-attrs python3-jsonschema-specifications python3-referencing python3-rpds-py"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure && qnx_py_scripts "$SRCROOT"/*.whl; }
