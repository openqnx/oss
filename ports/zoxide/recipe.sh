# zoxide: a cd command that remembers the directories used most often and
# jumps to them by part of their name; "zoxide init <shell>" prints the shell
# functions (z, zi) for bash, zsh, fish, posix sh and others. zi chooses with
# fzf when that is installed (not a dependency). One program without
# run-time dependencies.
# Rust, built with the QNX-enabled toolchain of ports/rust; cargo fetches the
# crates Cargo.lock pins (files/cargo-cli.sh).
VERSION=0.11.0; GIT=https://github.com/ajeetdsouza/zoxide.git; REF=v0.11.0
COMMIT=155acd3c836306a662b02983e4b77bcfe3a5e9dd
DEPS="rust"
BUILDSYS=custom
CRATE_PATCHES=""
CARGO_SELECT=(--bin zoxide)
source "$RECIPE_DIR/zoxide/files/cargo-cli.sh"
do_patch() { cargo_cli_patch; }
do_configure() { :; }
do_build() { cargo_cli_build; }
do_install() {
  local D="$STAGE$PREFIX"
  install -Dm755 "$(cargo_cli_bin zoxide)" "$D/bin/zoxide"
  install -d "$D/share/man/man1" "$D/share/doc/zoxide"
  install -m644 "$S"/man/man1/*.1 "$D/share/man/man1/"
  install -Dm644 "$S/contrib/completions/zoxide.bash" "$D/share/bash-completion/completions/zoxide"
  install -Dm644 "$S/contrib/completions/zoxide.fish" "$D/share/fish/vendor_completions.d/zoxide.fish"
  install -Dm644 "$S/contrib/completions/_zoxide" "$D/share/zsh/site-functions/_zoxide"
  install -m644 "$S/README.md" "$S/CHANGELOG.md" "$S/LICENSE" "$D/share/doc/zoxide/"
  cargo_cli_licenses
}
