# perl-io-socket-ssl: IO::Socket::SSL, TLS sockets for Perl on top of Net::SSLeay (OpenSSL).
# Pure Perl: lib/ as released into the target perl's site library
# (scripts/lib/perl-module.sh).
VERSION=2.100
TARBALL=https://cpan.metacpan.org/authors/id/S/SU/SULLR/IO-Socket-SSL-2.100.tar.gz
SHA256=7393c161e1b0195b4a7512527f901f78796a057e5e62abefa9c551ba8eeb9273
DEPS="perl"
RUNTIME_DEPS="perl perl-net-ssleay perl-mozilla-ca"
BUILDSYS=custom
source "$WS/scripts/lib/perl-module.sh"
do_configure() { :; }
do_build() { :; }
do_install() { qnx_perl_pure_install; }
