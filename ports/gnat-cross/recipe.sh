# gnat-cross: GNAT (the GCC Ada compiler) 14.3.0 as a cross compiler for QNX SDP 8.0,
# aarch64le and x86_64 targets, running on Linux x86_64. A build-machine tool (a
# hosttools/ tarball), not a target package: qnxbuild never builds it for a target.
#
# GCC carries the QNX Ada run-time since GCC 8 but no 64-bit QNX compiler target;
# patches 0001/0002 (aarch64) and 0006/0007 (x86_64) add them, with the specs and
# predefined macros of the SDP's own gcc 12.2, 0009 uses QNX's <stddef.h>, 0010 the POSIX code of three C files, and 0003-0005 and 0008 fit the Ada
# run-time to QNX 8 (64-bit struct layouts, alternate signal stack, x86_64 units).
# Programs link libgnat/libgnarl statically by default; -bargs -shared uses the
# shared ones (packaged as gnat-runtime) and QNX's own libgcc_s.so.1; add gnatmake -R
# so that no RPATH into the toolchain is written into the program.
#
# Install (Linux x86_64 with a QNX SDP 8.0; the programs need glibc 2.38 or newer and
# libgmp, libmpfr, libmpc, libzstd, which come with any GCC of the distribution): take the
# release file gnat-qnx-14.3.0-r2-linux-x86_64.tar.xz of this component, check its SHA-256,
# unpack it where it should live, then point it at your SDP and use it:
#   tar xJf gnat-qnx-14.3.0-r2-linux-x86_64.tar.xz -C <dir>
#   <dir>/gnat-qnx/setup.sh <SDP root>     # no argument: $QNX_SDP_ROOT
#   export PATH=<dir>/gnat-qnx/bin:$PATH
#   aarch64-unknown-nto-qnx8.0.0-gnatmake hello.adb    # or x86_64-pc-nto-qnx8.0.0-gnatmake
#   aarch64-unknown-nto-qnx8.0.0-gnatmake -R hello.adb -bargs -shared   # shared run-time (gnat-runtime)
# setup.sh links the SDP binutils (as, ld, ...) into the toolchain and makes the SDP's
# target/qnx each target's sysroot; run it again when the SDP moves.
# Build it yourself (a clean Ubuntu 24.04 container, as root; GNAT 14 comes from apt):
#   files/build-gnat.sh gcc-14.3.0.tar.xz patches/ <SDP root> <out-dir>
#   # -> <out-dir>/gnat-qnx-14.3.0-r2-linux-x86_64.tar.xz (prefix gnat-qnx/, stripped, both targets)
# The gnat-runtime build unpacks this file into hosttools/gnat-qnx when it is in dist/.
VERSION=14.3.0
TARBALL=https://ftp.gnu.org/gnu/gcc/gcc-14.3.0/gcc-14.3.0.tar.xz
SHA256=e0dc77297625631ac8e50fa92fffefe899a4eb702592da5c32ef04e2293aca3a
BUILDSYS=custom
# a build-machine tool: no QNX target build (see above)
ARCHES_SUPPORTED="host"
GNAT_PREFIX="$WS/hosttools/gnat-qnx"
do_build() { :; }
do_install() { :; }
