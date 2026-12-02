# GNU sed. The SDP has its own sed; this one installs in
# /usr/local/bin and offers the GNU extensions scripts written on Linux
# expect (-i, -E, -z, \+ \? \|, the e/F/W/z commands).
VERSION=4.10
TARBALL=https://ftp.gnu.org/gnu/sed/sed-4.10.tar.xz
SHA256=b8e72182b2ec96a3574e2998c47b7aaa64cc20ce000d8e9ac313cc07cecf28c7
DEPS=""
BUILDSYS=autotools
CONF_ARGS_EXTRA=( --disable-nls --without-selinux --disable-acl )
# A cross build cannot run gnulib's getcwd() probes and then replaces getcwd()
# with an implementation that walks ".." with openat(), which QNX refuses
# (ENOTDIR): every relative name failed with "Not a directory". QNX's own
# getcwd() is fine, getcwd(NULL, 0) included (hazard 102).
CONF_ENV=( gl_cv_func_getcwd_null=yes gl_cv_func_getcwd_path_max=yes )
