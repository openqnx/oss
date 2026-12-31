# tig: a Git browser for the terminal: log, diffs, blame, tree, staging of
# single lines. It runs the git program for everything it shows.
VERSION=2.6.1
# The release archive, not the tag: it has the manual pages ready made.
TARBALL=https://github.com/jonas/tig/releases/download/tig-2.6.1/tig-2.6.1.tar.gz
SHA256=5adeabdcd93aa0423d618da8b878b53482bef6e0e9e1fe224acc0f18031fe91e
DEPS="ncurses readline pcre2 libiconv"
RUNTIME_DEPS="git"
BUILDSYS=custom
# The Makefile builds in the source directory only. config.make, which
# configure writes, overrides the per-system file in contrib/ that is chosen
# by the build machine's uname.
# The version of readline is found by running a program, and a cross build is
# taken for one that is too old: read it from the header. pcre2's regexec() is
# a macro, which the check for the library function misses; the old pcre would
# be taken instead.
do_configure() {
  local h="$STAGE$PREFIX/include/readline/readline.h" rl
  rl="$(awk '/define RL_VERSION_MAJOR/{print $3}' "$h").$(awk '/define RL_VERSION_MINOR/{print $3}' "$h")"
  cp -a "$S/." "$B/" && cd "$B" && \
  CC="qcc -V$QCC_TARGET -D_QNX_SOURCE" \
  CPPFLAGS="-D_QNX_SOURCE -I$STAGE$PREFIX/include/ncursesw -I$STAGE$PREFIX/include -I$QNX_TARGET/usr/include" \
  CFLAGS="-O2 $QNX_PREFIX_MAP_FLAGS" \
  LDFLAGS="-L$STAGE$PREFIX/lib -Wl,-rpath-link,$STAGE$PREFIX/lib" \
  ac_cv_rl_version="$rl" ac_cv_lib_pcre2_posix_regexec=yes \
  ./configure --host="$QNX_TRIPLE" --prefix="$PREFIX" --sysconfdir="$PREFIX/etc" \
    --with-ncursesw --with-readline="$STAGE$PREFIX" --with-libiconv="$STAGE$PREFIX"
}
# DEPS_CFLAGS: qcc does not take the options that write dependency files.
do_build() { make -C "$B" -j"$(nproc)" DEPS_CFLAGS= src/tig; }
# TOOLS: "install" would build the test tools too. The manual pages with the
# install script (it fills in the path of tigrc): their make rule would write
# them again with asciidoc.
do_install() {
  make -C "$B" DESTDIR="$STAGE" DEPS_CFLAGS= TOOLS= install
  local d="$STAGE$PREFIX/share" f
  cd "$B" && sed -i "s|{sysconfdir}|$PREFIX/etc|" doc/tig.1
  for f in tig.1 tigrc.5 tigmanual.7; do
    sysconfdir="$PREFIX/etc" tools/install.sh data "doc/$f" "$d/man/man${f##*.}"
  done
  install -Dm644 contrib/tig-completion.bash "$d/bash-completion/completions/tig"
  install -Dm644 contrib/tig-completion.zsh "$d/zsh/site-functions/_tig"
}
