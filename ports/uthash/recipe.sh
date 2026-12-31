# uthash: hash tables for C structures as macros in a header, with its
# companions utarray, utlist, utringbuffer, utstack and utstring. Headers only:
# there is nothing to compile and no library to link.
VERSION=2.4.0; GIT=https://github.com/troydhanson/uthash.git; REF=v2.4.0
BUILDSYS=custom
do_configure() { :; }
do_build() { :; }
do_install() {
  mkdir -p "$STAGE$PREFIX/include" "$STAGE$PREFIX/share/doc/uthash" "$STAGE$PREFIX/share/licenses/uthash" || return 1
  cp "$S"/src/*.h "$STAGE$PREFIX/include/" || return 1
  cp "$S"/doc/*.txt "$STAGE$PREFIX/share/doc/uthash/" || return 1
  # BSD-1-Clause: the notice goes with the package (each header has it too).
  cp "$S/LICENSE" "$STAGE$PREFIX/share/licenses/uthash/LICENSE"
}
