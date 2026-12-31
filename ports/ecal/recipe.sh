# eCAL (enhanced Communication Abstraction Layer): publish/subscribe and
# client/server middleware for processes on one machine and across a
# network -- shared memory between local processes, UDP multicast and TCP
# between machines, brokerless discovery -- with the recording, replay and
# monitoring programs.
# Upstream knows QNX (ECAL_OS_QNX: the POSIX code paths, libsocket).
# Built: the core library (C++ and C bindings), the serialization headers
# (protobuf, string), the HDF5 measurement library, the time plugins and
# the command line programs (ecal_mon_cli, ecal_sys, ecal_sys_client,
# ecal_play, ecal_rec, ecal_rec_client, ecal_meas_cutter, ecal_config,
# ecal_stop, and ecal_process_stub, the helper that starts processes).
# Not built: the Qt programs (monitor, recorder, player, sys
# GUIs), the FTXUI terminal monitor (ecal_mon_tui), the Python and C#
# bindings, the samples, and the machine monitoring agent ecal_mma (Linux
# /proc and Windows only, patches/0005).
# Third-party code: protobuf, asio, spdlog, tinyxml2, yaml-cpp, HDF5 and
# curl come from their ports; the small libraries eCAL carries as
# submodules and that have no port of their own are built with it (tclap,
# termcolor, recycle and protozero are header-only; tcp_pubsub, ecaludp
# and fineftp-server are linked statically).
# On the target the machine's own name has to resolve (a line "127.0.0.1 <hostname>"
# in /etc/hosts, or DNS): service clients look their server up by host name.
VERSION=6.1.2; GIT=https://github.com/eclipse-ecal/ecal.git; REF=v6.1.2
# zlib, libaec: the recording programs link the libraries of HDF5's filters
# (deflate, SZIP) directly.
DEPS="protobuf abseil asio spdlog fmt tinyxml2 yaml-cpp hdf5 zlib libaec curl"
# The core library loads its time plugins by the unversioned name, so those two
# links belong in the package itself and not in ecal-dev.
RUNTIME_SOLINKS="libecaltime-localtime.so libecaltime-simtime.so"
BUILDSYS=custom
# Only the submodules that are built here (the others are whole copies of
# protobuf, HDF5, curl, Qwt, ...).
ECAL_SUBMODULES="thirdparty/tclap/tclap thirdparty/termcolor/termcolor
  thirdparty/recycle/recycle thirdparty/protozero/protozero
  thirdparty/tcp_pubsub/tcp_pubsub thirdparty/ecaludp/ecaludp
  thirdparty/fineftp/fineftp-server"
do_fetch() {
  git clone -q --depth 1 --branch "$REF" "$GIT" "$SRCROOT" || return 1
  # shellcheck disable=SC2086
  git -C "$SRCROOT" submodule update -q --init --depth 1 $ECAL_SUBMODULES
}
# CMAKE_CXX_STANDARD=17: protobuf and abseil need C++17 and must be used
# with the standard they were built with (eCAL 6.1 asks for C++14 only).
# BUILD_SHARED_LIBS is left at upstream's default: libecal_core and
# libecal_core_c are shared libraries either way, the helper libraries
# (ecal_utils, the protobuf message libraries, fineftp-server, ...) are
# static and linked into them and into the programs.
# -labsl_hash for the programs: eCAL finds protobuf through CMake's
# FindProtobuf module, which names libprotobuf alone; protobuf's headers
# use Abseil's hash functions inline, so a program that hashes a protobuf
# map key itself (ecal_play, ecal_rec_client) needs libabsl_hash on its own
# link line ("DSO missing from command line"). It is appended to the
# toolchain's flags for executables by a file included from project().
do_configure() {
  local protoc="$BUILD_DIR/host/protobuf/protoc" off="" n
  [ -x "$protoc" ] || { echo "host protoc missing: build ports/protobuf first"; return 1; }
  mkdir -p "$B" && echo 'string(APPEND CMAKE_EXE_LINKER_FLAGS " -labsl_hash")' > "$B/link-absl-hash.cmake" || return 1
  for n in ASIO PROTOBUF SPDLOG TINYXML2 YAML-CPP HDF5 CURL GTEST BENCHMARK QWT FTXUI NANOBIND UDPCAP TSL-ROBIN-MAP; do
    off="$off -DECAL_THIRDPARTY_BUILD_$n=OFF"
  done
  # shellcheck disable=SC2086
  cmake -S "$S" -B "$B" -G Ninja -DCMAKE_TOOLCHAIN_FILE="$TOOLCHAIN_DIR/qnx-$QNX_ARCH.cmake" \
    -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$PREFIX" \
    -DCMAKE_PROJECT_TOP_LEVEL_INCLUDES="$S/cmake/submodule_dependencies.cmake" $off \
    -DProtobuf_PROTOC_EXECUTABLE="$protoc" \
    -DECAL_USE_QT=OFF -DECAL_USE_FTXUI=OFF -DECAL_USE_HDF5=ON -DECAL_USE_CURL=ON \
    -DECAL_BUILD_APPS=ON -DECAL_BUILD_SAMPLES=OFF -DECAL_BUILD_TESTS=OFF -DECAL_BUILD_DOCS=OFF \
    -DECAL_BUILD_PY_BINDING=OFF -DECAL_BUILD_CSHARP_BINDING=OFF -DECAL_BUILD_C_BINDING=ON \
    -DECAL_BUILD_TIMEPLUGINS=ON -DECAL_INSTALL_SAMPLE_SOURCES=OFF -DCMAKE_CXX_STANDARD=17 \
    -DCMAKE_PROJECT_eCAL_INCLUDE="$B/link-absl-hash.cmake"
}
do_build()   { cmake --build "$B" -j"$(nproc)"; }
do_install() {
  DESTDIR="$STAGE" cmake --install "$B" || return 1
  install -d "$STAGE$PREFIX/share/doc/ecal"
  install -m644 "$S/LICENSE.txt" "$S/NOTICE.md" "$S/README.md" "$STAGE$PREFIX/share/doc/ecal/" || return 1
  # the licences of the libraries built in: their text has to go with the binaries
  local m l
  for m in $ECAL_SUBMODULES; do
    for l in "$S/$m"/LICENSE* "$S/$m"/COPYING; do
      [ -f "$l" ] || continue
      install -m644 "$l" "$STAGE$PREFIX/share/doc/ecal/$(basename "$m")-$(basename "$l")" || return 1
    done
  done
}
