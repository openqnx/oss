# GNU grep. Version as in the QNX Everywhere 8.0.4r1 image.
VERSION=3.12
TARBALL=https://ftp.gnu.org/gnu/grep/grep-3.12.tar.xz
SHA256=2649b27c0e90e632eadcd757be06c6e9a4f48d941de51e7c0f83ff76408a07b9
# Also linked at run time (found by scripts/gen-dependency-index): libiconv
DEPS="pcre2 libiconv"
BUILDSYS=autotools
CONF_ARGS_EXTRA=( --disable-nls )
# In QNX the "C" locale is UTF-8 too (MB_CUR_MAX 6). configure guesses, when
# cross-compiling, that mbrtowc() needs the replacement that takes each byte of
# the C locale as a character; with it a regular expression with a character
# outside ASCII matched nothing.
CONF_ENV=( gl_cv_func_mbrtowc_C_locale_sans_EILSEQ=yes gl_cv_func_mbrtoc32_C_locale_sans_EILSEQ=yes )

# egrep and fgrep are #!/bin/bash wrappers (configure's SHELL); a QNX target
# has no /bin/bash, and they shadow the base system's egrep/fgrep in PATH.
# They are POSIX sh scripts: run them with /bin/sh (hazard 105).
do_install() {
  make -C "$B" DESTDIR="$STAGE" install
  sed -i '1s|^#!.*|#!/bin/sh|' "$STAGE$PREFIX/bin/egrep" "$STAGE$PREFIX/bin/fgrep"
}
