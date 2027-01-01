# perl-module-build-tiny: Module::Build::Tiny, a tiny Build.PL based build tool for Perl modules.
# Pure Perl: lib/ as released into the target perl's site library
# (scripts/lib/perl-module.sh).
VERSION=0.054
TARBALL=https://cpan.metacpan.org/authors/id/L/LE/LEONT/Module-Build-Tiny-0.054.tar.gz
SHA256=17d5a1f1284a1bc5cb29ee168ce194249f682eae37aaad1a820821822d227775
DEPS="perl"
RUNTIME_DEPS="perl perl-extutils-config perl-extutils-helpers perl-extutils-installpaths perl-cpan-requirements-dynamic"
BUILDSYS=custom
source "$WS/scripts/lib/perl-module.sh"
do_configure() { :; }
do_build() { :; }
do_install() { qnx_perl_pure_install; }
