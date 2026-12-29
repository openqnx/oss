# qnx-resmon: CPU and memory use of a QNX 8.0 system, in one small program
# without libraries. Written for this tree (files/src/, C).
#
#   CPU      the whole system, each core, each process, each thread
#   memory   total, used and free, the kernel's part and the file cache; for
#            each process resident and private memory; for each thread its
#            stack, in use and reserved (threads share all other memory)
#
# On a terminal it is a live view (keys: t threads, a all threads, c/m/p sort,
# q quit); -b prints text and -j JSON, for scripts and logging.
#
#   qnx-resmon [-t] [-a] [-p pid] [-s c|m|p] [-d seconds] [-n count] [-b] [-j]
#
# All of it is read from the process manager (/proc); nothing is changed.
# Stack use and names of other users' processes need root.
VERSION=1.0
BUILDSYS=custom
do_fetch() { mkdir -p "$SRCROOT" && cp -a "$RECIPE_DIR/qnx-resmon/files/." "$SRCROOT/"; }
do_build() {
  mkdir -p "$B" &&
  "$QNX_HOST/usr/bin/qcc" -V"$QCC_TARGET" -D_QNX_SOURCE -O2 -Wall -o "$B/qnx-resmon" "$S/src/qnx-resmon.c"
}
do_install() { install -Dm755 "$B/qnx-resmon" "$STAGE$PREFIX/bin/qnx-resmon"; }
