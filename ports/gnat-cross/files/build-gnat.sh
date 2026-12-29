#!/bin/bash
# build-gnat.sh -- build the GNAT cross toolchain for QNX 8.0 (host: Linux x86_64).
# Runs in a clean Ubuntu 24.04 build container as root (apt for GNAT 14).
#   build-gnat.sh <gcc-14.3.0.tar.xz> <patches-dir> <SDP root> <out-dir> [targets]
# targets: default "aarch64-unknown-nto-qnx8.0.0 x86_64-pc-nto-qnx8.0.0".
# Result: <out-dir>/gnat-qnx-14.3.0-r2-linux-x86_64.tar.xz -- prefix "gnat-qnx/": stripped
# host programs, target run-time (static and shared libgnat/libgnarl), no libgcc_s
# (QNX ships libgcc_s.so.1), links bin/<target>-{as,ld,...} and <target>/bin/*
# to the SDP binutils and <target-dir>/sysroot to the SDP (re-point them with setup.sh).
set -eo pipefail
TB=${1:?gcc tarball}; PD=${2:?patches dir}; SDP=${3:?SDP root}; OUT=${4:?out dir}
TARGETS=${5:-"aarch64-unknown-nto-qnx8.0.0 x86_64-pc-nto-qnx8.0.0"}
J=${JOBS:-8}; V=14.3.0; P=/opt/gnat-qnx; SRC=/usr/src/gcc-$V
log() { echo "[$(date +%H:%M:%S)] $*"; }
export DEBIAN_FRONTEND=noninteractive
dpkg -s gnat-14 g++-14 libgmp-dev libmpfr-dev libmpc-dev flex bison texinfo >/dev/null 2>&1 || { apt-get update -qq >/dev/null
  apt-get install -y -qq gnat-14 g++-14 libgmp-dev libmpfr-dev libmpc-dev flex bison texinfo >/dev/null; }
# gcc/ada calls gnatmake, gnatls, gnatbind unversioned: point them (and gcc) at GNAT 14,
# the native GNAT of the same major version that a cross GNAT must be built with.
HB=/usr/src/hostbin; mkdir -p $HB
for t in gcc g++ cpp gnat gnatmake gnatls gnatbind gnatlink gnatprep gnatchop gnatclean gnatkr gnatname; do
  [ -x /usr/bin/$t-14 ] && ln -sf /usr/bin/$t-14 $HB/$t
done
export PATH=$HB:$P/bin:$PATH
# QNX libc has __stack_chk_fail/__stack_chk_guard: no libssp (as the SDP compilers)
export gcc_cv_libc_provides_ssp=yes
log "source + patches"
rm -rf $SRC /usr/src/build-* $P; mkdir -p /usr/src $P/bin
tar xf "$TB" -C /usr/src
for p in "$PD"/*.patch; do echo "  $(basename $p)"; patch -d $SRC -p1 -s < "$p"; done
for T in $TARGETS; do
  case $T in aarch64*) TD=aarch64le ;; x86_64*) TD=x86_64 ;; *) echo "unknown target $T"; exit 1 ;; esac
  B=/usr/src/build-$T; mkdir -p $B $P/$T/bin
  for t in as ld ld.bfd ar nm ranlib objdump objcopy strip readelf; do
    ln -sf $SDP/host/linux/x86_64/usr/bin/$T-$t $P/bin/$T-$t
    ln -sf $SDP/host/linux/x86_64/usr/bin/$T-$t $P/$T/bin/$t
  done
  ln -sfn $SDP/target/qnx $P/$T/sysroot
  # No build path in the objects: source and build directories map to neutral names.
  PM="-ffile-prefix-map=$SRC=gcc-$V -ffile-prefix-map=$B=gcc-build"
  log "$T: configure"
  ( cd $B && CC=gcc-14 CXX=g++-14 GNATMAKE=gnatmake-14 GNATBIND=gnatbind-14 GNATLINK=gnatlink-14 \
    CFLAGS="-g -O2 $PM" CXXFLAGS="-g -O2 $PM" CFLAGS_FOR_TARGET="-g -O2 $PM" ADAFLAGS_FOR_TARGET="$PM" \
    $SRC/configure --target=$T --prefix=$P --with-sysroot=$P/$T/sysroot \
      --enable-languages=c,ada --enable-shared --enable-threads=posix --disable-multilib \
      --disable-nls --disable-bootstrap --enable-default-pie --enable-default-ssp --with-gnu-as --with-gnu-ld \
      --disable-libssp --disable-libquadmath --disable-libgomp --disable-libatomic \
      --disable-libsanitizer --disable-libitm --disable-libvtv --disable-libstdcxx \
      --with-pkgversion="openqnx-oss GNAT cross for QNX 8.0" > $OUT/configure-$T.log 2>&1 )
  log "$T: make -j$J"
  make -C $B -j$J > $OUT/make-$T.log 2>&1 || { log "$T: make FAILED"; grep -n -E "error:|Error [0-9]" $OUT/make-$T.log | tail -8; exit 1; }
  log "$T: make install-strip"
  make -C $B install-strip > $OUT/install-$T.log 2>&1 || { log "$T: install FAILED"; tail -30 $OUT/install-$T.log; exit 1; }
  # QNX ships libgcc_s.so.1 (/lib): never a second copy of that soname. Programs and the
  # shared Ada run-time link against the SDP's (found through the sysroot).
  find $P -name 'libgcc_s*' -path "*$T*" -print -delete
  # Target libraries: no debug sections (install-strip only strips host programs)
  find $P/lib/gcc/$T $P/$T/lib* -type f \( -name '*.a' -o -name '*.so*' -o -name '*.o' \) 2>/dev/null \
    | while read -r f; do $T-strip --strip-debug "$f" 2>/dev/null || true; done
done
log "tarball"
cp "$(dirname "$0")/setup.sh" $P/setup.sh
cd /opt && tar cJf $OUT/gnat-qnx-$V-r2-linux-x86_64.tar.xz gnat-qnx
log "done"; ls -la $OUT
