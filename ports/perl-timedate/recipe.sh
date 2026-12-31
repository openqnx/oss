# perl-timedate: TimeDate, Date::Parse, Date::Format and Time::Zone: date and time parsing and formatting.
# Pure Perl: lib/ as released into the target perl's site library
# (scripts/lib/perl-module.sh).
VERSION=2.40
TARBALL=https://cpan.metacpan.org/authors/id/A/AT/ATOOMIC/TimeDate-2.40.tar.gz
SHA256=c896ea5f201836334cb426eb1dcc15c3285829f921add6c76795b8b8405eab1f
DEPS="perl"
RUNTIME_DEPS="perl"
BUILDSYS=custom
source "$WS/scripts/lib/perl-module.sh"
do_configure() { :; }
do_build() { :; }
do_install() { qnx_perl_pure_install; }
