# libconfuse: a parser for configuration files with sections, lists and
# typed values (bmon reads its configuration with it).
VERSION=3.4
TARBALL=https://github.com/libconfuse/libconfuse/releases/download/v3.4/confuse-3.4.tar.gz
SHA256=d98a793f4cafc1b3c18e2509ba54f6cb9ac6291b181bcda152dc987cb78f43ec
BUILDSYS=autotools
CONF_ARGS_EXTRA=( --enable-shared --disable-static --disable-nls --disable-examples )
# The replacement for fmemopen() keeps a name of its own: a program that asks
# whether the system has fmemopen() must not find it in this library.
CFLAGS_APPEND="-Dfmemopen=cfg_fmemopen"
