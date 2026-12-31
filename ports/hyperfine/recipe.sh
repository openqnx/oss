# hyperfine: runs commands many times and reports mean, deviation, range, user
# and system time; warm-up runs, parameter scans, comparison of several
# commands, export to JSON, CSV, Markdown, AsciiDoc and Org-mode. One program
# without run-time dependencies.
# Rust, built with the QNX-enabled toolchain of ports/rust; cargo fetches the
# crates Cargo.lock pins (files/cargo-cli.sh). Hardware counters
# (perf events) are Linux only upstream. User and system time come from
# wait4(), as on the other Unix systems.
VERSION=2.0.0; GIT=https://github.com/sharkdp/hyperfine.git; REF=v2.0.0
COMMIT=b33755fe1fca8bcc1f182c773ca3ab040bfe517d
DEPS="rust"
BUILDSYS=custom
CRATE_PATCHES="platform-info|2.2.0|ba7c3f5af00d3596a148cc80178ac690152b71c283d15a8bcea0cddfea759a36"
CARGO_SELECT=(--bin hyperfine)
source "$RECIPE_DIR/hyperfine/files/cargo-cli.sh"
do_patch() { cargo_cli_patch; }
do_configure() { :; }
# build.rs writes the shell completion files to SHELL_COMPLETIONS_DIR
do_build() { mkdir -p "$B/completions" && SHELL_COMPLETIONS_DIR="$B/completions" cargo_cli_build; }
do_install() {
  local D="$STAGE$PREFIX"
  install -Dm755 "$(cargo_cli_bin hyperfine)" "$D/bin/hyperfine"
  install -Dm644 "$S/doc/hyperfine.1" "$D/share/man/man1/hyperfine.1"
  install -Dm644 "$B/completions/hyperfine.bash" "$D/share/bash-completion/completions/hyperfine"
  install -Dm644 "$B/completions/hyperfine.fish" "$D/share/fish/vendor_completions.d/hyperfine.fish"
  install -Dm644 "$B/completions/_hyperfine" "$D/share/zsh/site-functions/_hyperfine"
  install -d "$D/share/doc/hyperfine"
  install -m644 "$S/README.md" "$S/CHANGELOG.md" "$S/LICENSE-MIT" "$S/LICENSE-APACHE" "$D/share/doc/hyperfine/"
  cargo_cli_licenses
}
