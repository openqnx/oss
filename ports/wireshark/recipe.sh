# wireshark: the command line programs of the Wireshark network protocol
# analyzer -- tshark (capture and dissect, with display filters and Lua),
# dumpcap (capture to pcap/pcapng), editcap, mergecap, reordercap, capinfos,
# captype, text2pcap, randpkt, rawshark and sharkd -- with libwireshark (the
# dissectors), libwiretap (capture file formats) and libwsutil.
# The Qt programs (wireshark, stratoshark) are not built.
VERSION=5.0.1
TARBALL=https://www.wireshark.org/download/src/all-versions/wireshark-5.0.1.tar.xz
SHA256=5be0b0432a0d9db9a178d71ac3f58b7fc6b53471bfcbdd18be93d4caf79aa251
# Required: glib, libgcrypt, c-ares (name resolution), pcre2, libxml2;
# speexdsp (sharkd's audio resampler). libpcap: capturing (BPF on QNX; needs
# root). Decompression of capture files and protocol payloads: zlib, zstd,
# lz4, snappy, brotli; nghttp2/nghttp3: HTTP/2 and HTTP/3 header
# decompression; xxhash; lua: Lua dissectors and taps; gnutls: TLS
# decryption with an RSA private key; libssh: the sshdump, ciscodump and
# wifidump remote-capture programs (extcap).
DEPS="glib libgcrypt c-ares pcre2 libxml2 speexdsp libpcap zlib zstd lz4 snappy brotli nghttp2 nghttp3 xxhash lua gnutls libssh"
# Every optional library is switched on or off by name: left alone, the
# build takes whatever it finds in the staging tree.
# Off because the library is not ported or is Linux-only: libsmi, minizip,
# MaxMind DB (mmdbresolve), the RTP player codecs (SBC, SpanDSP, bcg729,
# AMR, iLBC, Opus -- used by the Qt program), libcap, libnl, libsinsp,
# systemd journal; cpuinfo has no QNX backend; zlib is used, not zlib-ng.
# Kerberos (decrypting Kerberos traffic with a keytab) is off.
# Not built: androiddump (needs adb), dpauxmon (Linux netlink), the
# idl2wrs developer tools, dftest.
CMAKE_ARGS_EXTRA=(
  -DBUILD_wireshark=OFF -DBUILD_stratoshark=OFF -DBUILD_strato=OFF
  -DBUILD_tshark=ON -DBUILD_dumpcap=ON -DBUILD_editcap=ON -DBUILD_capinfos=ON
  -DBUILD_mergecap=ON -DBUILD_reordercap=ON -DBUILD_captype=ON -DBUILD_text2pcap=ON
  -DBUILD_randpkt=ON -DBUILD_rawshark=ON -DBUILD_sharkd=ON
  -DBUILD_dftest=OFF -DBUILD_dcerpcidl2wrs=OFF -DBUILD_corbaidl2wrs=OFF -DBUILD_fuzzshark=OFF
  -DBUILD_androiddump=OFF -DBUILD_dpauxmon=OFF -DBUILD_sdjournal=OFF -DBUILD_etwdump=OFF
  -DBUILD_sshdump=ON -DBUILD_ciscodump=ON -DBUILD_wifidump=ON -DBUILD_udpdump=ON -DBUILD_randpktdump=ON
  -DBUILD_mmdbresolve=OFF
  -DENABLE_PCAP=ON -DENABLE_PLUGINS=ON
  -DENABLE_ZLIB=ON -DENABLE_ZLIBNG=OFF -DENABLE_ZSTD=ON -DENABLE_LZ4=ON
  -DENABLE_SNAPPY=ON -DENABLE_BROTLI=ON -DENABLE_NGHTTP2=ON -DENABLE_NGHTTP3=ON
  -DENABLE_XXHASH=ON -DENABLE_LUA=ON -DENABLE_GNUTLS=ON
  -DENABLE_PKCS11=OFF -DENABLE_KERBEROS=OFF
  -DENABLE_SMI=OFF -DENABLE_MINIZIP=OFF -DENABLE_MINIZIPNG=OFF
  -DENABLE_SBC=OFF -DENABLE_SPANDSP=OFF -DENABLE_BCG729=OFF -DENABLE_AMRNB=OFF
  -DENABLE_AMRWB=OFF -DENABLE_ILBC=OFF -DENABLE_OPUS=OFF
  -DENABLE_CAP=OFF -DENABLE_NETLINK=OFF -DENABLE_SINSP=OFF -DENABLE_CPUINFO=OFF
  -DENABLE_SOFTWARE_UPDATE=OFF -DENABLE_CCACHE=OFF -DENABLE_WERROR=OFF )
# lemon, the parser generator of the display filter and protocol grammars,
# runs during the build: the bundled tools/lemon is compiled for the build
# machine first and handed to CMake with its template (patches/0001), since
# the build itself would compile it for QNX. The rest is the standard CMake
# configuration of this workspace.
do_configure() {
  mkdir -p "$B/host-tools" || return 1
  env -u CC -u CFLAGS -u CPPFLAGS -u LDFLAGS -u LIBS gcc -O1 -w -o "$B/host-tools/lemon" "$S/tools/lemon/lemon.c" || return 1
  cmake -S "$S" -B "$B" -G Ninja \
    -DCMAKE_TOOLCHAIN_FILE="$TOOLCHAIN_DIR/qnx-$QNX_ARCH.cmake" \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_PREFIX="$PREFIX" \
    -DCMAKE_POLICY_VERSION_MINIMUM=3.5 \
    -DBUILD_TESTING=OFF \
    -DLEMON_EXECUTABLE="$B/host-tools/lemon" -DLEMON_TEMPLATE="$S/tools/lemon/lempar.c" \
    "${CMAKE_ARGS_EXTRA[@]}"
}
