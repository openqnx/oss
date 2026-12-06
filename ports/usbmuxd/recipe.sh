# usbmuxd: USB multiplexing daemon that lets libimobiledevice reach iPhone/iPad devices over USB. Ported by request; see ports/usbmuxd/README.md.
# 1.1.1 is the last release (2020); patch 0001 lets it build against libplist 2.8.
# No udev rules or systemd unit (QNX has neither); preflight (pairing on plug-in) is kept.
VERSION=1.1.1; GIT=https://github.com/libimobiledevice/usbmuxd.git; REF=1.1.1
DEPS="libusb libplist libimobiledevice-glue libimobiledevice"            # components it needs first (ports/<name>), space separated
BUILDSYS=autotools
CONF_ARGS_EXTRA=( --disable-static --without-systemd --with-udevrulesdir=no )
CONF_ENV=( ac_cv_func_malloc_0_nonnull=yes ac_cv_func_realloc_0_nonnull=yes )
# ^ cross build: configure cannot run its malloc(0) probe, assumes the worst and then links
#   against rpl_malloc/rpl_realloc replacements nothing provides.
