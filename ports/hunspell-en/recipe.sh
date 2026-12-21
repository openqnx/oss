# hunspell-en: the English Hunspell dictionaries from SCOWL (release
# 2026.02.25, SCOWL size 60; en_US/en_CA/en_AU are the official Hunspell ones) --
# share/hunspell/en_US, en_GB (British, -ise spelling), en_GB-ize (Oxford
# -ize spelling), en_CA and en_AU, each an .aff and
# a .dic file. hunspell (1.7: $XDG_DATA_DIRS/hunspell, default
# /usr/local/share/hunspell) and nuspell find them by name: hunspell -d en_US.
# Plain data, the same on both architectures: nothing is compiled.
VERSION=2026.02.25
# Five release archives of SCOWL, each with its pinned checksum.
_REL=https://github.com/en-wl/wordlist/releases/download/rel-2026.02.25
_ZIPS=(
  "hunspell-en_US-2026.02.25.zip ac8e73310e951d88c52c2cf2ba54ceaca34f8486a81630ac8a75dc5f931179f9"
  "hunspell-en_GB-ise-2026.02.25.zip d6fbb91ae7824c52fb02f74d7bc2cd9092f130faec60f42326a59437fa7247a3"
  "hunspell-en_GB-ize-2026.02.25.zip c5bdd92fc1e21da7503939fe4139f36f28f01c18ac35e2fc90b526a1b7bfb099"
  "hunspell-en_CA-2026.02.25.zip 29fe0050408c35614f22bea84338b4256962c89f5ef25dac5038325bcb86f424"
  "hunspell-en_AU-2026.02.25.zip f85471593b9744f64298c02d07fb62d58926bf81fb5e4552e2bac645bfa401e0"
)
DEPS=""
# hunspell: the program that reads them (nuspell reads them as well).
RUNTIME_DEPS="hunspell"
BUILDSYS=custom
do_fetch() {
  local e f sum
  mkdir -p "$SRCROOT" "$WS/dist" || return 1
  for e in "${_ZIPS[@]}"; do
    read -r f sum <<<"$e"
    [ -f "$WS/dist/$f" ] || curl -fsSL --retry 3 -o "$WS/dist/$f" "$_REL/$f" || { rm -rf "$SRCROOT"; return 1; }
    echo "$sum  $WS/dist/$f" | sha256sum -c --status || { echo "checksum mismatch: $f"; rm -f "$WS/dist/$f"; rm -rf "$SRCROOT"; return 1; }
    # python3's zipfile: no unzip program needed on the build machine.
    python3 -I -m zipfile -e "$WS/dist/$f" "$SRCROOT/" || { rm -rf "$SRCROOT"; return 1; }
  done
}
do_build() { :; }
# en_GB-ise is installed as en_GB, the name programs ask for.
do_install() {
  local h="$STAGE$PREFIX/share/hunspell" d="$STAGE$PREFIX/share/doc/hunspell-en" l
  mkdir -p "$h" "$d" || return 1
  for l in en_US en_CA en_AU en_GB-ize; do
    install -m644 "$S/$l.aff" "$h/$l.aff" && install -m644 "$S/$l.dic" "$h/$l.dic" || return 1
  done
  install -m644 "$S/en_GB-ise.aff" "$h/en_GB.aff" && install -m644 "$S/en_GB-ise.dic" "$h/en_GB.dic" &&
  for f in "$S"/README_*.txt; do install -m644 "$f" "$d/"; done
}
