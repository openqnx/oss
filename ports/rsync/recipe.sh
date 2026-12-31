VERSION=3.5.3
TARBALL=https://download.samba.org/pub/rsync/src/rsync-3.5.3.tar.gz
SHA256=5e7bf581746e89bceb8f07ee0737e8e507ce8502a939354a24da1411c4dc8446
DEPS="zstd lz4 xxhash openssl"
BUILDSYS=autotools
CONF_ARGS_EXTRA=( --disable-md2man --disable-debug --with-included-popt --with-included-zlib )
# makedev() takes three arguments on QNX (node, major, minor). configure finds
# that with a run test, which cannot execute when cross compiling and then
# defaults to "no"; give it the answer.
CONF_ENV=( rsync_cv_MAKEDEV_TAKES_3_ARGS=yes )
