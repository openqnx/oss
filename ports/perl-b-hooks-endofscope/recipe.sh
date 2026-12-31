# perl-b-hooks-endofscope: B::Hooks::EndOfScope, executes code after a scope finished compilation.
# Pure Perl: lib/ as released into the target perl's site library
# (scripts/lib/perl-module.sh).
# Of its two implementations the pure Perl one (B::Hooks::EndOfScope::PP) is
# used: the XS one needs Variable::Magic, which Module::Implementation finds
# missing and skips.
VERSION=0.28
TARBALL=https://cpan.metacpan.org/authors/id/E/ET/ETHER/B-Hooks-EndOfScope-0.28.tar.gz
SHA256=edac77a17fc36620c8324cc194ce1fad2f02e9fcbe72d08ad0b2c47f0c7fd8ef
DEPS="perl"
RUNTIME_DEPS="perl perl-module-implementation perl-sub-exporter-progressive"
BUILDSYS=custom
source "$WS/scripts/lib/perl-module.sh"
do_configure() { :; }
do_build() { :; }
do_install() { qnx_perl_pure_install; }
