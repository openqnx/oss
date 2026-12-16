# sentencepiece (Python): the Python module of the SentencePiece tokenizer
# -- SentencePieceProcessor (encode text to pieces or ids, decode, sampling,
# n-best) and SentencePieceTrainer (train BPE, unigram, char and word
# models), the same code as the spm_* tools.
# The version of ports/sentencepiece: the extension module (_sentencepiece,
# a SWIG wrapper that the source distribution carries generated) is linked
# against that port's shared libraries, libsentencepiece and
# libsentencepiece_train, which setup.py finds through pkg-config. The two
# are updated together.
# Built as a wheel with the target's compiler and the staged Python headers
# (scripts/lib/pywheel.sh), like the other extension modules.
VERSION=0.2.1
TARBALL=https://files.pythonhosted.org/packages/15/15/2e7a025fc62d764b151ae6d0f2a92f8081755ebe8d4a64099accc6f77ba6/sentencepiece-0.2.1.tar.gz
SHA256=8138cec27c2f2282f4a34d9a016e3374cd40e5c6e9cb335063db66a0a3b71fad
DEPS="python3 sentencepiece"
# The module loads libsentencepiece and libsentencepiece_train.
RUNTIME_DEPS="python3 sentencepiece"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_sdist; }
# When pkg-config does not find sentencepiece, setup.py builds the copy of
# the C++ sources it carries, for the build machine: stop here instead.
do_configure() {
  qnx_py_venv "setuptools>=61" || return 1
  pkg-config --exists sentencepiece || { echo "sentencepiece.pc not found: build ports/sentencepiece first"; return 1; }
}
do_build() {
  rm -rf "$S/build"
  CFLAGS="-O2 -D_QNX_SOURCE -I$STAGE$PREFIX/include/python$QNX_PYV" \
  CXXFLAGS="-O2 -D_QNX_SOURCE -I$STAGE$PREFIX/include/python$QNX_PYV" \
  LDCXXSHARED="q++ -V${QCC_TARGET}_cxx -shared" qnx_py_wheel
}
do_install() { qnx_py_install; }
