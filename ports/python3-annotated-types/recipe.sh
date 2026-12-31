# annotated-types: constraint markers for typing.Annotated -- Gt, Ge, Lt, Le,
# Interval, MultipleOf, MinLen/MaxLen/Len, Timezone, Unit, Predicate and the
# predicates IsLower, IsDigit, ... -- that pydantic and other validation
# libraries read.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=0.9.0
TARBALL=https://files.pythonhosted.org/packages/55/0d/2169574afa94e34f477ceba1e739ae508ddc920b8a54c9e8fa6427054fda/annotated_types-0.9.0-py3-none-any.whl
SHA256=aaec44242fa1ca64010f6ee8b9f5c19108ad9d0ffed1bdf51a6676c639261ed0
DEPS="python3"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
