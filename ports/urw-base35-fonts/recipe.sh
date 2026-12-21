# URW++ base 35 fonts: the 35 standard PostScript fonts (metric-compatible
# with Times, Helvetica, Helvetica Narrow, Courier, Palatino, New Century
# Schoolbook, Bookman, Avant Garde, Zapf Chancery, Symbol, Zapf Dingbats) as
# OpenType files for every program, with the fontconfig rules that map the
# PostScript family names (and the generic sans/serif/monospace fallbacks)
# onto them. Ghostscript carries its own Type 1 copies of the same fonts
# inside its binary; this component is for the rest of the desktop and for
# documents (PDF/PostScript printed or viewed through cairo/poppler) that
# name the standard fonts without embedding them.
VERSION=20200910
TARBALL=https://github.com/ArtifexSoftware/urw-base35-fonts/archive/refs/tags/20200910.tar.gz
FETCH_NAME=urw-base35-fonts-20200910.tar.gz
SHA256=e0d9b7f11885fdfdc4987f06b2aa0565ad2a4af52b22e5ebf79e1a98abd0ae2f
BUILDSYS=custom
source "$WS/scripts/lib/fonts.sh"
do_fetch() { qnx_data_fetch; }
do_build() { :; }
# The OpenType files (the archive also has the same fonts as .t1/.afm, which
# only the X core font system wants) to share/fonts/urw-base35; the
# fontconfig rules to share/fontconfig/conf.avail, enabled through links in
# etc/fonts/conf.d at priority 61 as Fedora and Debian do (after the
# 60-latin defaults, before the 65 fonts-persian/69 unifont/80 local rules).
do_install() {
  FONT_FILTER='*/fonts/*.otf' qnx_fonts_install urw-base35 || return 1
  local a="$STAGE$PREFIX/share/fontconfig/conf.avail" d="$STAGE$PREFIX/etc/fonts/conf.d" f
  mkdir -p "$a" "$d"
  for f in "$S"/urw-base35-fonts-*/fontconfig/*.conf; do
    install -m644 "$f" "$a/61-$(basename "$f")"
    ln -sf "../../../share/fontconfig/conf.avail/61-$(basename "$f")" "$d/61-$(basename "$f")"
  done
}
