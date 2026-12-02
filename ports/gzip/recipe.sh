# GNU gzip. The SDP has its own gzip; this one installs in
# /usr/local/bin with the helper scripts (zgrep, zdiff, zless, zmore, ...).
VERSION=1.15
TARBALL=https://ftp.gnu.org/gnu/gzip/gzip-1.15.tar.xz
SHA256=9aa0cc780dec156b8282844833b342ab7cb08c25d2cd9a1869cdd0df31deff48
DEPS=""
BUILDSYS=autotools

# gunzip, zcat, zgrep and the other helpers are installed as #!/bin/bash
# scripts (configure's SHELL); a QNX target has no /bin/bash. They are POSIX
# sh scripts: run them with /bin/sh (hazard 105).
do_install() {
  make -C "$B" DESTDIR="$STAGE" install || return 1
  local f
  for f in gunzip gzexe uncompress zcat zcmp zdiff zegrep zfgrep zforce zgrep zless zmore znew; do
    sed -i '1s|^#!.*|#!/bin/sh|' "$STAGE$PREFIX/bin/$f" || return 1
  done
}
# zgrep and the other helpers call the grep that configure found on the build
# host by its full path (/usr/bin/grep); a target has it elsewhere. Let them
# find grep in PATH.
CONF_ENV=( ac_cv_path_GREP=grep )
