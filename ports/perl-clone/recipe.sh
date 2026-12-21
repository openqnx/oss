# perl-clone: Clone, recursive deep copy of Perl data structures (XS).
VERSION=0.53
TARBALL=https://cpan.metacpan.org/authors/id/A/AT/ATOOMIC/Clone-0.53.tar.gz
SHA256=2ca900d6806fa5df15d3a90cfe4c3551378cc6789fb272d51a8e5d527c89ea26
DEPS="perl"
RUNTIME_DEPS="perl"
BUILDSYS=custom
source "$WS/scripts/lib/perl-module.sh"
do_configure() { qnx_perl_xs_configure; }
do_build() { qnx_perl_xs_make; }
do_install() { qnx_perl_xs_install; }
