# Open1722 (COVESA): packs and unpacks IEEE 1722 (AVTP) packets -- audio and
# video streams (AAF, CVF, RVF, CRF) and the ACF formats that carry CAN, CAN XL,
# LIN, FlexRay, MOST, GPIO, I2C and sensor data over automotive Ethernet.
# The library handles packet buffers only and opens no socket; upstream's CMake
# builds it on QNX as it is.
# Not built: the example talkers and listeners. They send through Linux
# AF_PACKET sockets, timerfd and SocketCAN, none of which QNX has. On QNX a
# program sends the packets through BPF (/dev/bpf, EtherType 0x22F0), or as
# IEEE 1722 over UDP with ordinary sockets.
# libopen1722custom, which upstream installs too, is the same code.
VERSION=0.9.8; GIT=https://github.com/COVESA/Open1722.git; REF=v0.9.8
BUILDSYS=cmake
CMAKE_ARGS_EXTRA=( -DBUILD_TESTING=OFF -DCCACHE_BIN=CCACHE_BIN-NOTFOUND )
