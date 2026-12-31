# perl-module-runtime: Module::Runtime, run-time module handling: module name checks, require_module, use_module.
# Pure Perl: lib/ as released into the target perl's site library
# (scripts/lib/perl-module.sh).
VERSION=0.018
TARBALL=https://cpan.metacpan.org/authors/id/H/HA/HAARG/Module-Runtime-0.018.tar.gz
SHA256=0bf77ef68e53721914ff554eada20973596310b4e2cf1401fc958601807de577
DEPS="perl"
RUNTIME_DEPS="perl"
BUILDSYS=custom
source "$WS/scripts/lib/perl-module.sh"
do_configure() { :; }
do_build() { :; }
do_install() { qnx_perl_pure_install; }
