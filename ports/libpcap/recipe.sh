VERSION=1.11.1
TARBALL=https://www.tcpdump.org/release/libpcap-1.11.1.tar.gz
SHA256=7985b1d20ff82c1e384115038046e0b15034648c6f45c92e08601d4ee1b369ed
BUILDSYS=autotools
# QNX has no SocketCAN/netlink; the BPF-based capture path is the right one.
CONF_ARGS_EXTRA=( --enable-shared --with-pcap=bpf --disable-dbus
                  --disable-rdma --without-libnl )
