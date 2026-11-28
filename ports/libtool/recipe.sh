VERSION=2.6.2
TARBALL=https://ftp.gnu.org/gnu/libtool/libtool-2.6.2.tar.gz
SHA256=24adb3aa9ae035c70faba344af57d73215eb89281045af6c7ccd307751f8b0bf
BUILDSYS=autotools
# Only libltdl is useful on the target; the m4 macros and the wrapper script are
# build-machine tools and already present on this host.
SUBDIR=libltdl
CONF_ARGS_EXTRA=( --enable-shared --disable-static --enable-ltdl-install )
