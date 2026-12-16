VERSION=2.1; GIT=https://github.com/danfis/libccd.git; REF=v2.1
CMAKE_ARGS_EXTRA=( -DBUILD_SHARED_LIBS=ON -DENABLE_DOUBLE_PRECISION=ON -DBUILD_DOCUMENTATION=OFF )
# libccd links the libm find_library() found, by its absolute path -- the
# build machine's link sysroot (<workspace>/stage/<arch>/linkroot/<arch>/lib/
# libm.so) -- and its exported CMake target repeats that path. A consumer on
# another machine (fcl's tests: "ninja: error: '.../libm.so', needed by
# 'bin/test_fcl', missing") or on a target has no such file. Name the
# library instead ("m", i.e. -lm): the same libm, wherever the toolchain is.
do_install() {
  DESTDIR="$STAGE" cmake --install "$B"
  local f
  for f in "$STAGE$PREFIX"/lib/ccd/ccd-targets*.cmake; do
    [ -f "$f" ] && sed -i -E 's#[^";]*/linkroot/[^/";]+/(usr/)?lib/libm\.so([";])#m\2#g' "$f"
  done; return 0
}
