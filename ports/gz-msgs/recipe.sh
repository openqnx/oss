# gz-msgs: Gazebo's message definitions (about 190 protobuf messages:
# geometry, sensors, world state, GUI requests, ...), the generated C++
# library with its message factory, the descriptor set, the Python modules
# and the gz-msgs command-line tool.
VERSION=12.1.0; GIT=https://github.com/gazebosim/gz-msgs.git; REF=gz-msgs12_12.1.0
DEPS="gz-cmake gz-utils gz-math protobuf tinyxml2"
BUILDSYS=custom
# The messages are generated at build time by protoc with gz-msgs' own protoc
# plugin (gz-msgs_protoc_plugin) and two Python scripts, so all three must run
# on the build machine:
#   protoc   the protobuf recipe's host build (its VERSION, the version of the
#            staged runtime: protobuf gencode compiles only against the
#            exact runtime version), wrapped to also search the staged
#            include directory for google/protobuf/any.proto -- a protoc
#            built from source has no include directory of its own;
#   plugin   built here for the build machine from core/generator against
#            that same host protobuf (its static libprotoc/libprotobuf and
#            the abseil it was built with: the copy that build downloaded
#            into its _deps directory);
#   python   the build machine's python3 (the scripts use the standard
#            library only), named explicitly: FindPython3 otherwise takes the
#            SDP's QNX python3 (the toolchain's prefix path holds the SDP's
#            target usr/), which cannot run here.
# Both tools stay in $BUILD_DIR/host/gz-msgs for the downstream builds that
# generate messages of their own (gz-sim: -Dgz-msgs_PROTO_GENERATOR_PLUGIN,
# -Dgz-msgs_PROTOC_EXECUTABLE). The QNX build of the plugin is installed too
# (bin/gz-msgs_protoc_plugin), for builds on the target.
_HB() { echo "$BUILD_DIR/host/gz-msgs"; }
_host_tools() {
  local HB PB PS AB
  HB=$(_HB); PB="$BUILD_DIR/host/protobuf"; PS="$SRC_DIR/protobuf"; AB="$PB/_deps/absl-src"
  [ -x "$PB/protoc" ] && [ -f "$PB/libprotoc.a" ] && [ -f "$PS/src/google/protobuf/descriptor.h" ] && [ -d "$AB/absl" ] \
    || { echo "host protobuf missing: build the protobuf component first ($PB, $PS)"; return 1; }
  mkdir -p "$HB"
  # protoc wrapper: the staged include directory last, after the project's own paths
  printf '#!/bin/sh\nexec "%s" "$@" "-I%s"\n' "$PB/protoc" "$STAGE_SYSROOT$PREFIX/include" > "$HB/protoc"
  chmod +x "$HB/protoc"
  # Built on every configure (about a minute): the plugin is this source
  # tree's generator with this tree's patches, never a copy left over.
  rm -f "$HB/gz-msgs_protoc_plugin"
  ( unset CC CXX CFLAGS CXXFLAGS LDFLAGS CPATH
    g++ -std=c++17 -O2 -o "$HB/gz-msgs_protoc_plugin" \
      "$S/core/generator/Generator.cc" "$S/core/generator/generator_main.cc" \
      -I"$S/core/generator" -I"$PS/src" -I"$AB" -I"$PS/third_party/utf8_range" \
      -Wl,--start-group "$PB/libprotoc.a" "$PB/libprotobuf.a" \
        $(find "$PB" -name 'libutf8_*.a') $(find "$PB" -name 'libabsl_*.a') -Wl,--end-group -lpthread ) || return 1
}
do_configure() {
  _host_tools || return 1
  local HB; HB=$(_HB)
  cmake -S "$S" -B "$B" -G Ninja \
    -DCMAKE_TOOLCHAIN_FILE="$TOOLCHAIN_DIR/qnx-$QNX_ARCH.cmake" \
    -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$PREFIX" \
    -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF -DBUILD_DOCS=OFF \
    -Dgz-msgs_PROTO_GENERATOR_PLUGIN="$HB/gz-msgs_protoc_plugin" \
    -Dgz-msgs_PROTOC_EXECUTABLE="$HB/protoc" \
    -DProtobuf_PROTOC_EXECUTABLE="$HB/protoc" \
    -DPython3_EXECUTABLE=/usr/bin/python3
}
do_build()   { cmake --build "$B" -j"$(nproc)"; }
do_install() { DESTDIR="$STAGE" cmake --install "$B"; }
