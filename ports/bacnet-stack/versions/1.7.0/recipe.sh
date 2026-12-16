# bacnet-stack: BACnet protocol stack (building automation) -- library and command line tools (bacrd, bacwp, bacwi, server ...). Ported by request; see ports/bacnet-stack/README.md.
VERSION=1.7.0; GIT=https://github.com/bacnet-stack/bacnet-stack.git; REF=bacnet-stack-1.7.0
DEPS=""
BUILDSYS=cmake
# BACnet/IP and BACnet/IPv6 datalinks (the defaults) through the BSD port of
# the stack (patch 0001); MS/TP (serial), ARCNET and raw Ethernet stay off as
# upstream's default. Secure Connect (BSC) would need libwebsockets: off.
CMAKE_ARGS_EXTRA=( -DBUILD_TESTING=OFF -DBUILD_SHARED_LIBS=ON -DBACDL_BSC=OFF )
