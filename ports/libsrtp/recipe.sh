# libSRTP: the Secure Real-time Transport Protocol (RFC 3711) and SRTCP --
# encryption, message authentication and replay protection of RTP/RTCP
# packets, with AES-CM (128/192/256), AES-GCM (RFC 7714), HMAC-SHA1 and the
# key derivation of RFC 3711/6188. Used by GStreamer's srtpenc/srtpdec
# (ports/gst-plugins-bad), webrtcbin and SIP/VoIP stacks.
VERSION=2.8.3; GIT=https://github.com/cisco/libsrtp.git; REF=v2.8.3
DEPS="openssl"
# Meson, not CMake: only the Meson build installs libsrtp2.pc, which
# GStreamer (and most users) look the library up by.
BUILDSYS=meson
# The OpenSSL crypto engine: AES-GCM and AES-192/256 come only with an
# external engine (the built-in one has AES-ICM-128/256 and HMAC-SHA1), and
# OpenSSL's AES uses the CPU's AES instructions. The key derivation stays
# libsrtp's own (RFC 3711 AES-CM PRF): crypto-library-kdf needs OpenSSL's
# SRTP KDF (kdf_srtp), which OpenSSL 3.5 does not have ("KDF support has
# been enabled, but OpenSSL does not provide it").
# Tests and doxygen documentation off (the test programs are not installed).
# Library type: qnxbuild's --default-library=both (shared and static).
MESON_ARGS_EXTRA=( -Dcrypto-library=openssl -Dcrypto-library-kdf=disabled
                   -Dtests=disabled -Dpcap-tests=disabled -Ddoc=disabled -Dfuzzer=disabled )
