# lnav: a viewer for log files in the terminal. It recognises the formats,
# merges several files by time, filters, colours, and answers SQL queries
# about the messages (SQLite).
VERSION=0.14.1
TARBALL=https://github.com/tstack/lnav/releases/download/v0.14.1/lnav-0.14.1.tar.gz
SHA256=870c896a6973e1e973007be1d66bba3aef23b2aa68411fb5cc85bb7dd21a7fb0
DEPS="pcre2 sqlite curl libarchive libunistring bzip2 zlib"
BUILDSYS=autotools
# --without-cargo: no Rust parts (queries written in PRQL).
# LIBCURL_CPPFLAGS comes before the directories of the bundled libraries: with
# the directory of all ports there, another version of fmt would be used.
# curl: the library named here, not what a curl-config of the build machine
# says; pcre2 likewise (it would add /usr/include). re2c: the generated
# scanners come with the release.
CONF_ENV=( LIBS="-lregex" LIBCURL=-lcurl LIBCURL_CPPFLAGS=-D_QNX_SOURCE _libcurl_config="$STAGE$PREFIX/bin/curl-config"
           ac_cv_path_CARGO_CMD= ac_cv_path_CXXBRIDGE= ac_cv_path_RE2C_CMD= ac_cv_path_WINDRES= )
# qcc does not take the options that write dependency files.
CONF_ARGS_EXTRA=( --disable-dependency-tracking --without-cargo --with-pcre2="$STAGE$PREFIX" --without-jemalloc --disable-system-paths --disable-static )
