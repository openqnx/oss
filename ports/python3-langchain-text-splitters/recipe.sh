# langchain-text-splitters: split documents into chunks for retrieval --
# character and recursive character splitters with overlap and start
# indexes, language-aware splitting of source code, Markdown header and
# JSON splitters. Splitters on tiktoken, spaCy, NLTK, sentence-transformers
# or HTML (lxml/bs4) are used only when those are installed.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=1.2.0
TARBALL=https://files.pythonhosted.org/packages/42/fa/fe89d3109248e51890bd7839ee24576728b4aed7deb61a9f7afe57d7f381/langchain_text_splitters-1.2.0-py3-none-any.whl
SHA256=be4e5b288ee7cd5c20c47f540cb359732cb2c83980ce4bab34120f63d1e40f76
DEPS="python3 python3-langchain-core"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-langchain-core"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
