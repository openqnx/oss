# libimobiledevice: library and tools to talk to iPhone/iPad devices over USB or network (via usbmuxd). Ported by request; see ports/libimobiledevice/README.md.
# No Python bindings (Cython).
VERSION=1.4.0; GIT=https://github.com/libimobiledevice/libimobiledevice.git; REF=1.4.0
DEPS="readline ncurses libplist libimobiledevice-glue libusbmuxd libtatsu openssl"            # components it needs first (ports/<name>), space separated
BUILDSYS=autotools
CONF_ARGS_EXTRA=( --disable-static --without-cython )
