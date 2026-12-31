# perl-datetime: DateTime, a date and time object for Perl (XS).
# The XS part (calendar arithmetic, leap seconds) is cross-built with the
# target perl's settings (scripts/lib/perl-module.sh); DateTime.pm falls back
# to its pure Perl code only when the XS object cannot be loaded.
# Makefile.PL's conflict check (Dist::CheckConflicts on the build machine) is
# advisory: without that module it prints a note and goes on.
VERSION=1.70
TARBALL=https://cpan.metacpan.org/authors/id/D/DR/DROLSKY/DateTime-1.70.tar.gz
SHA256=b80c0bcabd6b6b7187781f07bcdcfa5b43e14458784285e4878ba85eb01d5845
DEPS="perl"
RUNTIME_DEPS="perl perl-datetime-locale perl-datetime-timezone perl-dist-checkconflicts perl-namespace-autoclean perl-params-validationcompiler perl-specio perl-try-tiny"
BUILDSYS=custom
source "$WS/scripts/lib/perl-module.sh"
do_configure() { qnx_perl_xs_configure; }
do_build() { qnx_perl_xs_make; }
do_install() { qnx_perl_xs_install; }
