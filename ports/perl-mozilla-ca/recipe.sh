# perl-mozilla-ca: Mozilla::CA, Mozilla's CA certificate bundle for Perl
# (LWP and IO::Socket::SSL verify HTTPS servers with it). Pure Perl and a
# PEM file: installed into Perl's site library.
VERSION=20261204
TARBALL=https://cpan.metacpan.org/authors/id/L/LW/LWP/Mozilla-CA-20261204.tar.gz
SHA256=f945bd61c5188c36587981d89884f3c4d0e77f5eba759372da405eae71755966
DEPS="perl"
RUNTIME_DEPS="perl"
BUILDSYS=custom
source "$WS/scripts/lib/fonts.sh"
do_fetch() { qnx_data_fetch; }
do_configure() { :; }
do_build() { :; }
do_install() {
  local pv; pv=$(sed -n 's/^VERSION=\([^;]*\).*/\1/p' "$WS/ports/perl/recipe.sh")
  local d="$STAGE$PREFIX/lib/perl5/site_perl/$pv"; mkdir -p "$d"
  cp -a "$S"/*/lib/Mozilla "$d/"
}
