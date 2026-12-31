# libimobiledevice-glue: shared helpers of the libimobiledevice libraries (sockets, threads, string and plist utilities, OPACK/TLV encoders). Ported by request; see ports/libimobiledevice-glue/README.md.
# Shared library only (--disable-static), as the other libimobiledevice
# components link it.
VERSION=1.3.3; GIT=https://github.com/libimobiledevice/libimobiledevice-glue.git; REF=1.3.3
DEPS="libplist"            # property lists: the glue library reads and writes them
BUILDSYS=autotools
CONF_ARGS_EXTRA=( --disable-static )
