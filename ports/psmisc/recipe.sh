# PSmisc's killall: sends a signal to every process with a given name (or
# executable path, regular expression, owner, age), as on Linux.
# Only killall is built. The other programs of PSmisc read Linux-only parts
# of /proc or use ptrace (fuser, peekfd, prtstat, pslog), and its pstree would
# take the file names of the pstree component, which is a different program.
# No configure run: killall is two C files, and the Autotools files of the
# git tree would first have to be generated with autopoint. What configure
# would have decided is given here: the version, and no message catalogs
# (the texts are the English ones of the source).
VERSION=23.7; GIT=https://gitlab.com/psmisc/psmisc.git; REF=v23.7
BUILDSYS=custom
# signames.h, the table of signal names, is made from the target's <signal.h>
# the way upstream's Makefile.am does it: the SIG* macros with a plain number.
# The GCC driver prints them (-dM); the result must start with HUP.
# Compiled from inside the source tree so that no build path gets into the
# program; regcomp() is in libregex.
do_build() {
  cd "$S" && LC_ALL=C "$QNX_HOST/usr/bin/$QNX_TRIPLE-gcc" -E -dM src/signames.c |
    LC_ALL=C tr -s '\t ' ' ' | LC_ALL=C sort -n -k 3 |
    sed -n 's:#define SIG\([A-Z][A-Z]*[0-9]*\) \([0-9][0-9]*\).*$:{ \2,"\1" },:p' |
    grep -v '[0-9][0-9][0-9]' > "$B/signames.h" &&
  grep -q '^{ 1,"HUP" },$' "$B/signames.h" &&
  qcc -V$QCC_TARGET -D_QNX_SOURCE -O2 -Wall -DVERSION="\"$VERSION\"" -I"$B" -Isrc \
    -o "$B/killall" src/killall.c src/signals.c -lregex
}
do_install() {
  install -d "$STAGE$PREFIX/bin" "$STAGE$PREFIX/share/man/man1" &&
  install -m755 "$B/killall" "$STAGE$PREFIX/bin/" &&
  install -m644 "$S/doc/killall.1" "$STAGE$PREFIX/share/man/man1/"
}
