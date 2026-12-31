# perl-specio: Specio, type constraints and coercions for Perl.
# Pure Perl: lib/ as released into the target perl's site library
# (scripts/lib/perl-module.sh).
# Test::Specio (part of this distribution) uses Test::Fatal, hence perl-test-fatal.
# The optional accelerators XString and Ref::Util are not needed: Specio
# checks for them at run time and uses its own Perl code without them.
VERSION=0.53
TARBALL=https://cpan.metacpan.org/authors/id/D/DR/DROLSKY/Specio-0.53.tar.gz
SHA256=0d0eecfb9e89bd0f5f710fac42e1200a882d513a862f98497eaef5927ac6c183
DEPS="perl"
RUNTIME_DEPS="perl perl-clone perl-devel-stacktrace perl-eval-closure perl-mro-compat perl-module-implementation perl-module-runtime perl-role-tiny perl-sub-quote perl-test-fatal perl-try-tiny"
BUILDSYS=custom
source "$WS/scripts/lib/perl-module.sh"
do_configure() { :; }
do_build() { :; }
do_install() { qnx_perl_pure_install; }
