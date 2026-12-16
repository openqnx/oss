VERSION=3.2.0; GIT=https://gitlab.com/lely_industries/lely-core.git; REF=v3.2.0
BUILDSYS=autotools
# CANopen stack. QNX has no SocketCAN, so the generic (non-socketcan) CAN
# backend is selected; the vehicle interface is bound at integration time.
# lely bundles a getopt replacement whose header declares optarg/optind/opterr/
# optopt as tentative definitions. Since GCC 10 the default is -fno-common, so
# every translation unit that includes it emits its own definition and the
# library fails to link with "multiple definition of optarg".
CFLAGS_APPEND="-fcommon"
CONF_ARGS_EXTRA=( --enable-shared --disable-static --disable-cython
                  --disable-python --disable-tools --disable-doc
                  --disable-tests --disable-daemon )
# The libraries link each other through libtool (.la), but the driver's
# LDFLAGS put -L$STAGE/usr/local/lib first, and ld searches every -L in
# command-line order: an older lely-core still in staging won. 3.2.0 built
# over 2.3.5 came out with liblely-can.so.1 and liblely-ev.so.3 needing
# liblely-util.so.2, liblely-io2.so.3 needing liblely-ev.so.2 and
# liblely-coapp.so.3 needing liblely-io2.so.2 and liblely-co.so.2, which no
# package has ("Could not load library liblely-util.so.2" on the target,
# 2026-12-12). Remove this component's own libraries from staging before
# make (install stages the new ones; configure does not need them).
do_build() {
  rm -f "$STAGE$PREFIX"/lib/liblely-*.so* "$STAGE$PREFIX"/lib/liblely-*.la
  make -C "$B" -j"$(nproc)"
}
