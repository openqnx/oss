# fcitx5-hangul: the Korean input method of fcitx5 -- an add-on that composes
# Hangul syllables from key presses with libhangul (2-set, 2-set old Hangul,
# 3-set 390/final/no-shift, romaja and other keyboards), converts to Hanja
# from libhangul's table (the Hanja key or F9) and offers a symbol table.
VERSION=5.1.11; GIT=https://github.com/fcitx/fcitx5-hangul.git; REF=5.1.11
# extra-cmake-modules: build time only.
DEPS="fcitx5 libhangul extra-cmake-modules"
BUILDSYS=cmake
# libhangul is looked for through pkg-config, but the CMake build of libhangul
# 0.2 (ports/libhangul) installs no libhangul.pc, and the imported target of
# the CMake package it does install is named "hangul" -- the name of this
# add-on's own target. A libhangul.pc for this build only, written into the
# build directory, describes the staged library; its version is the one
# ports/libhangul builds (0.2 and later switch on the code for the newer API).
# The test is a build-tree program that needs a running fcitx5.
_HANGUL_VERSION=$(sed -n 's/^VERSION=\([^;]*\).*/\1/p' "$WS/ports/libhangul/recipe.sh")
do_configure() {
  mkdir -p "$B/qnx-pc" && cat > "$B/qnx-pc/libhangul.pc" <<PC || return 1
prefix=$PREFIX
libdir=\${prefix}/lib
includedir=\${prefix}/include

Name: libhangul
Description: Hangul input library
Version: $_HANGUL_VERSION
Libs: -L\${libdir} -lhangul
Cflags: -I\${includedir}/hangul-1.0
PC
  PKG_CONFIG_PATH="$B/qnx-pc${PKG_CONFIG_PATH:+:$PKG_CONFIG_PATH}" \
  cmake -S "$S" -B "$B" -G Ninja -DCMAKE_TOOLCHAIN_FILE="$TOOLCHAIN_DIR/qnx-$QNX_ARCH.cmake" \
    -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$PREFIX" -DCMAKE_POLICY_VERSION_MINIMUM=3.5 \
    -DENABLE_TEST=OFF
}
