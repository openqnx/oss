# usrsctp: SCTP (Stream Control Transmission Protocol, RFC 9260) as a
# user-space library -- the FreeBSD kernel stack built to run in a process,
# over UDP encapsulation (RFC 6951), raw IP sockets, or with the packets
# handed to the application (AF_CONN), which is how WebRTC data channels
# carry SCTP inside DTLS. GStreamer's sctpenc/sctpdec and webrtcbin use it.
VERSION=0.9.5.0; GIT=https://github.com/sctplab/usrsctp.git; REF=0.9.5.0
BUILDSYS=meson
# The Meson build names the library libusrsctp.so.2 and writes usrsctp.pc
# from the real installation directories. IPv4 and IPv6 are on by default.
# sctp_debug: keeps the debug messages a program can ask for through the
# printf callback of usrsctp_init() (off unless the program turns them on).
# The example programs are not installed by upstream's build: not built.
# QNX support is patches/0001 (upstream's build files have no QNX entry).
MESON_ARGS_EXTRA=( -Dsctp_debug=true -Dsctp_build_programs=false )
