# libplist: reads and writes Apple property lists (XML, binary, JSON,
# OpenStep), with a C++ interface; the base of the libimobiledevice libraries.
VERSION=2.9.1; GIT=https://github.com/libimobiledevice/libplist.git; REF=2.9.1
DEPS=""            # components it needs first (ports/<name>), space separated
BUILDSYS=autotools
CONF_ARGS_EXTRA=( --disable-static )
