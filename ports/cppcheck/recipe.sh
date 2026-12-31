# cppcheck: static analysis of C and C++ code. The command line program; the
# window (Qt) is not built. The add-ons (MISRA, ...) are Python programs and
# need the python3 package, the analysis itself does not.
VERSION=2.23.1; GIT=https://github.com/cppcheck-opensource/cppcheck.git; REF=2.23.1
DEPS="pcre2"
# FILESDIR: where the program looks for its library descriptions (cfg/) and
# add-ons. HAVE_RULES: --rule, with PCRE2. dmake, which regenerates upstream's
# plain makefile, is a program that would have to run on the build machine.
# Boost: only to speed containers up, and used unasked if it happens to be there.
CMAKE_ARGS_EXTRA=( -DBUILD_GUI=OFF -DBUILD_TESTS=OFF -DHAVE_RULES=ON -DDISABLE_DMAKE=ON -DUSE_BOOST=Off
                   -DFILESDIR="$PREFIX/share/cppcheck" )
# The manual page is DocBook. Not with upstream's "man" target: it wants the
# style sheet in another place than the build machine has it.
do_install() {
  DESTDIR="$STAGE" cmake --install "$B"
  local d="$STAGE$PREFIX/share/man/man1"; install -d "$d"
  xsltproc --nonet --stringparam man.output.quietly 1 -o "$d/" \
    /usr/share/xml/docbook/stylesheet/docbook-xsl/manpages/docbook.xsl "$S/man/cppcheck.1.xml"
}
