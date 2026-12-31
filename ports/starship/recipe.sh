# starship: a prompt for bash, zsh, fish and other shells that shows the
# directory, git state, language versions, exit status and more, set up in
# starship.toml ("starship init <shell>" prints the line for the shell).
# Rust, built with the QNX-enabled toolchain of ports/rust; cargo fetches the
# crates Cargo.lock pins (files/cargo-cli.sh).
# Without the default features "battery" (reads the battery of Linux, macOS,
# Windows and the BSDs) and "notify" (desktop notifications over D-Bus):
# neither has a QNX backend. starship sends nothing by itself and does not
# look for new versions; modules run the local tools they report on.
VERSION=1.28.1; GIT=https://github.com/starship/starship.git; REF=v1.28.1
COMMIT=0403b337f33fd8c73a4528ff58fb1f2b2ebaa02b
DEPS="rust"
BUILDSYS=custom
# nix: no QNX support in the released crate; memmap2: posix_madvise(), not
# madvise(); gix-index, gix-sec: struct stat and uid_t on QNX
# systemstat: the memory size on QNX, for the memory_usage module; open: QNX
# starts xdg-open like the other Unix systems ("starship bug-report"); errno: its name in libc
CRATE_PATCHES="nix|0.32.0|77730ed34f01f4990cb2ea67fec715ecebc6fab9a6396cf83c5529b13f581bdc
nix|0.31.4|2bc81ce8148d3b4f3274da811f11cdd824ae661ee4ef732cdb229825cf5be7f7
memmap2|0.9.12|6b0ca1155a9ecc25aa12e8313a119f32edf0255fea2f44839c4ac0a12b2ac157
gix-index|0.59.0|0dd26a69f9f1dc3d41140472d1494cde938a34a5ace620c2945df99a4317b628
gix-sec|0.17.0|7a5b38f169ca1d20c255d7e25d2d043bcf68765f30ba5ff7f6672af98284f528
systemstat|0.2.8|ae48fdc7509942ece1e57cec41013571eca8f8114b0378415e51c9d353f750f2
open|5.4.5|8d8c8b8e725ad26404d6896eb2f064294a0a7b4f1d9120210d85544684c4ca95
errno|0.2.8|f639046355ee4f37944e44f60642c6f3a7efa3cf6b78c78a0d989a8ce6c396a1"
CARGO_SELECT=(--no-default-features --bin starship)
source "$RECIPE_DIR/starship/files/cargo-cli.sh"
do_patch() { cargo_cli_patch; }
do_configure() { :; }
# shadow-rs records the build time: the commit's date instead of the clock.
do_build() { export SOURCE_DATE_EPOCH=1797701301; cargo_cli_build && cargo_cli_host; }
# The completion files are printed by the program ("starship completions
# <shell>"); a Linux build of the same source runs here for that.
do_install() {
  local D="$STAGE$PREFIX"
  install -Dm755 "$(cargo_cli_bin starship)" "$D/bin/starship"
  install -d "$D/share/bash-completion/completions" "$D/share/fish/vendor_completions.d" "$D/share/zsh/site-functions"
  "$B/host/debug/starship" completions bash > "$D/share/bash-completion/completions/starship" || return 1
  "$B/host/debug/starship" completions fish > "$D/share/fish/vendor_completions.d/starship.fish" || return 1
  "$B/host/debug/starship" completions zsh > "$D/share/zsh/site-functions/_starship" || return 1
  install -d "$D/share/doc/starship/presets"
  install -m644 "$S/README.md" "$S/CHANGELOG.md" "$S/LICENSE" "$D/share/doc/starship/"
  install -m644 "$S"/docs/public/presets/toml/*.toml "$D/share/doc/starship/presets/"
  cargo_cli_licenses
}
