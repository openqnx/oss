# hwloc: shows how processors, cores, caches and memory of the machine are
# laid out (lstopo-no-graphics, hwloc-info), and runs a program on chosen
# processors (hwloc-bind core:1 -- program). libhwloc does the same for
# programs.
# The release archive, not the git tag: the tag still calls itself 2.16.0rc2-git.
VERSION=2.16.0
TARBALL=https://download.open-mpi.org/release/hwloc/v2.16/hwloc-2.16.0.tar.gz
SHA256=8afabbec61f25ec0e36a4905803b94aa8e893337bf01195878bdc661729bc928
BUILDSYS=autotools
# Text output only. Its device discovery reads Linux's sysfs or vendor
# libraries that QNX does not have, so it is switched off (--disable-io).
CONF_ARGS_EXTRA=(--disable-static --disable-cairo --disable-libxml2 --disable-io
  --disable-plugins --disable-doxygen --disable-readme --without-x)
CONF_ENV=( ac_cv_header_X11_Xlib_h=no )
# Without a curses library lstopo prints plain text; the colours are not worth
# linking one.
do_patch() {
  cd "$SRCROOT" && sed -i 's/for curses in ncurses curses$/for curses in/' config/hwloc_internal.m4 && \
  autoreconf -fi
}
do_install() {
  make -C "$B" DESTDIR="$STAGE" install || return 1
  # hwloc-ps lists processes from Linux's /proc files; the other two collect
  # data for hwloc's developers.
  rm -rf "$STAGE$PREFIX/share/hwloc/hwloc-ps.www"
  rm -f "$STAGE$PREFIX/bin/"{hwloc-ps,hwloc-gather-cpuid,hwloc-compress-dir} \
        "$STAGE$PREFIX/share/man/man1/"{hwloc-ps,hwloc-gather-cpuid,hwloc-compress-dir}.1
}
