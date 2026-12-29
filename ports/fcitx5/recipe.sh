# fcitx5: an input method framework -- the daemon (fcitx5) that turns key
# presses into text for languages a keyboard cannot type directly, its
# libraries (Fcitx5Utils, Fcitx5Config, Fcitx5Core) and its built-in add-ons:
# the keyboard engine (XKB layouts, compose), the Wayland input-method front
# end (zwp_input_method_v2, what labwc offers; text-input-v3 clients such as
# GTK and Qt need no module of their own), the XIM front end for X11 programs,
# the D-Bus front end the GTK and Qt modules talk to (ports/fcitx5-gtk,
# ports/fcitx5-qt), the candidate window (classicui), clipboard, emoji,
# quick phrase, unicode and spell add-ons. Language engines are components
# of their own (ports/fcitx5-hangul).
VERSION=5.1.25; GIT=https://github.com/fcitx/fcitx5.git; REF=5.1.25
# extra-cmake-modules, wayland-protocols and nlohmann_json are needed at build
# time only. gettext: libintl. linux-headers-input-codes is not needed (the
# two button codes it uses are defined in the source where the header is not Linux's).
DEPS="extra-cmake-modules libuv dbus expat zlib libuuid gettext libxkbcommon iso-codes xkeyboard-config
      nlohmann_json cairo pango gdk-pixbuf librsvg glib wayland wayland-protocols enchant
      libxcb xcb-util xcb-util-keysyms xcb-util-wm xcb-imdkit libxkbcommon-x11 libxkbfile"
# Read at run time, not linked: the XKB rules and the language names of the
# keyboard engine; the session bus the daemon, the tray icon and the toolkit
# modules use.
RUNTIME_DEPS="xkeyboard-config iso-codes dbus"
BUILDSYS=cmake
_S="${SRC_DIR:-$WS/src}/fcitx5"
CMAKE_ARGS_EXTRA=(
  # The event loop is libuv and D-Bus is libdbus: there is no systemd
  # (sd-event, sd-bus) on QNX.
  -DUSE_SYSTEMD=OFF -DEVENT_LOOP_BACKEND=libuv -DENABLE_DBUS=ON
  # Both display systems: the Wayland front end (input-method-v2) for the
  # compositor, and X11 (the XIM front end, the X11 side of the classic
  # user interface) for programs running in Xwayland.
  -DENABLE_WAYLAND=ON -DENABLE_X11=ON
  # KDE's window-management protocol (the Plasma application monitor of the
  # Wayland front end) from the copy in the source, not a package of its own.
  -DUSE_SYSTEM_PLASMA_WAYLAND_PROTOCOLS=OFF
  -DENABLE_ENCHANT=ON -DENABLE_EMOJI=ON -DENABLE_LIBUUID=ON -DENABLE_KEYBOARD=ON
  # The test front end, input method and user interface add-ons are installed
  # (share/fcitx5/testing): engines find them at build time
  # (find_package(Fcitx5Module COMPONENTS TestFrontend)) and a program can
  # drive an engine with them without a display. The unit tests themselves
  # are build-tree programs.
  -DENABLE_TESTING_ADDONS=ON -DENABLE_TEST=OFF
  # Paths compiled into the keyboard engine. CMake reads them from the
  # pkg-config files with the staging tree in front; these are the target's.
  -DISOCODES_ISO639_JSON=$PREFIX/share/iso-codes/json/iso_639-3.json
  -DXKEYBOARDCONFIG_XKBBASE=$PREFIX/share/X11/xkb -DXKEYBOARDCONFIG_DATADIR=$PREFIX/share
  # The English spell dictionary is compiled by a program the build makes for
  # the target (patches/0004): the build machine's stand-in is do_patch's script.
  -DBUILD_SPELL_DICT=ON "-DSPELL_DICT_COMPILER=python3;$_S/qnx-comp-spell-dict.py" )
# The word list of the spell dictionary is a download of its own, which the
# build would fetch while compiling: fetched and checked here, where the build
# looks for it first. The stand-in for comp-spell-dict writes the same file:
# "FSCD0000", the number of words (32 bit, little endian), then per word its
# frequency (16 bit, little endian, at most 65535) and the word, NUL-terminated.
_DICT=en_dict-20121020.tar.gz
_DICT_SHA256=c44a5d7847925eea9e4d2d04748d442cd28dd9299a0b572ef7d91eac4f5a6ceb
do_patch() {
  mkdir -p "$WS/dist" || return 1
  [ -f "$WS/dist/$_DICT" ] || curl -fsSL --retry 3 -o "$WS/dist/$_DICT" "https://download.fcitx-im.org/data/$_DICT" || return 1
  echo "$_DICT_SHA256  $WS/dist/$_DICT" | sha256sum -c --status || { echo "checksum mismatch: $_DICT"; rm -f "$WS/dist/$_DICT"; return 1; }
  cp "$WS/dist/$_DICT" "$SRCROOT/src/modules/spell/$_DICT" || return 1
  cat > "$SRCROOT/qnx-comp-spell-dict.py" <<'PY'
import struct, sys
if len(sys.argv) != 4 or sys.argv[1] != "--comp-dict":
    sys.exit("Usage: %s --comp-dict <input file> <output file>" % sys.argv[0])
words = []
for line in open(sys.argv[2], "rb").read().split(b"\n"):
    if not line:
        continue
    freq, word = line.split(b" ", 1)
    words.append(struct.pack("<H", min(int(freq), 65535)) + word + b"\0")
with open(sys.argv[3], "wb") as out:
    out.write(b"FSCD0000" + struct.pack("<I", len(words)) + b"".join(words))
PY
}
