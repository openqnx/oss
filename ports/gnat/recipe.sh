# gnat: GNAT, the GCC Ada compiler, 14.3.0, running on QNX itself: gcc (C and Ada), gnatmake,
# gnatbind, gnatlink, gnatls, gnatprep, gnatchop, ... and the static Ada run-time. The compiler
# is the one of ports/gnat-cross (same source, same patches), built to run on the target.
#
# It lives in its own directory, so that its "gcc" never hides another compiler:
#   export PATH=/usr/local/gnat/bin:$PATH        # then: gnatmake hello.adb, or gprbuild
# Assembler and linker are the binutils component's. As with the ported clang, QNX's own
# headers, C start files and link libraries are not in the package (they are under the SDP
# license): scripts/target-sysroot copies them from your SDP to /usr/local/qnx-sysroot.
#
# License: GPL-3.0-or-later; the run-time (libgnat, libgnarl, libgcc) has the GCC Runtime
# Library Exception 3.1, so programs compiled with it keep their own license.
VERSION=14.3.0
TARBALL=https://ftp.gnu.org/gnu/gcc/gcc-14.3.0/gcc-14.3.0.tar.xz
SHA256=e0dc77297625631ac8e50fa92fffefe899a4eb702592da5c32ef04e2293aca3a
BUILDSYS=custom
DEPS="gnat-runtime gprbuild gmp mpfr mpc libiconv zlib zstd"
# as and ld are run, not linked. A program links with the Ada run-time: the static one
# (the default) and libgcc.a are in this component's -dev package, as every *.a; the
# shared one (gnatbind -shared) is the gnat-runtime component's, which adalib/libgnat.so
# points to. Without them gnatmake and gprbuild stop at "cannot find -lgnat".
RUNTIME_DEPS="binutils gnat-runtime gnat-dev"
. "$WS/ports/gprbuild/files/ada-env.sh"
_GP="$PREFIX/gnat"

do_patch() {
  local p f
  # the target support of the cross compiler
  for p in "$WS"/ports/gnat-cross/patches/*.patch; do
    patch -d "$SRCROOT" -p1 -s < "$p" || { echo "!! $(basename "$p")"; return 1; }; done
  # The cross compiler reads an SDP tree (<sysroot>/<arch>/lib and .../usr/lib); on the target
  # everything is in <sysroot>/usr/lib (scripts/target-sysroot).
  for f in aarch64/aarch64-nto.h i386/x86_64-nto.h; do
    sed -i -E -e 's,"/(aarch64le|x86_64)/lib/","/lib/",; s,"/(aarch64le|x86_64)/usr/lib/","/usr/lib/",' \
      -e 's,-rpath-link %R/(aarch64le|x86_64)/lib:%R/(aarch64le|x86_64)/usr/lib,-rpath-link %R/usr/lib:'"$PREFIX/lib"',' \
      "$SRCROOT/gcc/config/$f" || return 1
    ! grep -nE '"[^"]*(aarch64le|x86_64)/(usr/)?lib' "$SRCROOT/gcc/config/$f" || { echo "!! $f: SDP paths left"; return 1; }
  done
  # sys/platform.h of QNX defines __SIZE_T and others, which GCC's own stddef.h takes for "size_t
  # is there already" and then declares none. Use QNX's stddef.h, as the SDP's own GCC does.
  f="$SRCROOT/gcc/ginclude/stddef.h"
  { printf '#ifdef __QNX__\n#include_next <stddef.h>\n#else\n'; cat "$f"; printf '#endif /* !__QNX__ */\n'; } > "$f.new" \
    && mv "$f.new" "$f" || return 1
  # the driver's -mcpu=native code is wanted on every aarch64 host, but listed by system
  sed -i 's/^  aarch64\*-\*-freebsd\* | aarch64/  aarch64*-*-nto* | &/; s/^  aarch64\*-\*-nto\* |   /  aarch64*-*-nto* | /' "$SRCROOT/gcc/config.host"
  grep -q '^  aarch64\*-\*-nto\* | aarch64\*-\*-freebsd' "$SRCROOT/gcc/config.host" || return 1
  # QNX's dl_iterate_phdr passes a pointer to const, and GCC 14 refuses the other callback type
  sed -i 's/^phdr_callback (struct dl_phdr_info \*info,/phdr_callback (const struct dl_phdr_info *info,/' "$SRCROOT/libbacktrace/elf.c"
  grep -q '^phdr_callback (const struct' "$SRCROOT/libbacktrace/elf.c" || return 1
}

