# aspell-en: the English dictionaries for GNU Aspell, from SCOWL (Kevin
# Atkinson's word lists, release 2026.02.25) -- en_US, en_GB (-ise and -ize),
# en_CA, en_AU, with their variant and accent sub-dictionaries, the affix and
# phonetic (soundslike) data. Without a dictionary aspell, and Enchant's
# aspell provider on top of it, know no language at all: this is what makes
# spell checking work in gspell (Mousepad) and every Enchant user.
VERSION=2026.02.25
TARBALL=https://github.com/en-wl/wordlist/releases/download/rel-2026.02.25/aspell6-en-2026.02.25-0.tar.bz2
SHA256=77a5cb437c45d1115f3b593802c20651d8c93803ed1073278dc1a1240016f10d
# aspell: the program and library that read these files (lib/aspell-0.60).
DEPS="aspell"
RUNTIME_DEPS="aspell"
BUILDSYS=custom
# The word lists ship compressed (.cwl, prezip) and Aspell reads compiled
# dictionaries (.rws), which only the aspell program makes ("aspell create
# master"). That program must run on the build machine, so a native aspell of
# the same release as the aspell component (0.60.8.1, pinned checksum) is
# built first, without NLS, curses or shared libraries, into the source tree.
# The compiled form depends on byte order and on the hash function (64-bit,
# aspell's default, as in the aspell component): both QNX targets are 64-bit
# little-endian like the build machine, so the same .rws files serve both; the
# on-target test checks words through the QNX aspell against them.
_NATIVE_ASPELL="https://ftp.gnu.org/gnu/aspell/aspell-0.60.8.1.tar.gz aspell-0.60.8.1.tar.gz d6da12b34d42d457fa604e435ad484a74b2effcd120ff40acd6bb3fb2887d21b"
do_patch() {
  local n="$SRCROOT/qnx-native" url f sum
  read -r url f sum <<<"$_NATIVE_ASPELL"
  mkdir -p "$n" "$WS/dist" || return 1
  [ -f "$WS/dist/$f" ] || curl -fsSL --retry 3 -o "$WS/dist/$f" "$url" ||
    curl -fsSL --retry 3 -o "$WS/dist/$f" "https://ftpmirror.gnu.org/gnu/aspell/$f" || return 1
  echo "$sum  $WS/dist/$f" | sha256sum -c --status || { echo "checksum mismatch: $f"; rm -f "$WS/dist/$f"; return 1; }
  mkdir -p "$n/src" && tar xzf "$WS/dist/$f" -C "$n/src" --strip-components=1 || return 1
  # Plain host compilers and no cross pkg-config: nothing of the QNX
  # environment may leak into the native build.
  ( cd "$n/src" && env -u CC -u CXX -u CPP -u CFLAGS -u CXXFLAGS -u CPPFLAGS -u LDFLAGS \
      -u PKG_CONFIG -u PKG_CONFIG_LIBDIR -u PKG_CONFIG_SYSROOT_DIR CC=gcc CXX=g++ \
      ./configure --prefix="$n/inst" --disable-shared --enable-static --disable-nls \
      --enable-curses=no --enable-compile-in-filters &&
    env -u CC -u CXX -u CFLAGS -u CXXFLAGS -u CPPFLAGS -u LDFLAGS make -j"$(nproc)" &&
    make install ) || return 1
  "$n/inst/bin/aspell" --version
}
# The dictionary's own configure asks the aspell it is given where dictionaries
# go; the native one would answer with its build prefix, so the target's
# directories (the aspell component's dict-dir and data-dir, both
# $PREFIX/lib/aspell-0.60) are passed to make instead.
do_build() {
  rm -rf "$B" && mkdir -p "$B" && cp -a "$S/." "$B/" && rm -rf "$B/qnx-native" || return 1
  local n="$SRCROOT/qnx-native/inst/bin"
  # --local-data-dir: the language data (en.dat, en_affix.dat, en_phonet.dat)
  # is read from the dictionary tree itself, never from the native aspell's.
  ( cd "$B" && ./configure --vars ASPELL="$n/aspell" PREZIP="$n/prezip-bin" ASPELL_FLAGS="--local-data-dir=$B" &&
    make -j"$(nproc)" )
}
do_install() {
  make -C "$B" install DESTDIR="$STAGE" dictdir="$PREFIX/lib/aspell-0.60" datadir="$PREFIX/lib/aspell-0.60" &&
  install -Dm644 "$S/Copyright" "$STAGE$PREFIX/share/doc/aspell-en/Copyright" &&
  install -Dm644 "$S/README" "$STAGE$PREFIX/share/doc/aspell-en/README"
}
