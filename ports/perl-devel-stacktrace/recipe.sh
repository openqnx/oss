# perl-devel-stacktrace: Devel::StackTrace, an object representing a stack trace.
# Pure Perl: lib/ as released into the target perl's site library
# (scripts/lib/perl-module.sh).
VERSION=2.05
TARBALL=https://cpan.metacpan.org/authors/id/D/DR/DROLSKY/Devel-StackTrace-2.05.tar.gz
SHA256=63cb6196e986a7e578c4d28b3c780e7194835bfc78b68eeb8f00599d4444888c
DEPS="perl"
RUNTIME_DEPS="perl"
BUILDSYS=custom
source "$WS/scripts/lib/perl-module.sh"
do_configure() { :; }
do_build() { :; }
do_install() { qnx_perl_pure_install; }
