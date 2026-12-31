# Steps shared by the recipes of command-line programs written in Rust: the
# crates patched for QNX, the cross build and the license notices of the
# crates linked into the program. Sourced by recipe.sh, which sets
#   CRATE_PATCHES  "<crate>|<version>|<sha256 in Cargo.lock>" lines, one for
#                  each crates/<crate>-<version>-*.patch in crate-patches/
#   CARGO_SELECT   (array) the package and feature options of cargo build
#   CRATE_PIN      "<crate>|<version>" lines: crates moved to that release in
#                  Cargo.lock (cargo update --precise)
source "$WS/scripts/lib/rust.sh"
_cargo_sel() { [ -n "${CARGO_SELECT+x}" ] && printf '%s\n' "${CARGO_SELECT[@]}"; }

cargo_cli_patch() {
  local e name ver sum c d p
  # Pinned releases first: the [patch] section below would otherwise be
  # resolved into the lock as well.
  for e in ${CRATE_PIN:-}; do
    IFS='|' read -r name ver <<<"$e"
    ( cd "$SRCROOT" && qnx_rust_env cargo update -q -p "$name" --precise "$ver" ) || return 1
  done
  qnx_rust_widen_nto_tree "$SRCROOT/src"
  grep -qx '\[patch.crates-io\]' "$SRCROOT/Cargo.toml" || printf '\n[patch.crates-io]\n' >> "$SRCROOT/Cargo.toml"
  mkdir -p "$WS/dist"
  for e in ${CRATE_PATCHES:-}; do
    IFS='|' read -r name ver sum <<<"$e"
    c="$WS/dist/$name-$ver.crate"; d="$SRCROOT/qnx-crates/$name-$ver"
    [ -f "$c" ] || curl -fsSL --retry 3 -o "$c" "https://static.crates.io/crates/$name/$name-$ver.crate" || { rm -f "$c"; return 1; }
    echo "$sum  $c" | sha256sum -c --status || { echo "checksum mismatch: $c"; rm -f "$c"; return 1; }
    mkdir -p "$d" && tar xzf "$c" -C "$d" --strip-components=1 || return 1
    for p in "$RECIPE_DIR/$NAME/crate-patches/$name-$ver"-*.patch; do
      echo "-- crate patch $(basename "$p")"; patch -p1 -d "$d" < "$p" || return 1
    done
    echo "${name}-${ver//./-} = { package = \"$name\", path = \"$d\" }" >> "$SRCROOT/Cargo.toml"
  done
  # crates that know QNX 8 only as target_os "nto"; fetches every crate of the lock
  qnx_rust_widen_nto "$SRCROOT" || return 1
  # The lock with the patched crates, and everything it names in the cargo home:
  # the build itself runs offline.
  ( cd "$SRCROOT" && qnx_rust_env cargo fetch -q )
}

# Stripped, without debug information. The panic messages of the crates name
# their source files: the cargo home and this workspace are mapped to fixed
# names so that the program does not carry the build machine's paths.
cargo_cli_build() {
  local t T ch
  t=$(qnx_rust_triple); T=$(echo "$t" | tr 'a-z-' 'A-Z_'); ch=${CARGO_HOME:-$HOME/.cargo}
  cd "$S" && qnx_rust_env env \
    "CARGO_TARGET_${T}_RUSTFLAGS=-C link-arg=-V$QCC_TARGET --remap-path-prefix=$ch=/cargo --remap-path-prefix=$WS=/oss" \
    CARGO_PROFILE_RELEASE_DEBUG=0 CARGO_PROFILE_RELEASE_STRIP=symbols \
    cargo build --offline --keep-going --release --target "$t" --target-dir "$B/target" "${CARGO_SELECT[@]}"
}
# The same program for the build machine, to print the files that the target's
# program would print about itself (shell completions, manual page).
cargo_cli_host() {
  cd "$S" && qnx_rust_env cargo build --offline --target-dir "$B/host" "${CARGO_SELECT[@]}"
}
cargo_cli_bin() { echo "$B/target/$(qnx_rust_triple)/release/$1"; }

# THIRD-PARTY-LICENSES: the notices of every crate compiled into the program
# (the normal dependencies for the target with the selected features) and of
# the Rust standard library, from the sources that were built.
cargo_cli_licenses() {
  local ch=${CARGO_HOME:-$HOME/.cargo} sel; mapfile -t sel < <(_cargo_sel)
  # cargo tree has no --bin/--bins option
  local a=() skip=0 x; for x in "${sel[@]}"; do
    [ $skip = 1 ] && { skip=0; continue; }
    case "$x" in --bin) skip=1 ;; --bins|--bin=*) ;; ?*) a+=("$x") ;; esac; done
  ( cd "$S" && qnx_rust_env cargo tree --offline --target "$(qnx_rust_triple)" -e normal --prefix none --no-dedupe \
      -f '{p}	{l}' "${a[@]}" ) > "$B/crates.txt" || return 1
  python3 "$RECIPE_DIR/$NAME/files/notices.py" cargo "$NAME" "$B/crates.txt" "$ch" "$SRCROOT" "$WS/hosttools/rust" \
    > "$STAGE$PREFIX/share/doc/$NAME/THIRD-PARTY-LICENSES"
}
