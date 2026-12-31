# mc: GNU Midnight Commander, the two-panel file manager with its editor
# (mcedit), viewer (mcview) and diff viewer (mcdiff); archives and FTP/SFTP
# servers open like directories.
# Tags on GitHub mix old release names in; releases are published on
# ftp.midnight-commander.org.
VERSION=4.8.33
TARBALL=http://ftp.midnight-commander.org/mc-4.8.33.tar.xz
SHA256=cae149d42f844e5185d8c81d7db3913a8fa214c65f852200a9d896b468af164c
DEPS="glib gettext ncurses libssh2"
# file: mc asks it for the type of a file when the name does not tell; diffutils:
# mcdiff runs diff.
RUNTIME_DEPS="file diffutils"
BUILDSYS=autotools
# configure stops where it finds no function that lists the mounted file
# systems (gnulib's check, made for df); mc gets by without, see patches/0001.
# ext2 file attributes need the ioctls of Linux; the library alone is not enough.
do_patch() {
  sed -i 's/as_fn_error $? "could not determine how to read list of mounted file systems" "$LINENO" 5/:/' "$SRCROOT/configure"
  sed -i 's/found_ext2fs=yes/found_ext2fs=no/' "$SRCROOT/configure"
  ! grep -q 'as_fn_error.*list of mounted file systems' "$SRCROOT/configure"
}
# regcomp() is in libregex. The interpreters of the archive scripts are those
# of the target, not the ones found on the build machine; PERL_FOR_BUILD stays
# the build machine's. The options of file(1) are those of the file package.
# --disable-configure-args: they hold directories of the build machine.
CONF_ENV=( LIBS="-lregex" ac_cv_path_PERL="$PREFIX/bin/perl" ac_cv_path_PYTHON="$PREFIX/bin/python3" ac_cv_path_RUBY="$PREFIX/bin/ruby"
           mc_cv_file_z=yes mc_cv_file_b=yes mc_cv_file_L=yes mc_cv_file_S=yes )
CONF_ARGS_EXTRA=( --sysconfdir="$PREFIX/etc" --with-screen=ncurses --disable-nls --disable-configure-args --without-x --with-search-engine=glib
                  --with-subshell --enable-vfs-sftp --disable-doxygen-doc --disable-static )
