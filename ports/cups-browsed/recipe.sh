# cups-browsed: the daemon that browses for remote printers and CUPS queues
# and creates local queues for them (with the implicitclass backend for
# printer clusters). A project of its own since cups-filters 2.0 (it was
# part of the cups-filters 1.28 component); builds on libcupsfilters and
# libppd.
VERSION=2.1.1
TARBALL=https://github.com/OpenPrinting/cups-browsed/releases/download/2.1.1/cups-browsed-2.1.1.tar.xz
SHA256=d185169a74e6a5731b6bd74cba8d269f34e5c71cb71ef1841f2fa91637ba1d58
BUILDSYS=autotools
DEPS="cups libcupsfilters libppd glib"
RUNTIME_DEPS="cups"
# files that cups-filters 1.x carried itself: take them over when it is still installed
REPLACES="cups-filters<2"
# Off, as in the cups-filters 1.28 port: Avahi (the avahi component has no
# avahi-glib), NLS, the init script. Without DNS-SD cups-browsed finds
# printers only by polling the CUPS servers its configuration names
# (BrowsePoll); 2.x no longer has the legacy CUPS browsing protocol.
CONF_ARGS_EXTRA=( --disable-avahi --disable-nls --without-rcdir
                  --with-cups-config="$STAGE$PREFIX/bin/cups-config" )
# DT_RPATH $PREFIX/lib and the 8 MiB main stack: see ports/cups-filters (the
# implicitclass backend is started by cupsd with a clean environment).
LDFLAGS_APPEND="-Wl,-rpath,$PREFIX/lib -Wl,--disable-new-dtags -Wl,-z,stack-size=8388608 -Wl,-z,noexecstack"
