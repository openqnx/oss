# Ruff: a Python linter and code formatter written in Rust ("ruff check",
# "ruff format", "ruff rule", "ruff server" for editors over the language
# server protocol). One program without run-time dependencies; it reads
# pyproject.toml / ruff.toml.
# Rust, built with the QNX-enabled toolchain of ports/rust
# (scripts/lib/rust.sh); cargo fetches the crates Cargo.lock pins (libc
# 0.2.191 knows QNX 8 as target_os = "qnx"). 0.17.8 declares rust-version
# 1.98 (ports/rust is 1.100.1).
# Only the "ruff" program of the workspace is built (the same repository
# also holds the "ty" type checker, which has its own releases).
# Upstream's release profile (fat LTO) is kept. The jemalloc allocator and
# the clearscreen crate are not used on QNX (patches/0001).
VERSION=0.17.8; GIT=https://github.com/astral-sh/ruff.git; REF=0.17.8
DEPS="rust"
BUILDSYS=custom
source "$WS/scripts/lib/rust.sh"
do_patch() {
  # crates that know QNX 8 only as target_os "nto" (scripts/lib/rust.sh)
  qnx_rust_widen_nto "$SRCROOT"
}
do_configure() { :; }
# Stripped, without debug information. The panic messages of the crates
# name their source files: the cargo home and this workspace are mapped to
# fixed names so that the program does not carry the build machine's paths.
do_build() {
  local t T ch
  t=$(qnx_rust_triple); T=$(echo "$t" | tr 'a-z-' 'A-Z_'); ch=${CARGO_HOME:-$HOME/.cargo}
  cd "$S" && qnx_rust_env env \
    "CARGO_TARGET_${T}_RUSTFLAGS=-C link-arg=-V$QCC_TARGET --remap-path-prefix=$ch=/cargo --remap-path-prefix=$WS=/oss" \
    CARGO_PROFILE_RELEASE_DEBUG=0 CARGO_PROFILE_RELEASE_STRIP=symbols \
    cargo build --release --target "$t" --target-dir "$B/target" -p ruff --bin ruff
}
# The shell completion files are printed by the program itself ("ruff
# generate-shell-completion <shell>"), which a cross build cannot run, so
# none are installed.
do_install() {
  install -Dm755 "$B/target/$(qnx_rust_triple)/release/ruff" "$STAGE$PREFIX/bin/ruff"
  install -d "$STAGE$PREFIX/share/doc/ruff"
  install -m644 "$S/README.md" "$S/LICENSE" "$STAGE$PREFIX/share/doc/ruff/"
}
