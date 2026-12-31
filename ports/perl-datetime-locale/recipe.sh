# perl-datetime-locale: DateTime::Locale, localization data (CLDR) for DateTime.
# Pure Perl: lib/ as released into the target perl's site library
# (scripts/lib/perl-module.sh). The locale data files (share/*.pl) go to
# auto/share/dist/DateTime-Locale next to the modules, where File::ShareDir
# (run time) finds them -- the place "make install" of the distribution uses.
VERSION=1.47
TARBALL=https://cpan.metacpan.org/authors/id/D/DR/DROLSKY/DateTime-Locale-1.47.tar.gz
SHA256=c0b25e1cdb2825d4469b96c7bbd1d7f20c5fc5fc5ae7f5e2bf6e69e08bfb9ecd
DEPS="perl"
RUNTIME_DEPS="perl perl-dist-checkconflicts perl-file-sharedir perl-namespace-autoclean perl-params-validationcompiler perl-specio"
BUILDSYS=custom
source "$WS/scripts/lib/perl-module.sh"
do_configure() { :; }
do_build() { :; }
do_install() {
  qnx_perl_pure_install || return 1
  local d="$STAGE$(qnx_perl_cfg installsitelib)/auto/share/dist/DateTime-Locale"
  mkdir -p "$d" && (cd "$S/share" && find . -type f -print0 | \
    while IFS= read -r -d '' f; do install -Dm644 "$f" "$d/$f" || exit 1; done)
}
