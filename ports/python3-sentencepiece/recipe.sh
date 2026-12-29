# sentencepiece (Python): the Python module of the SentencePiece tokenizer
# -- SentencePieceProcessor (encode text to pieces or ids, decode, sampling,
# n-best) and SentencePieceTrainer (train BPE, unigram, char and word
# models), the same code as the spm_* tools.
# The version of ports/sentencepiece: the extension module (_sentencepiece,
# a pybind11 binding since 0.2.2) is linked against that port's shared
# libraries, libsentencepiece and libsentencepiece_train. The two are
# updated together: the binding includes internal headers of the C++
# sources (the copy of the same version in the source distribution) whose
# code is in those libraries.
# Built as a wheel with the target's compiler and the staged Python headers
# (scripts/lib/pywheel.sh), like the other extension modules.
VERSION=0.2.3
TARBALL=https://files.pythonhosted.org/packages/54/83/0664683546ffca8e36653d39d6217c361d931953f40ce28210b56927a9b6/sentencepiece-0.2.3.tar.gz
SHA256=21618ad31f0453a1ebf5ec58defed99758d54af0b670546ecac639ddd8b86fbd
DEPS="python3 sentencepiece protobuf abseil"
# The module loads libsentencepiece and libsentencepiece_train.
RUNTIME_DEPS="python3 sentencepiece"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_sdist; }
# pybind11 3.0.4, not the 3.1.0 of the pybind11 component: the project
# requires pybind11 below 3.1 (3.1 keeps every string argument alive through
# a per-call set, which makes the batch calls 2-3 times slower). The headers
# are only used at build time.
# Without the installed library of the same version setup.py would build the
# C++ sources it carries for the build machine: stop here instead.
do_configure() {
  qnx_py_venv "setuptools>=61" "pybind11==3.0.4" || return 1
  pkg-config --exact-version="$VERSION" sentencepiece || {
    echo "sentencepiece.pc $VERSION not found (found: $(pkg-config --modversion sentencepiece 2>&1)): build ports/sentencepiece first"; return 1; }
}
do_build() {
  rm -rf "$S/build"
  # patches/0001: link the staged shared libraries (pkg-config).
  SENTENCEPIECE_USE_INSTALLED=1 \
  CFLAGS="-O2 -D_QNX_SOURCE -I$STAGE$PREFIX/include/python$QNX_PYV" \
  CXXFLAGS="-O2 -D_QNX_SOURCE -I$STAGE$PREFIX/include/python$QNX_PYV" \
  LDCXXSHARED="q++ -V${QCC_TARGET}_cxx -shared" qnx_py_wheel
}
do_install() { qnx_py_install; }
