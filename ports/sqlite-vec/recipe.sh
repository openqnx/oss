# sqlite-vec: vector search for SQLite -- the vec0 virtual table (KNN
# queries with "embedding MATCH ? AND k = N", L2 / cosine / L1 distance,
# float32, int8 and bit vectors, metadata columns, partition keys and
# auxiliary columns) and the vector SQL functions (vec_f32, vec_int8,
# vec_bit, vec_distance_*, vec_normalize, vec_slice, vec_quantize_*,
# vec_each, ...).
# Upstream builds with a Makefile that picks the host compiler and asks git
# for the commit; the source is one C file, so it is compiled here
# directly, as the Makefile's "loadable" and "static" targets do:
#  - lib/vec0.so, the loadable extension (sqlite3_load_extension(db,
#    ".../vec0", NULL) or ".load vec0" in the sqlite3 shell); it is a
#    module, not a library to link against, so it has no soname, as
#    upstream's;
#  - lib/libsqlite_vec0.a with include/sqlite-vec.h, for programs that link
#    it into themselves (-DSQLITE_CORE, sqlite3_vec_init() registered with
#    sqlite3_auto_extension()) against ports/sqlite's libsqlite3.so.8.
# sqlite-vec.h is made from sqlite-vec.h.tmpl as the Makefile does with
# envsubst; SQLITE_VEC_SOURCE (the git commit) is the tag's.
# No SIMD: upstream enables its AVX and NEON kernels only for macOS builds
# (Linux packages are built without them); the portable C kernels are used.
VERSION=0.1.9; GIT=https://github.com/asg017/sqlite-vec.git; REF=v0.1.9
DEPS="sqlite"
BUILDSYS=custom
do_configure() {
  sed -e "s/\${VERSION}/$VERSION/" -e "s/\${DATE}//" -e "s/\${SOURCE}/$REF/" \
      -e "s/\${VERSION_MAJOR}/${VERSION%%.*}/" -e "s/\${VERSION_MINOR}/$(echo "$VERSION" | cut -d. -f2)/" \
      -e "s/\${VERSION_PATCH}/$(echo "$VERSION" | cut -d. -f3)/" "$S/sqlite-vec.h.tmpl" > "$B/sqlite-vec.h"
}
do_build() {
  cd "$B" || return 1
  local CC="$QNX_HOST/usr/bin/qcc -V$QCC_TARGET"
  local CF="-O2 -fPIC -D_QNX_SOURCE -I$B -I$STAGE_SYSROOT$PREFIX/include $QNX_PREFIX_MAP_FLAGS"
  $CC $CF -shared -o vec0.so "$S/sqlite-vec.c" -lm || return 1
  $CC $CF -DSQLITE_CORE -DSQLITE_VEC_STATIC -c "$S/sqlite-vec.c" -o vec.o || return 1
  rm -f libsqlite_vec0.a && "$QNX_HOST/usr/bin/nto${QNX_CPU}-ar" rcs libsqlite_vec0.a vec.o
}
do_install() {
  install -d "$STAGE$PREFIX/lib" "$STAGE$PREFIX/include"
  install -m755 "$B/vec0.so" "$STAGE$PREFIX/lib/vec0.so" &&
  install -m644 "$B/libsqlite_vec0.a" "$STAGE$PREFIX/lib/" &&
  install -m644 "$B/sqlite-vec.h" "$STAGE$PREFIX/include/"
}
