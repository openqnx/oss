# Info-ZIP UnZip 6.0: lists, tests and extracts .zip archives (unzip,
# zipinfo, funzip, unzipsfx, zipgrep). The last Info-ZIP release, and the
# counterpart of the zip component.
VERSION=6.0
TARBALL=https://downloads.sourceforge.net/infozip/unzip60.tar.gz
SHA256=036d96991646d0449ed0aa952e4fbe21b476ce994abc276e49d30e686708bd37
DEPS=""
# 0001: the security and correctness fixes made since 2009, as Debian
# carries them.
# unix/Makefile "generic": unix/configure probes the compiler (compile and
# link tests only) and writes the flags; it builds in the source tree, so
# in a copy (src/ stays clean for scripts/mkpatch). Options as the
# distributions build it: large files and Zip64, UTF-8 names, no bzip2
# method. zipgrep is a POSIX sh script.
BUILDSYS=custom
UNZIP_DEFS="-DLARGE_FILE_SUPPORT -DZIP64_SUPPORT -DUNICODE_SUPPORT -DUNICODE_WCHAR -DUTF8_MAYBE_NATIVE -DNO_LCHMOD -DDATE_FORMAT=DF_YMD -DACORN_FTYPE_NFS -DWILD_STOP_AT_DIR -DNOMEMCPY"
do_build() {
  rm -rf "$B" && mkdir -p "$B" && cp -a "$S/." "$B/" || return 1
  make -C "$B" -f unix/Makefile generic CC="qcc -V$QCC_TARGET -D_QNX_SOURCE" CPP="$QNX_HOST/usr/bin/$QNX_TRIPLE-gcc -E" \
    LD="qcc -V$QCC_TARGET" IZ_BZIP2=/nonexistent LOCAL_UNZIP="-O2 $UNZIP_DEFS"
}
do_install() {
  make -C "$B" -f unix/Makefile install prefix="$STAGE$PREFIX" MANDIR="$STAGE$PREFIX/share/man/man1"
}
