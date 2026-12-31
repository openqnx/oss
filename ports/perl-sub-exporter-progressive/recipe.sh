# perl-sub-exporter-progressive: Sub::Exporter::Progressive, exports with Exporter and loads Sub::Exporter only when its features are used.
# Pure Perl: lib/ as released into the target perl's site library
# (scripts/lib/perl-module.sh).
VERSION=0.001013
TARBALL=https://cpan.metacpan.org/authors/id/F/FR/FREW/Sub-Exporter-Progressive-0.001013.tar.gz
SHA256=d535b7954d64da1ac1305b1fadf98202769e3599376854b2ced90c382beac056
DEPS="perl"
RUNTIME_DEPS="perl"
BUILDSYS=custom
source "$WS/scripts/lib/perl-module.sh"
do_configure() { :; }
do_build() { :; }
do_install() { qnx_perl_pure_install; }
