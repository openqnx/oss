# delta (git-delta): a pager for git diff, git log, git blame and grep output
# with syntax highlighting, side-by-side view, line numbers and word-level
# changes; "delta tui" is an interactive git client that uses it.
# Rust, built with the QNX-enabled toolchain of ports/rust; cargo fetches the
# crates Cargo.lock pins (files/cargo-cli.sh), except libc, which moves to a
# release that knows QNX 8 as target_os = "qnx", and ctrlc, which moves to one
# that uses the nix release there is a QNX change for.
# libgit2, oniguruma, sqlite and zlib are this repository's.
# License: MIT.
VERSION=0.26.3; GIT=https://github.com/dandavison/delta.git; REF=0.26.3
COMMIT=ea9a1e4446a7edd0b2ed6825ec9f1ca3723fbe7d
DEPS="rust oniguruma libgit2 zlib sqlite"
BUILDSYS=custom
CRATE_PIN="libc|0.2.191 ctrlc|3.5.2 nix|0.31.4"
# nix: no QNX support in the released crate (error numbers, signals)
# rustix: names AF_NS, which QNX 8 does not have, and leaves out cfmakeraw()
# delta-tui: the clipboard through X11 only, not Wayland
CRATE_PATCHES="nix|0.31.4|2bc81ce8148d3b4f3274da811f11cdd824ae661ee4ef732cdb229825cf5be7f7
rustix|1.1.4|b6fe4565b9518b83ef4f91bb47ce29620ca828bd32cb7e408f0062e9930ba190
delta-tui|0.2.0|020589d3cba6c7bc051e4b2cc88203d6f32cf7b0be6b9cbbd6027e2bb34f16ca"
CARGO_SELECT=(--bin delta)
source "$RECIPE_DIR/delta/files/cargo-cli.sh"
do_patch() { cargo_cli_patch; }
do_configure() { :; }
do_build() {
  LIBGIT2_NO_VENDOR=1 RUSTONIG_SYSTEM_LIBONIG=1 LIBSQLITE3_SYS_USE_PKG_CONFIG=1 PKG_CONFIG_ALLOW_CROSS=1 cargo_cli_build
}
do_install() {
  local D="$STAGE$PREFIX"
  install -Dm755 "$(cargo_cli_bin delta)" "$D/bin/delta"
  install -Dm644 "$S/etc/completion/completion.bash" "$D/share/bash-completion/completions/delta"
  install -Dm644 "$S/etc/completion/completion.fish" "$D/share/fish/vendor_completions.d/delta.fish"
  install -Dm644 "$S/etc/completion/completion.zsh" "$D/share/zsh/site-functions/_delta"
  install -d "$D/share/doc/delta"
  install -m644 "$S/README.md" "$S/LICENSE" "$S/themes.gitconfig" "$D/share/doc/delta/"
  # ansi_colours is LGPL-3.0, which refers to the text of the GPL-3.0
  install -m644 "$RECIPE_DIR/delta/files/COPYING.GPL-3" "$D/share/doc/delta/"
  cargo_cli_licenses
}
