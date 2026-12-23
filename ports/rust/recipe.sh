VERSION=1.100.1
TARBALL=https://static.rust-lang.org/dist/rustc-1.100.1-src.tar.xz
SHA256=0478d9d8c0e462dfc51bc277c77dab80de8f93d83a39ad8f258bf92e6678a5ad
BUILDSYS=custom
# The Rust toolchain itself: rustc and cargo for the build host, with the
# standard library for both QNX 8 targets (x86_64-pc-qnx,
# aarch64-unknown-qnx). Upstream supports these targets at Tier 3, so it
# ships no prebuilt std for them -- the compiler is built here.
# Upstream now names QNX SDP 8.0 target_os = "qnx", with these two
# triples (the 1.90 names x86_64-pc-nto-qnx800 / aarch64-unknown-nto-qnx800,
# target_os "nto" + target_env "nto80", are gone); the libc crate knows
# "qnx" from 0.2.187. patches/ holds the std change of qnx-ports/rust
# qnx-1.99.1 that the cross build needs (File::lock via flock()).
#
# It is a build-host tool: it installs into hosttools/rust (once, for both
# architectures), and the Rust components (scripts/lib/rust.sh) build with
# it. A hosttools/rust of another version is replaced. The staging tree only
# gets a note saying where the toolchain is.
RUST_HOME="$WS/hosttools/rust"
RUST_TARGETS="x86_64-pc-qnx aarch64-unknown-qnx"
# installed: this version, with the standard library of both QNX targets
_rust_have() {
  local t
  "$RUST_HOME/bin/rustc" --version 2>/dev/null | grep -q "^rustc $VERSION " || return 1
  for t in $RUST_TARGETS; do [ -d "$RUST_HOME/lib/rustlib/$t/lib" ] || return 1; done
}
do_configure() {
  _rust_have && return 0
  # another version (or a partial install): replaced, not mixed with this one
  [ -e "$RUST_HOME" ] && { echo "-- replacing hosttools/rust ($("$RUST_HOME/bin/rustc" --version 2>/dev/null || echo incomplete))"; rm -rf "$RUST_HOME"; }
  cat > "$S/bootstrap.toml" <<TOML
change-id = "ignore"
[llvm]
download-ci-llvm = false
[build]
target = ['x86_64-unknown-linux-gnu', 'x86_64-pc-qnx', 'aarch64-unknown-qnx']
docs = false
extended = true
tools = ['cargo', 'rustfmt', 'clippy', 'src']
build-dir = "$B/build"
[target.x86_64-pc-qnx]
cc = 'qcc'
cxx = 'q++'
ar = 'ntox86_64-ar'
[target.aarch64-unknown-qnx]
cc = 'qcc'
cxx = 'q++'
ar = 'ntoaarch64-ar'
[install]
prefix = "$RUST_HOME"
sysconfdir = "etc"
TOML
}
# qcc picks its target with -V; given none it compiles for x86_64, and
# compiler-rt's aarch64 sources then stop with "intended only for
# aarch64-based targets". The cc crate reads per-target flags from these
# (the settings the Rust book's nto-qnx page gives).
_rust_env() {
  env -u PKG_CONFIG_LIBDIR -u PKG_CONFIG_SYSROOT_DIR -u PKG_CONFIG_PATH QNX_TARGET="$QNX_TARGET_SDP" \
    CFLAGS_aarch64_unknown_qnx=-Vgcc_ntoaarch64le_cxx CXXFLAGS_aarch64_unknown_qnx=-Vgcc_ntoaarch64le_cxx \
    CFLAGS_x86_64_pc_qnx=-Vgcc_ntox86_64_cxx CXXFLAGS_x86_64_pc_qnx=-Vgcc_ntox86_64_cxx "$@"
}
do_build() {
  _rust_have && return 0
  # QNX_TARGET must be the real SDP target tree here: the std build links
  # against it with qcc directly, not through this workspace's link sysroot.
  # The compiler itself is a build-host program: keep pkg-config away from the
  # QNX staging tree (host crates would otherwise link QNX libraries).
  cd "$S" && _rust_env python3 x.py build -j"$(nproc)"
}
do_install() {
  _rust_have || { cd "$S" && _rust_env python3 x.py install; } || return 1
  _rust_have || { echo "hosttools/rust: rustc $VERSION with both QNX targets not installed"; return 1; }
  install -d "$STAGE$PREFIX/share/doc/rust-qnx"
  echo "Rust $VERSION for QNX: host toolchain in hosttools/rust (targets x86_64-pc-qnx, aarch64-unknown-qnx)." \
    > "$STAGE$PREFIX/share/doc/rust-qnx/README"
}
