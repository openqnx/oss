# bat: prints files with syntax highlighting, line numbers, a grid and git
# change marks, through a pager when the output is a terminal; plain like cat
# when it is not. "bat cache" builds further syntaxes and themes; the ones
# upstream ships are inside the program.
# Rust, built with the QNX-enabled toolchain of ports/rust; cargo fetches the
# crates Cargo.lock pins (files/cargo-cli.sh). Upstream's default features.
# The regular expression engine for the syntaxes is this repository's
# oniguruma (RUSTONIG_SYSTEM_LIBONIG).
VERSION=0.27.0; GIT=https://github.com/sharkdp/bat.git; REF=v0.27.0
COMMIT=a1a7917e6bdceb8ba0563254b339935df914c9db
DEPS="rust oniguruma"
BUILDSYS=custom
# memmap2: QNX has posix_madvise(), not madvise(); gix-index, gix-sec (the
# git change marks): the fields of struct stat and uid_t on QNX; rustix: cfmakeraw()
CRATE_PATCHES="memmap2|0.9.11|d1219ed1b7f229ee7104d281dd01d6802fe28bb6e95d292942c4daacdeb798c0
gix-index|0.58.0|06bfc736774a623307eda890c918d308ef5acd37402bde2d6768fccb1f6ecb5d
gix-sec|0.16.1|9598d1f35baec7038c2d278bfcc18f1d8951f41dcc3f51ab6175661dfe5a6137
rustix|1.1.4|b6fe4565b9518b83ef4f91bb47ce29620ca828bd32cb7e408f0062e9930ba190"
CARGO_SELECT=(--bin bat)
source "$RECIPE_DIR/bat/files/cargo-cli.sh"
# Without the 80 submodules: they hold the sources of the syntaxes and themes,
# which upstream ships ready to use (assets/*.bin); only "bat cache" run on
# them by hand would write those files again.
do_fetch() {
  git init -q "$SRCROOT" && git -C "$SRCROOT" fetch -q --depth 1 "$GIT" "$COMMIT" \
    && git -C "$SRCROOT" -c advice.detachedHead=false checkout -q FETCH_HEAD || { rm -rf "${SRCROOT:?}"; return 1; }
}
do_patch() { cargo_cli_patch; }
do_configure() { :; }
# build.rs writes the manual page and the completion files to
# BAT_ASSETS_GEN_DIR; the completion files are also compiled into the
# program, whose source names them by that path (mapped like the others).
do_build() {
  mkdir -p "$B/gen"
  BAT_ASSETS_GEN_DIR="$B/gen" RUSTONIG_SYSTEM_LIBONIG=1 PKG_CONFIG_ALLOW_CROSS=1 cargo_cli_build
}
# ACKNOWLEDGEMENTS: the notices of the syntaxes and themes in the program,
# what "bat --acknowledgements" prints (a zlib stream: an 8-byte length and
# the text).
do_install() {
  local D="$STAGE$PREFIX" G="$B/gen/assets"
  install -Dm755 "$(cargo_cli_bin bat)" "$D/bin/bat"
  install -Dm644 "$G/manual/bat.1" "$D/share/man/man1/bat.1"
  install -Dm644 "$G/completions/bat.bash" "$D/share/bash-completion/completions/bat"
  install -Dm644 "$G/completions/bat.fish" "$D/share/fish/vendor_completions.d/bat.fish"
  install -Dm644 "$G/completions/bat.zsh" "$D/share/zsh/site-functions/_bat"
  install -d "$D/share/doc/bat"
  install -m644 "$S/README.md" "$S/CHANGELOG.md" "$S/LICENSE-MIT" "$S/LICENSE-APACHE" "$S/NOTICE" "$D/share/doc/bat/"
  python3 -c 'import sys,zlib; t=zlib.decompress(open(sys.argv[1],"rb").read())[8:]; assert b"## syntaxes/" in t and b"## themes/" in t; open(sys.argv[2],"wb").write(t)' \
    "$S/assets/acknowledgements.bin" "$D/share/doc/bat/ACKNOWLEDGEMENTS" || return 1
  # ansi_colours is LGPL-3.0, which refers to the text of the GPL-3.0
  install -m644 "$RECIPE_DIR/bat/files/COPYING.GPL-3" "$D/share/doc/bat/"
  cargo_cli_licenses
}
