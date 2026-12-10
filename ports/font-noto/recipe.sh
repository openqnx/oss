# Noto fonts for the scripts of the world other than Latin, Greek, Cyrillic
# and CJK: Arabic, Hebrew, Devanagari and the other Indic scripts, Thai, Lao,
# Khmer, Myanmar, Ethiopic, Armenian, Georgian, the historic scripts, and the
# symbol, math and music fonts -- 201 families from the Noto project's monthly
# release (the collection distributions package as "noto fonts"). Font files
# only. Ported by request (oss.qnx.com has font-noto).
#
# What is installed, and why not everything: the release holds each family
# five times over (hinted and unhinted TrueType, OpenType/CFF, variable, and
# the "full" builds with Latin merged in), 2.1 GB in all; the hinted static
# TrueType files alone are 2171 files, 459 MB. Installed here are the hinted
# TrueType Regular and Bold of every family (Regular alone where a family has
# no Bold): 312 files, 46.5 MB -- every script is covered, in the two weights
# user interfaces and documents ask for. The other weights and widths (Thin
# to Black, the Condensed series) are left out.
# Not installed because other components have them, with all their weights:
# Noto Sans, Noto Serif and Noto Sans Mono (font-noto-sans, font-noto-serif,
# font-noto-sans-mono); the CJK and emoji fonts are separate upstream projects
# (font-noto-sans-cjk, font-noto-serif-cjk, font-noto-emoji). NotoSansTest
# and NotoSerifTest are upstream's test fonts.
VERSION=2026.12.01
TARBALL=https://github.com/notofonts/notofonts.github.io/archive/refs/tags/noto-monthly-release-2026.12.01.tar.gz
SHA256=d3b489b0caf5d94c3321946c927ad116275a64a018a82809491f23a2b4c5c43f
FETCH_NAME=noto-monthly-release-2026.12.01.tar.gz
DEPS=""
BUILDSYS=custom
# The archive is 1.1 GB (2.1 GB unpacked): only the files that are installed,
# and the fonts' license, are unpacked.
do_fetch() {
  local a="$WS/dist/$FETCH_NAME"
  mkdir -p "$WS/dist" "$SRCROOT"
  [ -f "$a" ] || curl -fsSL --retry 3 -o "$a" "$TARBALL" || { rm -f "$a"; return 1; }
  echo "$SHA256  $a" | sha256sum -c --status || { echo "checksum mismatch: $a"; rm -f "$a"; return 1; }
  tar xzf "$a" -C "$SRCROOT" --strip-components=1 --wildcards \
    '*/fonts/LICENSE' '*/fonts/*/hinted/ttf/*-Regular.ttf' '*/fonts/*/hinted/ttf/*-Bold.ttf'
}
do_build() { :; }
# Flat into share/fonts/font-noto, as the other font components; the file
# names carry the family (NotoSansThai-Bold.ttf).
do_install() {
  local d="$STAGE$PREFIX/share/fonts/font-noto" n; mkdir -p "$d"
  find "$S/fonts" -type f -path '*/hinted/ttf/*' \( -name '*-Regular.ttf' -o -name '*-Bold.ttf' \) \
    ! -path '*/NotoSans/*' ! -path '*/NotoSerif/*' ! -path '*/NotoSansMono/*' \
    ! -path '*/NotoSansTest/*' ! -path '*/NotoSerifTest/*' \
    -exec install -m644 {} "$d/" \;
  # a release that lost its hinted builds, or changed its layout, must not
  # produce a near-empty package
  n=$(ls "$d" | wc -l); echo "font-noto: $n font files"
  [ "$n" -ge 300 ]
}
