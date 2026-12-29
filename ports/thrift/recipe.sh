# Apache Thrift: an interface definition language and RPC framework -- the
# compiler (thrift) turns a .thrift file into client, server and data type
# code, and the C++ run-time library (libthrift) carries the protocols
# (binary, compact, JSON), the transports (socket, TLS, framed, buffered,
# zlib, memory, file) and the servers the generated code uses. Apache
# Parquet's file metadata is Thrift's compact protocol, which is what Apache
# Arrow links libthrift for.
# The C++ library with its zlib (libthriftz) and libevent (libthriftnb:
# the non-blocking server) companions and the compiler, which generates the
# code for every language it knows; the other languages' run-time libraries
# are not built.
VERSION=0.25.0; GIT=https://github.com/apache/thrift.git; REF=v0.25.0
DEPS="boost openssl zlib libevent"
# The compiler's CMake file passes --file-prefix-map to bison, an option of
# bison 3.7 and later; the SDP's host tools, first in the search path, have
# bison 3.4. The build machine's own bison is named instead.
CMAKE_ARGS_EXTRA=(
  -DBISON_EXECUTABLE=/usr/bin/bison
  -DBUILD_SHARED_LIBS=ON
  -DBUILD_COMPILER=ON -DBUILD_LIBRARIES=ON
  # The tests and tutorials run the compiler that is being built.
  -DBUILD_TESTING=OFF -DBUILD_TUTORIALS=OFF
  -DWITH_CPP=ON -DWITH_ZLIB=ON -DWITH_LIBEVENT=ON -DWITH_OPENSSL=ON
  -DWITH_C_GLIB=OFF -DWITH_JAVA=OFF -DWITH_JAVASCRIPT=OFF -DWITH_NODEJS=OFF
  -DWITH_PYTHON=OFF -DWITH_QT5=OFF
)
