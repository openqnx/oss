# perl-role-tiny: Role::Tiny, minimal role composition for Perl classes.
# Pure Perl: lib/ as released into the target perl's site library
# (scripts/lib/perl-module.sh).
VERSION=2.002005
TARBALL=https://cpan.metacpan.org/authors/id/H/HA/HAARG/Role-Tiny-2.002005.tar.gz
SHA256=4618ec524618c104dc28a8cc86af129a00cad282aea7f4c75060ba05d4c8f4d7
DEPS="perl"
RUNTIME_DEPS="perl"
BUILDSYS=custom
source "$WS/scripts/lib/perl-module.sh"
do_configure() { :; }
do_build() { :; }
do_install() { qnx_perl_pure_install; }
