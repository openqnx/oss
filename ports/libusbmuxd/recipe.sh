# libusbmuxd: client library and tools (iproxy, inetcat) for usbmuxd, the daemon that multiplexes connections to iPhone/iPad devices over USB. Ported by request; see ports/libusbmuxd/README.md.
# Shared library only (--disable-static); it reaches usbmuxd over its Unix
# socket (or USBMUXD_SOCKET_ADDRESS).
VERSION=2.1.1; GIT=https://github.com/libimobiledevice/libusbmuxd.git; REF=2.1.1
DEPS="libplist libimobiledevice-glue"            # plist messages over the glue socket layer
BUILDSYS=autotools
CONF_ARGS_EXTRA=( --disable-static )
