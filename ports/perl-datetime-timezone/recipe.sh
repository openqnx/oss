# perl-datetime-timezone: DateTime::TimeZone, time zone objects for DateTime, with the IANA time zone database compiled into Perl modules.
# Pure Perl: lib/ as released into the target perl's site library
# (scripts/lib/perl-module.sh).
# The local time zone is found by DateTime::TimeZone::Local::Unix (the fallback
# for an OS without a module of its own): the TZ variable when it holds an
# IANA name, /etc/localtime, /etc/timezone, ...; when none of these names a
# zone, pass time_zone explicitly or use "UTC"/"floating".
VERSION=2.73
TARBALL=https://cpan.metacpan.org/authors/id/D/DR/DROLSKY/DateTime-TimeZone-2.73.tar.gz
SHA256=1ff634dc8feab5e3f6628bffbece8fd58e9ac4d00bb50a3c0701e94603dc1599
DEPS="perl"
RUNTIME_DEPS="perl perl-class-singleton perl-module-runtime perl-namespace-autoclean perl-params-validationcompiler perl-specio perl-try-tiny"
BUILDSYS=custom
source "$WS/scripts/lib/perl-module.sh"
do_configure() { :; }
do_build() { :; }
do_install() { qnx_perl_pure_install; }
