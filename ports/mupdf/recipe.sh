# mupdf: PDF, XPS and EPUB library and tools (mutool, muraster). Ported by request; see ports/mupdf/README.md.
# Static library and command-line tools with mupdf's own bundled third-party code (its default);
# no X11/OpenGL viewers, no -pipe (patch 0001), OS=QNX so no host-specific branch is taken;
# HAVE_STDINT_H: the ICC header otherwise wants the BSD u_int8_t types QNX does not declare.
# PTHREAD_LIBS empty: threads are in libc on QNX, there is no libpthread.
VERSION=1.28.7; GIT=https://github.com/ArtifexSoftware/mupdf.git; REF=1.28.7
DEPS=""            # components it needs first (ports/<name>), space separated
BUILDSYS=custom
# a function, so the per-architecture variables are read when it runs
_mumake() { make -C "$S" OS=QNX PIPE= HAVE_X11=no HAVE_GLUT=no HAVE_WAYLAND=no HAVE_LIBCRYPTO=no build=release shared=no verbose=yes OUT="$B/out" XCFLAGS="-DHAVE_STDINT_H" PTHREAD_LIBS= \
  CC="qcc -V$QCC_TARGET -D_QNX_SOURCE" CXX="q++ -V${QCC_TARGET}_cxx -D_QNX_SOURCE" AR="$QNX_HOST/usr/bin/nto${QNX_CPU}-ar" "$@"; }
do_build() { _mumake -j"$(nproc)"; }
do_install() { _mumake prefix="$PREFIX" DESTDIR="$STAGE" install; }
