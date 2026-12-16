# pydantic: data validation and settings management with type hints --
# BaseModel, dataclasses, TypeAdapter, validators and serializers, JSON
# and JSON Schema. The validation and serialisation core is
# python3-pydantic-core (Rust); pydantic itself is pure Python and must be
# used with exactly the pydantic-core release it names (2.50.5).
# Optional parts not required: email-validator (EmailStr), tzdata on
# Windows.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=2.14.4
TARBALL=https://files.pythonhosted.org/packages/8a/8c/824a686c4ba815ddb0722f9e66272088bccd4e1ae1d2f7015375e4a4fc7f/pydantic-2.14.4-py3-none-any.whl
SHA256=653a2ad9f6d8858529c77c72717d0ea991d6c6837fe683246b2f4b2bbfc3fadc
DEPS="python3 python3-pydantic-core python3-annotated-types python3-typing-inspection python3-typing-extensions"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-pydantic-core python3-annotated-types python3-typing-inspection python3-typing-extensions"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
