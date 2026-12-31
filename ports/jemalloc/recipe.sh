# jemalloc: a memory allocator made for programs with many threads and long
# run times, with statistics and controls (je_mallctl).
#
# It does not take the place of the system's malloc(): the functions carry the
# prefix je_ (je_malloc, je_free, je_mallctl), so a program uses jemalloc only
# where it calls it. For the same reason the C++ part is left out, which would
# replace operator new and delete of every program that links the library.
VERSION=5.4.0
TARBALL=https://github.com/jemalloc/jemalloc/releases/download/5.4.0/jemalloc-5.4.0.tar.bz2
SHA256=200776fac271093e7c2f21edd6d62657ecd2be578d9328633f2a86bfa6ef4f1d
BUILDSYS=autotools
# A run test; QNX condition variables take CLOCK_MONOTONIC.
CONF_ENV=( je_cv_pthread_cond_timedwait_monotonic=yes )
CONF_ARGS_EXTRA=( --with-jemalloc-prefix=je_ --disable-cxx
  # Run tests again: pages are 4 KB, large ones 2 MB, addresses 48 bits.
  --with-lg-page=12 --with-lg-hugepage=21 --with-lg-vaddr=48
  # No sbrk() on QNX.
  --disable-dss )
# CC_MM: no dependency files; qcc does not know -MM.
do_build() { make -C "$B" -j"$(nproc)" CC_MM= build_lib; }
do_install() {
  make -C "$B" CC_MM= DESTDIR="$STAGE" install_bin install_include install_lib
  # jemalloc.sh preloads the library to replace malloc(), which the prefixed
  # library does not do; jeprof reads heap profiles, which are not built in.
  rm -f "$STAGE$PREFIX/bin/jemalloc.sh" "$STAGE$PREFIX/bin/jeprof"
  if [ -f "$S/doc/jemalloc.3" ]; then install -Dm644 "$S/doc/jemalloc.3" "$STAGE$PREFIX/share/man/man3/jemalloc.3"; fi
  install -Dm644 "$S/COPYING" "$STAGE$PREFIX/share/licenses/jemalloc/COPYING"
}
