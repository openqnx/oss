# Maelstrom: the Asteroids-like arcade game Ambrosia Software published for
# the Macintosh in 1992, in Sam Lantinga's SDL port -- the original sprites,
# sounds and fonts (read from the Macintosh resource files the game ships),
# keyboard and joystick control, and network games for up to three players
# (Maelstrom-netd is the meeting-point server for them).
# The Maelstrom 3.0 line (SDL2, SDL2_net) at the commit QNX's "Building
# Maelstrom on QNX" codelab builds: the head of upstream's Maelstrom3
# branch, six commits after the release-3.0.7 tag. Maelstrom 4.0 (the
# main branch) needs SDL3 and SDL3_net.
# The source is under the GNU GPL (COPYING.txt, COPYING.GPL), the artwork
# and sounds under CC BY 3.0; the two Ambrosia documents COPYING.txt asks
# every distribution to carry are installed with the other documents.
VERSION=3.0.7-git-20251116; GIT=https://github.com/libsdl-org/Maelstrom.git; COMMIT=063c388fb6e4b7365d005cd25f56844ef94aca51
DEPS="sdl2 sdl2-net"
BUILDSYS=autotools
# The repository carries a generated configure script whose config.sub is
# from 2001 and knows neither aarch64 nor x86_64. The build files are
# generated again the way upstream's autogen.sh does (aclocal, automake
# --foreign, autoconf), with current helper scripts.
do_patch() {
  ( cd "$SRCROOT" && rm -f configure aclocal.m4 config.sub config.guess && \
    aclocal && automake --foreign --add-missing --copy --force-missing && autoconf )
}
# No test program is run: this is a cross build.
CONF_ARGS_EXTRA=( --disable-sdltest )
# AM_PATH_SDL2 asks sdl2-config, and the one on the build machine's PATH
# answers with the build machine's /usr/include/SDL2. Answer for the staging
# tree instead (SDL_net.h is in the same include/SDL2).
CONF_ENV=( SDL2_CONFIG="$RECIPE_DIR/maelstrom/files/sdl2-config-stage" )
# The sources select their Unix code (path separator, the data directory,
# umask() for the score file) with "#ifdef unix", and stop with "Unspecified
# platform!" without it. GCC defines unix on Linux; the QNX compilers do not.
CFLAGS_APPEND="-Dunix"
# By hand: the Makefile's own install rule copies the data files relative to
# the current directory (it only works when building in the source tree) and
# puts the program into the data directory.
# The programs go to bin/. The data files go where the program looks for
# them, $PREFIX/games/Maelstrom (LIBDIR, set by configure; the environment
# variable MAELSTROM_LIB names another directory). High scores and settings
# are kept per user (SDL_GetPrefPath).
do_install() {
  # The documents go with the data, not into share/doc: share/doc is packaged
  # in maelstrom-dev, and COPYING.txt wants the licence and Ambrosia documents
  # to stay with the game.
  local g="$STAGE$PREFIX/games/Maelstrom" d="$STAGE$PREFIX/games/Maelstrom/Docs"
  install -Dm755 "$B/Maelstrom" "$STAGE$PREFIX/bin/Maelstrom"
  install -Dm755 "$B/Maelstrom-netd" "$STAGE$PREFIX/bin/Maelstrom-netd"
  install -d "$g/Images" "$d"
  install -m644 "$S"/Images/*.bmp "$S"/Images/*.cicn "$g/Images/"
  install -m644 "$S/Maelstrom_Fonts" "$S/Maelstrom_Sounds" "$S/Maelstrom_Sprites" "$S/icon.bmp" "$S/icon.xpm" "$g/"
  install -m644 "$S"/README*.txt "$S/CREDITS.txt" "$S/COPYING.txt" "$S/COPYING.GPL" "$S"/Docs/*.txt "$d/"
}
