# mariadb-connector-c: the client library for MariaDB and MySQL servers
# (libmariadb, the mysql_* C API: connections over TCP, UNIX sockets and TLS,
# prepared statements, the non-blocking API, dynamic columns, the binary-log
# replication API), its authentication, compression and I/O plugins, and
# mariadb_config. LGPL-2.1-or-later, with the scramble code of ma_password.c
# under the PHP License 3.0 and the GSSAPI plugin under BSD-2-Clause.
VERSION=3.4.12; GIT=https://github.com/mariadb-corporation/mariadb-connector-c.git; REF=v3.4.12
# openssl: TLS and the sha256/caching_sha2/ed25519/parsec password plugins.
# zlib and zstd: protocol compression. curl: the remote_io plugin (LOAD DATA
# LOCAL INFILE from a URL).
DEPS="openssl zlib zstd curl krb5"
BUILDSYS=cmake
CMAKE_ARGS_EXTRA=(
  -DWITH_SSL=OPENSSL -DWITH_EXTERNAL_ZLIB=ON -DWITH_CURL=ON
  # The unit tests need a running server; the manual pages come from a
  # separate documentation checkout that is not fetched.
  -DWITH_UNIT_TESTS=OFF -DWITH_DOCS=OFF
  # The GSSAPI (Kerberos) authentication plugin: name the MIT Kerberos
  # libraries here, because the detection otherwise runs krb5-config, which
  # answers with the include and library directories of the target's
  # installation prefix and not of the staging tree.
  -DGSSAPI_FLAVOR=MIT -DGSSAPI_INCS= "-DGSSAPI_LIBS=gssapi_krb5;krb5;k5crypto;com_err"
  # The default layout puts the library in lib/mariadb, which is not on the
  # loader's search path: the library goes to lib, the plugins stay in
  # lib/mariadb/plugin (the directory compiled into the library).
  -DINSTALL_LIBDIR=lib -DINSTALL_PCDIR=lib/pkgconfig -DINSTALL_PLUGINDIR=lib/mariadb/plugin
  -DINSTALL_INCLUDEDIR=include/mariadb -DINSTALL_MANDIR=share/man
  # The "is this LibreSSL?" check runs a program, which a cross build cannot:
  # the answer is that the program does not print a LibreSSL version.
  -DLIBRESSL_RESULT=1 -DLIBRESSL_RESULT__TRYRUN_OUTPUT=
  # The default socket path of a server on the same machine.
  -DMARIADB_UNIX_ADDR=/tmp/mysql.sock
)
