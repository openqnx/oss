# libmtp: access to MTP devices (phones, media players) over USB, with its mtp-* programs.
VERSION=1.1.23; GIT=https://github.com/libmtp/libmtp.git; REF=v1.1.23
DEPS="libusb libgcrypt libiconv"
BUILDSYS=autotools
CONF_ARGS_EXTRA=( --disable-static )