# Three compilers: GNAT 14 of this machine for the generators (gen_il, xsnamest); the GNAT
# cross compiler for the Ada and C parts; the SDP's C++ compiler for the C++ parts (the GNAT
# cross toolchain has none).
_env() {
  ada_env nogpr && ada_host_env "$B/hostbin" || return 1
  mkdir -p "$B/hostbin"
  # unversioned gnat tools of this machine: Make-generated.in calls "gnatmake"
  # q++ takes the argument of "-include FILE", "-MF FILE" and "-MT FILE" for one more input file:
  # hand these to the preprocessor by -Wp. Links end with the libgcc of the cross compiler: its C
  # and Ada objects call __aarch64_* atomic helpers that the SDP's libgcc does not have.
  cat > "$B/hostbin/qnx-c++" <<EOF
#!/bin/bash
a=() link=("$ADA_CROSS/lib/gcc/$QNX_TRIPLE/$VERSION/libgcc.a")
while [ \$# -gt 0 ]; do
  case \$1 in -c|-S|-E|-M|-MM|-v|-V*|--version|-print*|-dump*) link=() ;; esac
  case \$1 in
    -include|-MT|-MQ) a+=("-Wp,\$1,\$2"); shift ;;
    -MF) a+=("-Wp,-MMD,\$2"); shift ;;
    -MMD) ;;
    -MP) a+=(-Wp,-MP) ;;
    -static-libstdc++|-static-libgcc) ;;  # QNX's C++ library is shared; q++ knows neither option
    *) a+=("\$1") ;;
  esac
  shift
