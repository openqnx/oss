# libserialport (sigrok): a small C library for serial ports -- list the
# ports, open one, set baud rate, frame and flow control, blocking and
# non-blocking reads and writes with timeouts, modem lines, break, and
# waiting for events on several ports. The base of the sigrok tools and of
# many programs that talk to instruments and boards.
# On QNX the ports are /dev/ser<N> and /dev/serusb<N> (patch 0002); the
# termios differences are in patch 0001. The release ships no configure:
# qnxbuild generates it (autogen.sh).
# Note: the 0.1.2 release's libserialport.h still carries the 0.1.1 version
# macros, so sp_get_package_version_string() answers "0.1.1"; pkg-config
# reports 0.1.2.
VERSION=0.1.2; GIT=https://github.com/sigrokproject/libserialport.git; REF=libserialport-0.1.2
BUILDSYS=autotools
