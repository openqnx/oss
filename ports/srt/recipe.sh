# SRT (Secure Reliable Transport): low-latency live video transport over
# UDP with retransmission, AES encryption and connection bonding -- libsrt
# (C API), and the srt-live-transmit, srt-file-transmit and srt-tunnel
# programs. Used by broadcast contribution links and remote cameras;
# GStreamer's srtsrc/srtsink and FFmpeg's srt:// protocol are built on it.
VERSION=1.5.7; GIT=https://github.com/Haivision/srt.git; REF=v1.5.7
# openssl: AES-CTR/GCM payload encryption and the key wrap (libcrypto).
DEPS="openssl"
BUILDSYS=cmake
# Shared and static library, the programs, no unit tests or examples.
# ENABLE_CXX_DEPS=OFF: it copies the compiler's implicit C++ link libraries
# into srt.pc's Libs.private, which for a cross toolchain are paths of the
# build machine.
# QNX support is patches/0001 (upstream's build system has none).
CMAKE_ARGS_EXTRA=( -DENABLE_SHARED=ON -DENABLE_STATIC=ON -DENABLE_APPS=ON -DENABLE_ENCRYPTION=ON
                   -DENABLE_TESTING=OFF -DENABLE_UNITTESTS=OFF -DENABLE_EXAMPLES=OFF
                   -DENABLE_CXX_DEPS=OFF )
