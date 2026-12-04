# openrc: a dependency-based service manager (init scripts with depend(),
# rc-service, rc-update, rc-status, start-stop-daemon, supervise-daemon), run
# on top of QNX's own startup. Ported by request; see ports/openrc/README.md.
# Carries QNX's own port (qnx-ports/openrc, the package oss.qnx.com ships) onto
# 0.64.4 as one patch. No Linux or BSD service scripts are installed (they
# manage /proc, devfs, mounts and kernel modules), and neither are openrc-init,
# fstabinfo and mountinfo: QNX starts from its own startup scripts and has no
# fstab. Under $PREFIX like every port: commands in bin and sbin, services and
# run levels in $PREFIX/etc (the run levels start empty), state in /run/openrc.
# No PAM, SELinux or audit (Linux only).
# openrc clears the environment before it runs a service; on QNX it keeps
# LD_LIBRARY_PATH (the patch), which /usr/local programs need for their libraries.
# The run-level directories start empty; a .keep in each (openrc skips dot
# files) keeps them in the package, which leaves out empty directories.
VERSION=0.64.4; GIT=https://github.com/OpenRC/openrc.git; REF=0.64.4
DEPS=""
BUILDSYS=meson
MESON_ARGS_EXTRA=( -Dbindir=bin -Dsbindir=sbin -Dsysconfdir="$PREFIX/etc" -Dpam=false -Dselinux=disabled -Daudit=disabled -Dbash-completions=false -Dzsh-completions=false -Dpkgconfig=true )
do_install() {
  DESTDIR="$STAGE" ninja -C "$B" install
  for r in boot default nonetwork shutdown sysinit; do : > "$STAGE$PREFIX/etc/runlevels/$r/.keep"; done
}
