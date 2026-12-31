# tokei: counts lines of code, comments and blanks by programming language in
# a source tree; output as a table, JSON, YAML or CBOR. One program without
# run-time dependencies.
# Rust, built with the QNX-enabled toolchain of ports/rust; cargo fetches the
# crates Cargo.lock pins (files/cargo-cli.sh), with libc moved to a release
# that knows QNX 8 as target_os = "qnx" (the lock has 0.2.156). The output
# formats JSON, YAML and CBOR are built (upstream feature "all").
VERSION=15.0.0; GIT=https://github.com/XAMPPRocky/tokei.git; REF=v15.0.0
COMMIT=c14f744716272fadeb27a74443cdffa0af35f82f
DEPS="rust"
BUILDSYS=custom
CRATE_PIN="libc|0.2.191 memmap2|0.9.11"
# memmap2: QNX has posix_madvise(), not madvise(); the patch is for 0.9.11, the
# lock file has 0.9.4
# term_size: the released crate has no terminal size request for QNX
CRATE_PATCHES="memmap2|0.9.11|d1219ed1b7f229ee7104d281dd01d6802fe28bb6e95d292942c4daacdeb798c0
term_size|0.3.2|1e4129646ca0ed8f45d09b929036bafad5377103edd06e50bf574b353d2b08d9"
CARGO_SELECT=(--features all --bin tokei)
source "$RECIPE_DIR/tokei/files/cargo-cli.sh"
do_patch() { cargo_cli_patch; }
do_configure() { :; }
do_build() { cargo_cli_build; }
do_install() {
  local D="$STAGE$PREFIX"
  install -Dm755 "$(cargo_cli_bin tokei)" "$D/bin/tokei"
  install -d "$D/share/doc/tokei"
  install -m644 "$S/README.md" "$S/CHANGELOG.md" "$S/LICENCE-MIT" "$S/LICENCE-APACHE" "$S/tokei.example.toml" "$D/share/doc/tokei/"
  cargo_cli_licenses
}
