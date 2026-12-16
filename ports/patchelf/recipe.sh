# patchelf: modifies ELF executables and shared libraries after they were
# linked -- the dynamic loader (PT_INTERP), RPATH/RUNPATH (set, add, shrink,
# remove), DT_NEEDED entries (add, remove, replace), DT_SONAME, and more;
# unlike chrpath it can make a path longer than the one stored in the file.
# Built for the target: it edits QNX programs and libraries on QNX.
# patches/: three changes from the QNX port of 0.19.3
# (github.com/qnx-ports/patchelf), so that what patchelf writes on QNX is
# what QNX's loader accepts.
VERSION=0.19.3; GIT=https://github.com/NixOS/patchelf.git; REF=0.19.3
DEPS=""
# The Autotools build, not the CMake one: the CMake files leave the version
# out of PACKAGE_STRING ("patchelf --version" would print no number).
# The git tag has no configure script; qnxbuild generates it (autoreconf).
BUILDSYS=autotools
# Only the program: the tests directory builds its test programs with the
# build machine in mind ("make check" material, not installed).
do_build() { make -C "$B/src" -j"$(nproc)"; }
# The program, its manual page, README.md and the zsh completion file.
do_install() {
  make -C "$B/src" DESTDIR="$STAGE" install
  make -C "$B" DESTDIR="$STAGE" install-man install-docDATA install-dist_zshcompletionDATA
}
