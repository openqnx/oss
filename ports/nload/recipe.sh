# nload: incoming and outgoing traffic of the network interfaces as graphs in
# the terminal, with current, average, minimum, maximum and total values.
VERSION=0.7.4; GIT=https://github.com/rolandriegel/nload.git; REF=v0.7.4
DEPS="ncurses"
BUILDSYS=autotools
# The manual page is generated in the build directory, but installed from the
# source directory; gzip -n leaves the build time out of it.
do_patch() {
  cd "$SRCROOT" && \
  sed -i -e 's|\$(top_srcdir)/docs/\$(PACKAGE).1|$(top_builddir)/docs/$(PACKAGE).1|' \
         -e 's|gzip -f|gzip -nf|' docs/Makefile.am && autoreconf -fi
}
# AC_FUNC_MALLOC runs a program; a cross build cannot, and the "no" it then
# assumes replaces malloc() by an rpl_malloc() that nload does not have.
#
# The headers of the ncurses this links with are in include/ncursesw. Without
# that directory the SDP's own <curses.h> is found, whose structures are of
# another size.
CONF_ENV=( CPPFLAGS="-D_QNX_SOURCE -I$STAGE$PREFIX/include/ncursesw -I$STAGE$PREFIX/include -I$QNX_TARGET/usr/include" ac_cv_func_malloc_0_nonnull=yes )
