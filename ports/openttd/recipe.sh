# OpenTTD (open source Transport Tycoon Deluxe), at the upstream commit
# qnx-ports' port is based on (patches/: QNX support); part of qnx-ports'
# RetroPie set. OpenTTD generates sources with tools it builds first, so a
# native build of those tools is made (HOST_BINARY_DIR).
# The binary goes to bin/ (OpenTTD defaults to games/, which is not on PATH,
# so the desktop entry's Exec=openttd failed).
VERSION=16.0; GIT=https://github.com/OpenTTD/OpenTTD.git; COMMIT=c86acf0b05839aa7b973bef5f8591a60caa8a13a
# opusfile and soxr: OpenTTD 16 finds them (find_package(OpusFile), (Soxr))
# and builds its Opus sound loader and the soxr resampler when they are there.
DEPS="sdl2 zlib xz libpng freetype fontconfig curl lzo opusfile soxr"
BUILDSYS=custom
do_configure() {
  # The version string: OpenTTD takes it from "git name-rev --tags" (or, with
  # no .git, from .ottdrev, as in upstream's release tarballs). qnxbuild
  # fetches COMMIT alone (--depth 1, no tags), so the build would call itself
  # "<date>--m<hash>" ("openttd -h", the dedicated server's version and the
  # network handshake) instead of its release; found by test_openttd.
  # COMMIT is the commit of the release tag: tag it locally, or write
  # .ottdrev (with the commit's date) when the tree has no .git (the kept
  # original source).
  if [ -e "$S/.git" ]; then
    git -C "$S" tag -f "$VERSION" "$COMMIT" >/dev/null || return 1
  else
    printf '%s\t20261219\t0\t%s\t1\t1\n' "$VERSION" "$COMMIT" > "$S/.ottdrev" || return 1
  fi
  local nat="$B/native"; mkdir -p "$nat"
  env -u CC -u CXX -u PKG_CONFIG_LIBDIR -u PKG_CONFIG_SYSROOT_DIR cmake -S "$S" -B "$nat" -G Ninja -DOPTION_TOOLS_ONLY=ON && \
    cmake --build "$nat" --target tools || return 1
  # -flifetime-dse=1: OpenTTD's pool allocator stores each item's index in
  # operator new, before the constructor runs; GCC's default lifetime DSE
  # drops that store, every Engine got a garbage index and the game crashed
  # at start in ResetNewGRFData() (seen with OpenTTD 15). OpenTTD 16 dropped
  # the flag from its own build files as no longer required; it is kept here,
  # where it only switches that one optimisation off.
  # C++20 for every target: the toolchain's default flags say -std=gnu++17,
  # which openttd_test (no standard of its own) kept, and std::source_location
  # is C++20 ("source_location in namespace std does not name a type").
  cmake -S "$S" -B "$B/target" -G Ninja -DCMAKE_TOOLCHAIN_FILE="$TOOLCHAIN_DIR/qnx-$QNX_ARCH.cmake" -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_CXX_STANDARD=20 -DCMAKE_CXX_STANDARD_REQUIRED=ON \
    -DCMAKE_CXX_FLAGS_RELEASE="-O3 -DNDEBUG -flifetime-dse=1" \
    -DCMAKE_INSTALL_PREFIX="$PREFIX" -DCMAKE_INSTALL_BINDIR=bin -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DOPTION_TOOLS_ONLY=OFF -DHOST_BINARY_DIR="$nat" \
    -DCMAKE_DISABLE_FIND_PACKAGE_ICU=ON -DCPU="$QNX_CPU"
}
do_build() { cmake --build "$B/target" -j"$(nproc)"; }
do_install() { DESTDIR="$STAGE" cmake --install "$B/target"; }
