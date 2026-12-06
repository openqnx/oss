# mender: the Mender over-the-air update client (mender-update, mender-auth),
# from the oss.qnx.com list. Ported by request; see ports/mender/README.md.
# The configuration and the update modules live under the install prefix
# (patch 0001: a QNX image's root is read-only); the data store stays
# /var/lib/mender. The upstream unit tests are not built (they need GTest and
# a Linux system).
VERSION=5.2.1; GIT=https://github.com/mendersoftware/mender.git; REF=5.2.1
DEPS="boost dbus libarchive lmdb openssl"
BUILDSYS=cmake
# -Wno-error=array-bounds: GCC 12 warns falsely inside Boost.Beast
# (buffers_prefix.hpp), and mender builds with -Werror.
CMAKE_ARGS_EXTRA=( -DBUILD_TESTS=OFF -DBUILD_TESTING=OFF "-DCMAKE_CXX_FLAGS_RELEASE=-O3 -DNDEBUG -Wno-error=array-bounds" )
# The systemd units (mender-authd/-updated.service, /lib/systemd/system) are
# left out: QNX has no systemd.
do_install() {
  DESTDIR="$STAGE" cmake --install "$B"
  rm -rf "$STAGE/lib/systemd"; rmdir "$STAGE/lib" 2>/dev/null || true
}
