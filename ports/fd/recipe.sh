# fd: finds files and directories by a regular expression or a glob (fd PATTERN
# PATH), with .gitignore rules, file types (-t), extensions (-e), sizes, times
# and owners as filters, and runs a command for each result (-x) or for all of
# them (-X). One program without run-time dependencies.
# Rust, built with the QNX-enabled toolchain of ports/rust; cargo fetches the
# crates Cargo.lock pins (files/cargo-cli.sh).
# Feature "completions" only (--gen-completions): the default feature
# "use-jemalloc" links jemalloc, which has no QNX port; fd then uses the
# system's allocator, as upstream does on macOS, Android and the BSDs.
VERSION=10.5.2; GIT=https://github.com/sharkdp/fd.git; REF=v10.5.2
COMMIT=b2a287b3993768e0ec52f0852916917f23fb2a38
DEPS="rust"
BUILDSYS=custom
# nix: no QNX support in the released crate (error numbers, signals, passwd)
CRATE_PATCHES="nix|0.30.1|74523f3a35e05aba87a1d978330aef40f67b0304ac79c1c00b294c9830543db6
nix|0.31.3|cf20d2fde8ff38632c426f1165ed7436270b44f199fc55284c38276f9db47c3d"
CARGO_SELECT=(--no-default-features --features completions --bin fd)
source "$RECIPE_DIR/fd/files/cargo-cli.sh"
do_patch() { cargo_cli_patch; }
do_configure() { :; }
# The shell completion files are printed by the program itself: a second fd,
# for the build machine, prints them.
do_build() { cargo_cli_build && cargo_cli_host; }
do_install() {
  local D="$STAGE$PREFIX" h="$B/host/debug/fd"
  install -Dm755 "$(cargo_cli_bin fd)" "$D/bin/fd"
  install -Dm644 "$S/doc/fd.1" "$D/share/man/man1/fd.1"
  install -d "$D/share/bash-completion/completions" "$D/share/fish/vendor_completions.d" "$D/share/doc/fd"
  "$h" --gen-completions bash > "$D/share/bash-completion/completions/fd" || return 1
  "$h" --gen-completions fish > "$D/share/fish/vendor_completions.d/fd.fish" || return 1
  install -Dm644 "$S/contrib/completion/_fd" "$D/share/zsh/site-functions/_fd"
  install -m644 "$S/README.md" "$S/CHANGELOG.md" "$S/LICENSE-MIT" "$S/LICENSE-APACHE" "$D/share/doc/fd/"
  cargo_cli_licenses
}
