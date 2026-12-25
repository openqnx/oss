VERSION=37.1; GIT=https://github.com/protocolbuffers/protobuf.git; REF=v37.1
DEPS="zlib abseil"
# libutf8_range.so and libutf8_validity.so moved from protobuf (29.6) to protobuf-dev
REPLACES="protobuf<37"
# protoc must run on the *host* during the build, so a native protoc is built
# first and handed to the cross build via protobuf_PROTOC_EXE.
BUILDSYS=custom
# The staged abseil is linked (found through absl_DIR;
# protobuf_LOCAL_DEPENDENCIES_ONLY: never a downloaded copy installed next to
# it -- see ports/abseil).  The host protoc below is a static build machine
# tool that installs nothing: it downloads the abseil release protobuf names
# (cmake/dependencies.cmake) into its own build directory
# (protobuf_FORCE_FETCH_DEPENDENCIES; protobuf no longer carries abseil as a
# submodule).  gRPC's cross build uses that same host protoc, because
# protobuf gencode compiles only against the exact runtime version
# ("#if PROTOBUF_VERSION != ..." in compiler/cpp/file.cc).
_common=( -DBUILD_SHARED_LIBS=ON -Dprotobuf_BUILD_TESTS=OFF
          -Dprotobuf_BUILD_EXAMPLES=OFF -Dprotobuf_LOCAL_DEPENDENCIES_ONLY=ON
          -Dabsl_DIR="$STAGE$PREFIX/lib/cmake/absl"
          -DCMAKE_POSITION_INDEPENDENT_CODE=ON )
do_configure() {
  local HB="$BUILD_DIR/host/protobuf"
  # The host protoc stays in build/host/protobuf between builds (the other
  # components take it from there), so it is rebuilt when it is not this
  # VERSION: a protoc 29.3 left from before made 29.3 gencode that the 29.6
  # headers reject ("Protobuf C++ gencode is built with an incompatible
  # version").
  if [ -x "$HB/protoc" ] && [ "$("$HB/protoc" --version 2>/dev/null)" != "libprotoc $VERSION" ]; then
    rm -rf "$HB"
  fi
  if [ ! -x "$HB/protoc" ]; then
    mkdir -p "$HB"
    cmake -S "$S" -B "$HB" -G Ninja -DCMAKE_BUILD_TYPE=Release \
      -Dprotobuf_BUILD_TESTS=OFF -Dprotobuf_BUILD_EXAMPLES=OFF \
      -Dprotobuf_FORCE_FETCH_DEPENDENCIES=ON -DBUILD_SHARED_LIBS=OFF
    cmake --build "$HB" -j"$(nproc)" --target protoc
  fi
  cmake -S "$S" -B "$B" -G Ninja \
    -DCMAKE_TOOLCHAIN_FILE="$TOOLCHAIN_DIR/qnx-$QNX_ARCH.cmake" \
    -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$PREFIX" \
    -DCMAKE_POLICY_VERSION_MINIMUM=3.5 \
    -Dprotobuf_PROTOC_EXE="$(find "$HB" -name protoc -type f | head -1)" \
    "${_common[@]}"
}
do_build()   { cmake --build "$B" -j"$(nproc)"; }
do_install() { DESTDIR="$STAGE" cmake --install "$B"; }
