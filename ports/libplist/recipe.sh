# libplist: <what it is, in one line>. Ported by request; see ports/libplist/README.md.
# <why it is built the way it is: options, what is left out and why>
VERSION=2.8.1; GIT=https://github.com/libimobiledevice/libplist.git; REF=2.8.1
DEPS=""            # components it needs first (ports/<name>), space separated
BUILDSYS=autotools
CONF_ARGS_EXTRA=( --disable-static )
