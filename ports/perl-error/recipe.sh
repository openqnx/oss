# Error.pm (try/catch exception objects for Perl; used by git's Perl
# scripts). Pure Perl, so the module files are installed as released into the
# target perl's library. Version as in the QNX Everywhere 8.0.4r1 image.
VERSION=0.17032
TARBALL=https://cpan.metacpan.org/authors/id/S/SH/SHLOMIF/Error-0.17032.tar.gz
SHA256=66674dccea5d1eb58366112ccef2bcc2437b0210615968215c6f4de64c6b5871
DEPS="perl"
BUILDSYS=custom
do_build() { :; }
# Into Perl's site library, site_perl/<perl version>: the versionless
# site_perl directory is not in @INC (the perl port has no inc_version_list),
# and `perl -MError` did not find the module there.
do_install() {
  local pv; pv=$(sed -n 's/^VERSION=\([^;]*\).*/\1/p' "$WS/ports/perl/recipe.sh")
  local d="$STAGE$PREFIX/lib/perl5/site_perl/$pv"
  install -d "$d/Error" && install -m644 "$S/lib/Error.pm" "$d/" && cp -a "$S/lib/Error/." "$d/Error/"
}
