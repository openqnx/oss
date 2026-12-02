# GNU cpio. The SDP has its own cpio; this one installs in
# /usr/local/bin (newc/crc formats as used for initramfs images, --no-absolute-filenames).
VERSION=2.15
TARBALL=https://ftp.gnu.org/gnu/cpio/cpio-2.15.tar.gz
SHA256=efa50ef983137eefc0a02fdb51509d624b5e3295c980aa127ceee4183455499e
DEPS=""
BUILDSYS=autotools
CONF_ARGS_EXTRA=( --disable-nls --disable-mt )
# 0001: makedev() takes three arguments on QNX.
# gnulib has no O_SEARCH on QNX and falls back to O_RDONLY, so it opens
# directories without O_DIRECTORY, and QNX then refuses fchdir()/openat() on
# such a descriptor with ENOTDIR ("Not a directory"; the same as in tar).
CFLAGS_APPEND="-DO_SEARCH=O_DIRECTORY"
# A cross build cannot run gnulib's getcwd() probes and then replaces getcwd()
# with an implementation that walks ".." with openat(), which QNX refuses
# (ENOTDIR): every relative name failed with "Not a directory". QNX's own
# getcwd() is fine, getcwd(NULL, 0) included (hazard 102).
CONF_ENV=( gl_cv_func_getcwd_null=yes gl_cv_func_getcwd_path_max=yes )
