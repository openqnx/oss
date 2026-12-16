# radare2: reverse engineering framework -- radare2 (r2) with analysis,
# disassembly and assembly for x86, Arm/AArch64, RISC-V, MIPS, PowerPC and
# more, ESIL emulation, binary formats (ELF, PE, Mach-O, DEX, wasm, QNX
# LMF, ...), hashing, searching and patching; the tools rabin2, rasm2,
# rax2, rahash2, radiff2, rafind2, ragg2, rarun2, rasign2, rafs2, ravc2,
# rapatch2, r2agent, r2pm, r2r, and the libr_* libraries (libr_core,
# libr_anal, libr_bin, ...) with their pkg-config files.
# The release archive (radare2-6.2.6.tar.xz) carries the Meson subprojects
# (sdb, capstone-v5 with radare2's capstone fixes, zydis, quickjs-ng): no
# download while building. GitHub's tag archive does not, and Meson would
# git clone them.
# Capstone is radare2's own copy (5.0.9 plus five fixes of its x86, Arm and
# SuperH decoders that the release of the capstone component lacks),
# linked into libr_arch: ports/capstone (libcapstone.so.5) is not used, so
# both can be installed (-Duse_sys_capstone=true would switch).
# zlib, lz4 and xxHash are the components' libraries, not the bundled ones.
# No native debugger: QNX has no ptrace() (<sys/ptrace.h>); debugging goes
# through /proc and devctl, which radare2 does not implement, and its
# meson.build would otherwise turn HAVE_PTRACE on for "qnx". The remote
# debug plugins (gdb://, QNX pdebug qnx://, ...) do not depend on it and
# stay. -Ddebugger=false is what the other platforms without ptrace get.
# The version: radare2 asks git (rev-list, describe, rev-parse) in its
# source directory, and src/radare2 is inside this workspace's repository,
# so it would report this repository's commit: the values are given.
# Cross build: radare2 generates its sdb databases by running sdb while
# building; patches/0001 makes Meson run a build-machine sdb, which
# do_configure builds from the bundled sdb subproject with the host
# compiler (as upstream's Makefile build does, shlr/Makefile sdb-host).
# Shared libraries only (the plugins are linked into them).
VERSION=6.2.6
TARBALL=https://github.com/radareorg/radare2/releases/download/6.2.6/radare2-6.2.6.tar.xz
SHA256=1a0e09c0f781337ae8cd3f4a1d295ac64344d0b019031f75755dbc8e246b9f8a
DEPS="zlib lz4 xxhash"
BUILDSYS=meson
MESON_ARGS_EXTRA=( --default-library=shared -Ddebugger=false -Dwant_ptrace_wrap=false
                   -Duse_sys_zlib=true -Duse_sys_lz4=true -Duse_sys_xxhash=true -Duse_sys_capstone=false
                   -Dr2_version_commit=0 -Dr2_gittap=$VERSION -Dr2_gittip=$VERSION )
do_configure() {
  local n="$B/qnx-native"
  # sdb for the build machine, from a copy of the subproject (the source
  # tree is shared by both architectures' builds); plain host compiler.
  rm -rf "$n" && mkdir -p "$n/bin" && cp -a "$S/subprojects/sdb" "$n/sdb" || return 1
  env -u CC -u CXX -u CFLAGS -u CXXFLAGS -u LDFLAGS -u CPPFLAGS -u AR -u RANLIB \
    make -C "$n/sdb/src" CC=gcc AR=ar RANLIB=ranlib CFLAGS="-O2 -DUSE_MMAN=0" bin || return 1
  cp "$n/sdb/src/sdb" "$n/bin/sdb" || return 1
  PATH="$n/bin:$PATH" \
  meson setup "$B" "$S" --cross-file "$QNX_MESON_DIR/meson-$arch.ini" \
    --native-file "$QNX_MESON_DIR/meson-native.ini" \
    --prefix="$PREFIX" --buildtype=release --default-library=both "${MESON_ARGS_EXTRA[@]}"
}
# The Makefile build links r2 to radare2; the Meson build does not.
do_install() {
  DESTDIR="$STAGE" ninja -C "$B" install || return 1
  ln -sf radare2 "$STAGE$PREFIX/bin/r2"
}
