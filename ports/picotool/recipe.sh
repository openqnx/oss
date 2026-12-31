# picotool: for Raspberry Pi microcontrollers (RP2040, RP2350): shows what a
# program file (UF2, ELF, BIN) holds, converts, signs, hashes and encrypts it,
# and, over USB, loads and verifies flash, reads it back, reboots a board and
# reads or writes its one-time-programmable memory.
VERSION=2.3.1
TARBALL=https://github.com/raspberrypi/picotool/archive/refs/tags/2.3.1.tar.gz
SHA256=07946d294ab5c474b610660c53c5d94216e4ab13555de075ed521f98afc4f44c
# Boards are found through libusb's QNX backend (io-usb-otg).
DEPS="libusb"
BUILDSYS=cmake
# Headers of the Pico SDK of the same version (BSD-3-Clause), and the Mbed TLS
# commit (3.6.6, Apache-2.0) that SDK names for its lib/mbedtls, which gives
# picotool signing and hashing. Both only for the build; nothing of the SDK
# runs on QNX.
SDK=2.3.1
SDK_SHA256=38d315b7091985134721cd3bb6a9656f0ef8462ec8dc7b62d5886bc7a9d275a2
MBEDTLS=0bebf8b8c7f07abe3571ded48a11aa907a1ffb20
MBEDTLS_SHA256=61ac65f6362f898677b2a4cf2a769b41e4aee0985cb45f046d3b719388e5be59
_pt_get() { # <url> <file name> <sha256> <directory>
  local f="$WS/dist/$2"; mkdir -p "$WS/dist" "$4"
  [ -f "$f" ] || curl -fsSL --retry 3 -o "$f" "$1" || { rm -f "$f"; return 1; }
  echo "$3  $f" | sha256sum -c --status || { echo "checksum mismatch: $f"; rm -f "$f"; return 1; }
  tar xf "$f" -C "$4" --strip-components=1
}
do_patch() {
  _pt_get "https://github.com/raspberrypi/pico-sdk/archive/refs/tags/$SDK.tar.gz" "pico-sdk-$SDK.tar.gz" "$SDK_SHA256" "$SRCROOT/pico-sdk" || return 1
  _pt_get "https://github.com/Mbed-TLS/mbedtls/archive/$MBEDTLS.tar.gz" "mbedtls-$MBEDTLS.tar.gz" "$MBEDTLS_SHA256" "$SRCROOT/pico-sdk/lib/mbedtls"
}
# USE_PRECOMPILED: the small programs picotool runs ON THE BOARD (encrypted
# boot loader, flash id, RAM permissions) are Raspberry Pi's Arm binaries from
# the picotool sources; building them needs an arm-none-eabi compiler.
CMAKE_ARGS_EXTRA=( -DPICO_SDK_PATH="$SRC_DIR/picotool/pico-sdk" -DUSE_PRECOMPILED=true )
do_install() {
  DESTDIR="$STAGE" cmake --install "$B"
  local l="$STAGE$PREFIX/share/licenses/picotool"
  install -Dm644 "$S/LICENSE.TXT" "$l/LICENSE.TXT"
  install -Dm644 "$S/clipp/LICENSE" "$l/LICENSE.clipp"
  install -Dm644 "$S/lib/nlohmann_json/LICENSE.MIT" "$l/LICENSE.nlohmann_json"
  install -Dm644 "$S/lib/oofatfs/LICENSE" "$l/LICENSE.oofatfs"
  install -Dm644 "$S/lib/littlefs/LICENSE.md" "$l/LICENSE.littlefs"
  install -Dm644 "$S/pico-sdk/LICENSE.TXT" "$l/LICENSE.pico-sdk"
  install -Dm644 "$S/pico-sdk/lib/mbedtls/LICENSE" "$l/LICENSE.mbedtls"
}
