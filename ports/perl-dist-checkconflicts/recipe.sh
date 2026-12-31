# perl-dist-checkconflicts: Dist::CheckConflicts, declares version conflicts for a distribution.
# Pure Perl: lib/ as released into the target perl's site library
# (scripts/lib/perl-module.sh).
VERSION=0.11
TARBALL=https://cpan.metacpan.org/authors/id/D/DO/DOY/Dist-CheckConflicts-0.11.tar.gz
SHA256=ea844b9686c94d666d9d444321d764490b2cde2f985c4165b4c2c77665caedc4
DEPS="perl"
RUNTIME_DEPS="perl perl-module-runtime"
BUILDSYS=custom
source "$WS/scripts/lib/perl-module.sh"
do_configure() { :; }
do_build() { :; }
do_install() { qnx_perl_pure_install; }
