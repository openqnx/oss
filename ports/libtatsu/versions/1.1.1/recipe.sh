# libtatsu: library for Apple's TSS (Tatsu signing server) requests, used by libimobiledevice. Ported by request; see ports/libtatsu/README.md.
# Plain autotools build, shared library only.
VERSION=1.1.1; GIT=https://github.com/libimobiledevice/libtatsu.git; REF=1.1.1
DEPS="libplist curl"            # components it needs first (ports/<name>), space separated
BUILDSYS=autotools
CONF_ARGS_EXTRA=( --disable-static )
