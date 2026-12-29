# ldns: NLnet Labs' DNS library (libldns: build, parse and print DNS packets,
# resource records and zones; DNSSEC signing and validation; DANE), with drill
# -- a dig-like query tool that can trace and validate a DNSSEC chain of
# trust -- and the ldns-* tools (ldns-keygen, ldns-signzone, ldns-verify-zone,
# ldns-read-zone, ldns-key2ds, ldns-dane, ldns-testns, ldns-update, ...).
VERSION=1.9.2
TARBALL=https://nlnetlabs.nl/downloads/ldns/ldns-1.9.2.tar.gz
SHA256=b524fa21994b6e834200ceb8c27f1b84bda5982fe35706f058196c079db94d5d
# openssl: all DNSSEC and DANE cryptography. libpcap: ldns-dpa (statistics
# over the DNS packets of a capture file); the port's libpcap is found before
# the older static one in the SDP.
DEPS="openssl libpcap"
# Read at run time when asked for: the root trust anchor (drill -S/-T/-D,
# ldns-verify-zone) and the CA bundle (ldns-dane).
RUNTIME_DEPS="dnssec-root ca-certificates"
BUILDSYS=autotools
# --with-drill --with-examples: the tools are separate build targets that
# upstream leaves off by default.
# --disable-gost: GOST signatures (algorithm 12) need the OpenSSL gost engine;
# this workspace's OpenSSL has no engines, and in a cross build configure
# cannot run its "does GOST work" program.
# --disable-rpath: no -R/-rpath with the staging directory in the binaries.
# The Python and Perl bindings are not built.
# drill -S/-T/-D and ldns-dane read the DNSSEC root trust anchor: the default
# is the file the dnssec-root component installs (drill -k names another).
# ldns-dane's default CA bundle is the ca-certificates component's.
# configure probes the Sun compiler flag -xc99; qcc accepts it but reads it as
# "-x c99" (input language), and every later link test then fails -- which
# surfaces as "OpenSSL ... version 0.9.7 or higher is required".
CONF_ENV=( cv_prog_cc_flag_xc99=no )
CONF_ARGS_EXTRA=( --with-ssl="$STAGE$PREFIX" --with-drill --with-examples
                  --enable-shared --disable-static --disable-gost --disable-rpath
                  --without-pyldns --without-p5-dns-ldns
                  --with-trust-anchor="$PREFIX/share/dnssec-root/trusted-key.key"
                  --with-ca-file="$PREFIX/ssl/cert.pem" )
