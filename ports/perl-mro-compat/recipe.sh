# perl-mro-compat: MRO::Compat, the mro::* interface on every Perl version.
# Pure Perl: lib/ as released into the target perl's site library
# (scripts/lib/perl-module.sh).
VERSION=0.15
TARBALL=https://cpan.metacpan.org/authors/id/H/HA/HAARG/MRO-Compat-0.15.tar.gz
SHA256=0d4535f88e43babd84ab604866215fc4d04398bd4db7b21852d4a31b1c15ef61
DEPS="perl"
RUNTIME_DEPS="perl"
BUILDSYS=custom
source "$WS/scripts/lib/perl-module.sh"
do_configure() { :; }
do_build() { :; }
do_install() { qnx_perl_pure_install; }
