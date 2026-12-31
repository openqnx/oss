# perl-class-singleton: Class::Singleton, base class for classes with a single instance.
# Pure Perl: lib/ as released into the target perl's site library
# (scripts/lib/perl-module.sh).
VERSION=1.6
TARBALL=https://cpan.metacpan.org/authors/id/S/SH/SHAY/Class-Singleton-1.6.tar.gz
SHA256=27ba13f0d9512929166bbd8c9ef95d90d630fc80f0c9a1b7458891055e9282a4
DEPS="perl"
RUNTIME_DEPS="perl"
BUILDSYS=custom
source "$WS/scripts/lib/perl-module.sh"
do_configure() { :; }
do_build() { :; }
do_install() { qnx_perl_pure_install; }
