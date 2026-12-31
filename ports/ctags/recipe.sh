# ctags: Universal Ctags, the maintained continuation of Exuberant Ctags:
# indexes the definitions in source files of some 150 languages for editors
# (vim, emacs, ...). readtags looks names up in the index; optscript is the
# interpreter of the language option files can use.
# emacs brings its own etags; this package does not install one ("ctags -e"
# writes the emacs format).
VERSION=6.2.1
# The release archive: it has the generated parsers and manual pages.
TARBALL=https://github.com/universal-ctags/ctags/releases/download/v6.2.1/universal-ctags-6.2.1.tar.gz
SHA256=2c63efe9e0e083dc50e6fdd8c5414781cc8873d8c8940cf553c01870ed962f8c
DEPS="libxml2 jansson libyaml pcre2 libiconv"
BUILDSYS=autotools
# seccomp (the sandbox of --_interactive) is Linux's. The directory for
# temporary files is otherwise taken from the environment of the build.
CONF_ARGS_EXTRA=( --disable-seccomp --enable-tmpdir=/tmp )
# libyaml is installed without a pkg-config file.
CONF_ENV=( CC_FOR_BUILD=gcc LIBYAML_LIBS=-lyaml LIBYAML_CFLAGS="-I$STAGE$PREFIX/include" )
