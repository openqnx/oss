# pstree: Fred Hucht's process tree viewer -- one C file, no libraries. It
# prints the processes as a tree with owner, number of threads and command
# line, and picks branches by user (-u), text (-s) or process (-p).
# This is not the pstree of psmisc: the options differ (see "pstree -h").
# The upstream repository is https://github.com/FredHucht/pstree.
VERSION=2.40; GIT=https://github.com/FredHucht/pstree.git; REF=v2.40
BUILDSYS=custom
do_build() { qcc -V$QCC_TARGET -D_QNX_SOURCE -O2 -o "$B/pstree" "$S/pstree.c"; }
do_install() {
  install -d "$STAGE$PREFIX/bin" "$STAGE$PREFIX/share/man/man1" &&
  install -m755 "$B/pstree" "$STAGE$PREFIX/bin/" &&
  install -m644 "$S/pstree.1" "$STAGE$PREFIX/share/man/man1/"
}
