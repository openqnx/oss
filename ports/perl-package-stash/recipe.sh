# perl-package-stash: Package::Stash, routines for manipulating symbol tables (stashes).
# Pure Perl: lib/ as released into the target perl's site library
# (scripts/lib/perl-module.sh).
# The pure Perl implementation (Package::Stash::PP) is used; Package::Stash::XS
# is a separate distribution.
VERSION=0.40
TARBALL=https://cpan.metacpan.org/authors/id/E/ET/ETHER/Package-Stash-0.40.tar.gz
SHA256=5a9722c6d9cb29ee133e5f7b08a5362762a0b5633ff5170642a5b0686e95e066
DEPS="perl"
RUNTIME_DEPS="perl perl-dist-checkconflicts perl-module-implementation"
BUILDSYS=custom
source "$WS/scripts/lib/perl-module.sh"
do_configure() { :; }
do_build() { :; }
do_install() { qnx_perl_pure_install bin/package-stash-conflicts; }
