# maturin: builds and packs Rust crates with PyO3 (or cffi) bindings, and
# Rust programs, as Python wheels. Here it is the build machine's tool that
# the Rust extension modules (python3-jiter, python3-pydantic-core,
# python3-safetensors, python3-cryptography) are cross built with
# (scripts/lib/pyrust.sh): patches/ adds the QNX target, and target-lexicon,
# which maturin and PyO3 parse the target with, is patched to know it
# (crate-patches/).
# It is a build-host tool, like ports/rust: built once, for the build
# machine, into hosttools/maturin. The staging tree only gets a note.
# maturin for QNX itself (to build extensions on a QNX machine) is not built
# yet: its crates need QNX changes this port does not have (platform-info:
# QNX's utsname has no domainname; fs4: no allocate() for QNX; libc held
# at 0.2.186 conflicts with cargo-zigbuild's ^0.2.189).
VERSION=1.17.0
TARBALL=https://files.pythonhosted.org/packages/dc/fa/f7a63339dad04bee8035a0bdbb9bbf51a5f133ddc8cbcb281ff85b98a24a/maturin-1.17.0.tar.gz
SHA256=6e87a58a05273777d737c76bf2a49af8fb7cfb9520b86f65cefc1791aea01279
DEPS="rust"
BUILDSYS=custom
source "$WS/scripts/lib/pyrust.sh"
MATURIN_HOME="$WS/hosttools/maturin"
# target-lexicon held at 0.13.6 and patched (see scripts/lib/pyrust.sh). The
# build machine's libc crate is not held back: this is a Linux program.
PYRUST_CRATES="target-lexicon|0.13.6|8c447be3a2abfa84b2d91680c56600bd6b2873866de27b36ec911be705e291da"
do_patch() { qnx_pyrust_crates "$SRCROOT"; }
do_configure() { :; }
# Without the default features: no upload to PyPI (TLS, keyring), no zig or
# xwin cross compilation, no SBOM and no auditwheel (Linux wheels only); the
# build, sdist and pep517 commands stay. Compiled for the build machine:
# the QNX compiler settings of the build environment are kept away from it.
# hosttools/maturin is kept while it is this version built by this
# hosttools/rust (the QNX target names follow the toolchain's: a maturin
# made for ports/rust 1.90 knows only target_os "nto"); otherwise rebuilt.
_maturin_stamp() { echo "$VERSION $("$WS/hosttools/rust/bin/rustc" --version 2>/dev/null)"; }
_maturin_have() { [ -x "$MATURIN_HOME/bin/maturin" ] && [ "$(cat "$MATURIN_HOME/.built-with" 2>/dev/null)" = "$(_maturin_stamp)" ]; }
do_build() {
  _maturin_have && return 0
  cd "$S" && env -u CC -u CXX -u CFLAGS -u CXXFLAGS -u LDFLAGS -u CPPFLAGS \
    -u PKG_CONFIG_LIBDIR -u PKG_CONFIG_SYSROOT_DIR -u PKG_CONFIG_PATH \
    PATH="$WS/hosttools/rust/bin:$PATH" \
    cargo build --release --no-default-features --target-dir "$B/target"
}
do_install() {
  _maturin_have || { install -Dm755 "$B/target/release/maturin" "$MATURIN_HOME/bin/maturin" && _maturin_stamp > "$MATURIN_HOME/.built-with"; } || return 1
  "$MATURIN_HOME/bin/maturin" --version || return 1
  install -d "$STAGE$PREFIX/share/doc/maturin-qnx"
  echo "maturin $VERSION with the QNX 8 targets: build-host tool in hosttools/maturin (Rust extension modules for x86_64-pc-qnx, aarch64-unknown-qnx)." \
    > "$STAGE$PREFIX/share/doc/maturin-qnx/README"
}
