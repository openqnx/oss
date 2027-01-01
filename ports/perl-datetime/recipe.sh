# perl-datetime: DateTime, a date and time object for Perl (XS).
# The XS part (calendar arithmetic, leap seconds) is cross-built with the
# target perl's settings (scripts/lib/perl-module.sh); DateTime.pm falls back
# to its pure Perl code only when the XS object cannot be loaded.
# Makefile.PL's conflict check (Dist::CheckConflicts on the build machine) is
# advisory: without that module it prints a note and goes on.
VERSION=1.71
TARBALL=https://cpan.metacpan.org/authors/id/D/DR/DROLSKY/DateTime-1.71.tar.gz
SHA256=363bc730c4a561451858345191cf8b0d872df1c3725a7b9a8074395ec706d17b
DEPS="perl"
RUNTIME_DEPS="perl perl-datetime-locale perl-datetime-timezone perl-dist-checkconflicts perl-namespace-autoclean perl-params-validationcompiler perl-specio perl-try-tiny"
BUILDSYS=custom
source "$WS/scripts/lib/perl-module.sh"
do_configure() { qnx_perl_xs_configure; }
do_build() { qnx_perl_xs_make; }
do_install() { qnx_perl_xs_install; }
