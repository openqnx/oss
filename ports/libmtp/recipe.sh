# libmtp: <what it is, in one line>. Ported by request; see ports/libmtp/README.md.
# <why it is built the way it is: options, what is left out and why>
VERSION=1.1.23; GIT=https://github.com/libmtp/libmtp.git; REF=v1.1.23
DEPS="libusb libgcrypt libiconv"
BUILDSYS=autotools
CONF_ARGS_EXTRA=( --disable-static )
