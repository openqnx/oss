# stress-ng: loads CPUs, caches, memory, file systems, IPC and system calls,
# and counts the work done ("stress-ng --cpu 0 --metrics -t 60"). Upstream
# supports QNX 8 cross builds with the GCC driver.
# Stressors QNX has no system call for are listed as not implemented.
VERSION=0.22.03; GIT=https://github.com/ColinIanKing/stress-ng.git; REF=V0.22.03
DEPS="zlib"
RUNTIME_DEPS="zlib"
BUILDSYS=custom
# Its configuration step takes every library a test program links with. Only
# zlib is wanted: its header and library alone are put on the search path,
# and the libraries that the SDP or another component would supply are
# emptied, which is upstream's way to leave one out.
# The Makefile records the compiler flags in the program (--buildinfo); they
# name the build machine's directories, so plain ones are recorded.
# C11 instead of C99: the SDP declares aligned_alloc() only there, and without
# a declaration its result was cut to 32 bits.
# epoll is in a library of its own (libepoll), which nothing else names.
do_build() {
  local bin="$QNX_HOST/usr/bin" l none=()
  cp -a "$S/." "$B/" && cd "$B" && mkdir -p dep/include dep/lib || return 1
  cp -L "$STAGE$PREFIX/include/zlib.h" "$STAGE$PREFIX/include/zconf.h" dep/include/ || return 1
  ln -sfn "$STAGE$PREFIX/lib/libz.so" dep/lib/libz.so || return 1
  sed -i -e "s|-DHAVE_CFLAGS='\"\$(CFLAGS)\"'|-DHAVE_CFLAGS='\"-O2\"'|" \
         -e "s|-DHAVE_LDFLAGS='\"\$(LDFLAGS)\"'|-DHAVE_LDFLAGS='\"\"'|" Makefile || return 1
  sed -i 's|:= $(CFLAGS) -std=gnu99|:= $(CFLAGS) -std=gnu11|' Makefile && grep -q 'std=gnu11' Makefile || return 1
  for l in ACL AIO APPARMOR BSD EGL GBM GLES2 GMP IPSEC_MB JPEG JUDY KMOD LZMA MD MPFR NL GENL SCTP XXHASH; do none+=("LIB_$l="); done
  CFLAGS="-D_QNX_SOURCE -I$B/dep/include $QNX_PREFIX_MAP_FLAGS" LDFLAGS="-L$B/dep/lib -lepoll" \
  make -j"$(nproc)" stress-ng CC="$bin/$QNX_TRIPLE-gcc" CXX="$bin/$QNX_TRIPLE-g++" \
    OBJDUMP="$bin/nto$QNX_CPU-objdump" READELF="$bin/nto$QNX_CPU-readelf" "${none[@]}"
}
do_install() {
  install -Dm755 "$B/stress-ng" "$STAGE$PREFIX/bin/stress-ng" || return 1
  install -Dm644 "$B/stress-ng.1" "$STAGE$PREFIX/share/man/man1/stress-ng.1" || return 1
  install -Dm644 "$B/bash-completion/stress-ng" "$STAGE$PREFIX/share/bash-completion/completions/stress-ng" || return 1
  install -d "$STAGE$PREFIX/share/stress-ng/example-jobs" && \
  install -m644 "$B"/example-jobs/*.job "$STAGE$PREFIX/share/stress-ng/example-jobs/"
}
