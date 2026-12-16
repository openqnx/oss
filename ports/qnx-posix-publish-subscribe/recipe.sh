# qnx-posix-publish-subscribe: QNX's POSIX publish/subscribe service.
#
#   qpp                  the QNX POSIX PubSub Service: a resource manager
#                        (default mount point /dev/qpp, -m <path>) whose files
#                        are topics and signals. open()/read()/write()/poll()
#                        or echo and cat ("<file>?text") publish and subscribe;
#                        every file holds the value written last. With
#                        -c <catalog> it serves a COVESA VSS 3 signal catalog
#                        (value, .control and .metadata files); without -s,
#                        topics and directories are created at run time.
#   sample-message-publisher, sample-message-subscriber,
#   sample-signal-publisher, sample-signal-consumer
#                        upstream's examples of the binary interface
#   echo-actuator        connector that simulates actuation: it copies what
#                        is written to a signal's control file to the signal
#   playback-recorder, playback-connector, playback-tool
#                        record the events sent to qpp and replay them
#   etc/signal_framework/signal_catalog.json, robot_catalog.json
#                        sample signal catalogs for qpp -c, and the sample
#                        configurations of the connectors and playback tools
#
# qpp registers its mount point in the path space, which needs root (or the
# PROCMGR_AID_PATHSPACE ability); the mount point must not exist yet. Values
# live in memory only: nothing is kept across a restart of qpp.
#
# v1.1.0 is commit b5ca892f37464bea4ff88db3fdbbb2cc651da6a8.
VERSION=1.1.0; GIT=https://github.com/qnx/qnx-posix-publish-subscribe.git; REF=v1.1.0
# Upstream has two builds: QNX recursive makefiles (the top Makefile includes
# recurse.mk) and Meson, which its README gives for building on a QNX target.
# Meson is the one that fits here:
#  - it builds out of the source tree, with this workspace's cross file. The
#    recursive makefiles put their objects into variant directories inside the
#    source (qpp/nto/x86_64/o, qpp/nto/aarch64/o.le, ...), and both
#    architectures are built from one source tree here;
#  - the makefile tree also has build-machine variants (lib/libqpp/linux/x86_64,
#    lib/libplayback/linux/x86_64, playback/playback-tool/linux), which are no
#    part of a QNX package;
#  - "meson install" gives the bin/ and etc/signal_framework/ layout.
# The usage messages (the *.use files) are in both builds: Meson compiles them
# into each program's QNX_usage section with generate_use.py (python3 on the
# build machine), so "use qpp" works as well as "qpp -h".
BUILDSYS=meson
# meson.build asks for meson >= 1.10, newer than the build image's default
HOSTTOOLS_NEW=1
# No DEPS: the libraries are the SDP's own -- libjson (<sys/json.h>), libslog2
# (<sys/slog2.h>) and libsocket.
# json_libdir (patch 0001): the SDP's libjson is not the only library of that
# name. The libjson component of this workspace (another JSON parser) installs
# a libjson.so into the staging lib directory, which every link line here
# searches before the SDP's. QNX_TARGET_SDP is the SDP's target directory
# itself (QNX_TARGET is the link sysroot that has the staged libraries on top).
# On a target the same holds for the loader: qpp needs QNX's libjson.so.1, and
# a libjson.so.1 of another library that is found first keeps it from starting.
MESON_ARGS_EXTRA=( -Djson_libdir="$QNX_TARGET_SDP/$QNX_ARCH/lib" )
# The license text: upstream's LICENSE.md is Apache-2.0, while the notice at
# the top of its README, meson.build and source files was not updated to it.
do_install() {
  DESTDIR="$STAGE" ninja -C "$B" install || return 1
  install -Dm644 "$S/LICENSE.md" "$STAGE$PREFIX/share/licenses/qnx-posix-publish-subscribe/LICENSE.md"
}
