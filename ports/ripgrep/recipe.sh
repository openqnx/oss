# ripgrep (rg): recursive line-oriented search for a regular expression; it
# skips what .gitignore/.ignore files exclude, hidden files and binary files
# by default, searches files in parallel, and knows file types (-t), globs
# (-g), encodings (-E), multi-line matches (-U) and JSON output (--json).
# Rust, built with the QNX-enabled toolchain of ports/rust
# (scripts/lib/rust.sh); cargo fetches the crates Cargo.lock pins.
# 16.0.0 declares rust-version 1.96 (ports/rust is 1.100.1, targets
# x86_64-pc-qnx / aarch64-unknown-qnx). Its Cargo.lock pins libc 0.2.191,
# which knows QNX 8 as target_os = "qnx".
# Default features: the regex crate's engine. The optional PCRE2 engine
# (-P, feature "pcre2") is not built.
VERSION=16.0.0; GIT=https://github.com/BurntSushi/ripgrep.git; REF=16.0.0
DEPS="rust"
BUILDSYS=custom
source "$WS/scripts/lib/rust.sh"
# Crates that need a QNX change (crate-patches/<crate>-<version>-*.patch):
# the released crate is fetched at the checksum Cargo.lock pins, patched, and
# cargo is pointed at it with [patch.crates-io], as for zenoh-c.
# memmap2: QNX has posix_madvise(), not madvise() (the QNX port of ripgrep,
# github.com/qnx-ports/ripgrep qnx-15.2.0, replaces the same crate; its
# memmap2 fork has qnx-v0.9.12_p0, the version ripgrep 16 pins).
RG_CRATE_PATCHES="memmap2|0.9.12|6b0ca1155a9ecc25aa12e8313a119f32edf0255fea2f44839c4ac0a12b2ac157"
do_patch() {
  local e name ver sum c d p
  printf '\n[patch.crates-io]\n' >> "$SRCROOT/Cargo.toml"
  for e in $RG_CRATE_PATCHES; do
    IFS='|' read -r name ver sum <<<"$e"
    c="$WS/dist/$name-$ver.crate"; d="$SRCROOT/qnx-crates/$name-$ver"
    [ -f "$c" ] || curl -fsSL -o "$c" "https://static.crates.io/crates/$name/$name-$ver.crate" || return 1
    echo "$sum  $c" | sha256sum -c --status || { echo "checksum mismatch: $c"; rm -f "$c"; return 1; }
    mkdir -p "$d" && tar xzf "$c" -C "$d" --strip-components=1 || return 1
    for p in "$RECIPE_DIR/ripgrep/crate-patches/$name-$ver"-*.patch; do
      echo "-- crate patch $(basename "$p")"; patch -p1 -d "$d" < "$p" || return 1
    done
    echo "${name}-${ver//./-} = { package = \"$name\", path = \"$d\" }" >> "$SRCROOT/Cargo.toml"
  done
  # crates that know QNX 8 only as target_os "nto" (scripts/lib/rust.sh)
  qnx_rust_widen_nto "$SRCROOT"
}
do_configure() { :; }
# The release profile without debug information and stripped (upstream's
# profile keeps line tables, "debug = 1"). The panic messages of the crates
# name their source files: the cargo home and this workspace are mapped to
# fixed names so that the program does not carry the build machine's paths.
do_build() {
  local t T ch
  t=$(qnx_rust_triple); T=$(echo "$t" | tr 'a-z-' 'A-Z_'); ch=${CARGO_HOME:-$HOME/.cargo}
  cd "$S" && qnx_rust_env env \
    "CARGO_TARGET_${T}_RUSTFLAGS=-C link-arg=-V$QCC_TARGET --remap-path-prefix=$ch=/cargo --remap-path-prefix=$WS=/oss" \
    CARGO_PROFILE_RELEASE_DEBUG=0 CARGO_PROFILE_RELEASE_STRIP=symbols \
    cargo build --release --target "$t" --target-dir "$B/target"
}
# The program and its documents. The manual page and the shell completion
# files are printed by the program itself ("rg --generate man",
# "--generate complete-bash|complete-zsh|complete-fish"), which a cross
# build cannot run, so none are installed.
do_install() {
  install -Dm755 "$B/target/$(qnx_rust_triple)/release/rg" "$STAGE$PREFIX/bin/rg"
  install -d "$STAGE$PREFIX/share/doc/ripgrep"
  install -m644 "$S/README.md" "$S/GUIDE.md" "$S/FAQ.md" "$S/CHANGELOG.md" \
    "$S/COPYING" "$S/LICENSE-MIT" "$S/UNLICENSE" "$STAGE$PREFIX/share/doc/ripgrep/"
}
