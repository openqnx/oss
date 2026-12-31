# fping: sends ICMP echo requests to many hosts at once and reports which
# answer; for scripts (exit status, "-a" alive, "-u" unreachable, "-g" address
# ranges, "-J" JSON) and for loss and round-trip statistics ("-c").
# IPv4 and IPv6. ICMP needs a raw socket: run it as root, as ping.
VERSION=5.6
TARBALL=https://fping.org/dist/fping-5.6.tar.gz
SHA256=fb5a15e1ad5ce8f287383d985ba18818c83d2460c7a5df4f65b2362300035d93
DEPS=""
BUILDSYS=autotools
CONF_ARGS_EXTRA=( --enable-ipv4 --enable-ipv6 )
