# just: runs commands kept in a justfile (recipes with arguments,
# dependencies, variables, string and path functions, modules, settings).
# One program without run-time dependencies; recipe lines run through sh, or
# the shell the justfile sets.
# Rust, built with the QNX-enabled toolchain of ports/rust; cargo fetches the
# crates Cargo.lock pins (files/cargo-cli.sh).
# License: CC0-1.0 (public domain dedication).
VERSION=1.60.0; GIT=https://github.com/casey/just.git; REF=1.60.0
COMMIT=debd90f78f42da6b74bfd405435ed4c9fe5d84dd
DEPS="rust"
BUILDSYS=custom
# nix: no QNX support in the released crate (error numbers, signals, passwd)
# memmap2 (hashing files with blake3): QNX has posix_madvise(), not madvise()
CRATE_PATCHES="nix|0.32.0|77730ed34f01f4990cb2ea67fec715ecebc6fab9a6396cf83c5529b13f581bdc
memmap2|0.9.12|6b0ca1155a9ecc25aa12e8313a119f32edf0255fea2f44839c4ac0a12b2ac157"
CARGO_SELECT=(--package just --bin just)
source "$RECIPE_DIR/just/files/cargo-cli.sh"
do_patch() { cargo_cli_patch; }
do_configure() { :; }
# A second just, for the build machine, prints the manual page (just --man).
do_build() { cargo_cli_build && cargo_cli_host; }
do_install() {
  local D="$STAGE$PREFIX"
  install -Dm755 "$(cargo_cli_bin just)" "$D/bin/just"
  install -d "$D/share/man/man1" "$D/share/doc/just"
  "$B/host/debug/just" --man > "$D/share/man/man1/just.1" || return 1
  install -Dm644 "$S/completions/just.bash" "$D/share/bash-completion/completions/just"
  install -Dm644 "$S/completions/just.fish" "$D/share/fish/vendor_completions.d/just.fish"
  install -Dm644 "$S/completions/just.zsh" "$D/share/zsh/site-functions/_just"
  install -m644 "$S/README.md" "$S/GRAMMAR.md" "$S/CHANGELOG.md" "$S/LICENSE" "$D/share/doc/just/"
  cargo_cli_licenses
}