done
exec q++ -V${QCC_TARGET}_cxx -D_QNX_SOURCE "\${a[@]}" "\${link[@]}"
EOF
  chmod +x "$B/hostbin/qnx-c++"
  export PATH="$B/hostbin:$PATH"
  # libiberty takes spawnve and spawnvpe for those of Cygwin and Windows (_P_NOWAITO, other
  # arguments); QNX's are different functions of the same names. Without them it uses fork and exec.
  export ac_cv_func_spawnve=no ac_cv_func_spawnvpe=no
}
# the flags of configure, once more for the Ada tools
_flags() {
  _M="$QNX_PREFIX_MAP_FLAGS -ffile-prefix-map=$S=gcc-$VERSION -ffile-prefix-map=$B=gcc-build"
  # -lsocket: libbacktrace calls sysctl
  _L="$(ada_ldflags) -lsocket"
}
do_configure() {
  rm -rf "$B"; mkdir -p "$B/hostbin" "$B/obj" && _env && cd "$B/obj" || return 1
  _flags
  # -include stddef.h: gmp.h asks only for size_t, which the stddef.h of the cross compiler does
  # not declare after a QNX header (see do_patch)
  local D="$STAGE_SYSROOT$PREFIX"
  env -u CPPFLAGS -u LDFLAGS \
    CC="$QNX_TRIPLE-gcc -D_QNX_SOURCE -include stddef.h" CXX="$B/hostbin/qnx-c++" CC_FOR_BUILD=gcc CXX_FOR_BUILD=g++ \
    CFLAGS="-O2 $_M" CXXFLAGS="-O2 $_M" ADAFLAGS="$_M" LDFLAGS="$_L" \
    "$S/configure" --build="$("$S/config.guess")" --host="$QNX_TRIPLE" --target="$QNX_TRIPLE" \
      --prefix="$_GP" --with-sysroot="$PREFIX/qnx-sysroot" --with-build-sysroot="$QNX_TARGET" \
      --enable-languages=c,ada --enable-shared --enable-threads=posix --disable-multilib --disable-nls \
      --disable-bootstrap --enable-default-pie --enable-default-ssp --with-gnu-as --with-gnu-ld \
      --disable-lto --disable-plugin --disable-libcc1 --disable-libssp --disable-libquadmath --disable-libgomp \
      --disable-libatomic --disable-libsanitizer --disable-libitm --disable-libvtv --disable-libstdcxx \
      --enable-checking=release --with-gmp="$D" --with-mpfr="$D" --with-mpc="$D" --with-system-zlib --with-zstd="$D" \
      --disable-rpath --with-stage1-ldflags= --with-boot-ldflags= --without-isl \
      --with-pkgversion="openqnx-oss GNAT for QNX 8.0"
}
do_build() {
  _env && _flags && cd "$B/obj" || return 1
  export gcc_cv_libc_provides_ssp=yes
  # selftests would run the target's compiler here
  make -k -j"$(nproc)" SELFTEST_TARGETS= all-gcc && make configure-gnattools \
    && make -C gnattools CC="$QNX_TRIPLE-gcc -D_QNX_SOURCE" CXX="$B/hostbin/qnx-c++" CFLAGS="-O2 $_M" \
         ADAFLAGS="-gnatpg -gnata $_M" LDFLAGS="$_L" gnattools-cross
}
do_install() {
  _env && cd "$B/obj" || return 1
  local X="$ADA_CROSS/lib/gcc/$QNX_TRIPLE/$VERSION" D="$STAGE$_GP" L t f
  L="$D/lib/gcc/$QNX_TRIPLE/$VERSION"
  # (the Ada library itself is not built here: ignore its missing install)
  make SELFTEST_TARGETS= DESTDIR="$STAGE" install-gcc || return 1
  for t in gnat gnatmake gnatbind gnatlink gnatls gnatprep gnatchop gnatclean gnatkr gnatname; do
    [ -x "$D/bin/$t" ] || install -m755 "gcc/$t" "$D/bin/$t" || return 1; done
  # the run-time of the cross compiler: same source, same target
  mkdir -p "$L" && cp -a "$X/adalib" "$X/adainclude" "$X"/crt*.o "$X"/libgcc*.a "$X/ada_target_properties" "$L/" || return 1
  # limits.h: this build does not see the system's and installs one that stops there; the cross
  # compiler's goes on to QNX's limits.h (PATH_MAX and others)
  cp "$X/include/limits.h" "$X/include/syslimits.h" "$L/include/" || return 1
  # the shared run-time is the gnat-runtime component's
  for f in "$L"/adalib/lib*.so; do
    t=$(basename "$f"); case $t in libgnat-*|libgnarl-*) ln -sfn "$PREFIX/lib/$t" "$f";; esac; done
  # assembler and linker: binutils
  mkdir -p "$D/$QNX_TRIPLE/bin"
  for t in as ld ld.bfd ar nm ranlib objdump objcopy strip readelf; do
    ln -sfn "$PREFIX/bin/$t" "$D/$QNX_TRIPLE/bin/$t"; done
  rm -rf "$D/share/info" "$D/share/man/man7" "$D/lib/gcc/$QNX_TRIPLE/$VERSION/install-tools" "$D/libexec/gcc/$QNX_TRIPLE/$VERSION/install-tools"
  ada_check_installed || return 1
  # no debug sections, as every other package
  find "$D/bin" "$D/libexec" -type f -perm -u+x | while read -r f; do "$QNX_TRIPLE-strip" "$f" 2>/dev/null || true; done
  install -Dm644 -t "$STAGE$PREFIX/share/doc/gnat" "$S/COPYING3" "$S/COPYING.RUNTIME"
}
