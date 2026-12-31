# perl-sub-quote: Sub::Quote, Sub::Quote and Sub::Defer: efficient generation of subroutines via string eval.
# Pure Perl: lib/ as released into the target perl's site library
# (scripts/lib/perl-module.sh).
VERSION=2.006009
TARBALL=https://cpan.metacpan.org/authors/id/H/HA/HAARG/Sub-Quote-2.006009.tar.gz
SHA256=967282d54d2d51b198c67935594f93e4dea3e54d1e5bced158c94e29be868a4b
DEPS="perl"
RUNTIME_DEPS="perl"
BUILDSYS=custom
source "$WS/scripts/lib/perl-module.sh"
do_configure() { :; }
do_build() { :; }
do_install() { qnx_perl_pure_install; }
