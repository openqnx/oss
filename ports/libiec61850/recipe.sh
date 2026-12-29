# libiec61850: IEC 61850 for substation and power utility automation -- an
# MMS client and server (data model, data sets, reporting, control, setting
# groups, file services, logging API), GOOSE and Sampled Values publishers
# and subscribers, and an SNTP client, in C.
#
# Built: libiec61850 (shared and static), libhal (the platform layer, static)
# and the headers in include/libiec61850.
# The platform layer for QNX is the BSD socket and BPF Ethernet code with
# the POSIX thread, time and file sources (patch 0001).
# Left out:
# - TLS (and with it R-GOOSE/R-SMV): the library supports Mbed TLS 2.28 and
#   3.6 from a source tree in third_party/, or one exact OpenSSL release
#   unpacked under dependencies/; ports/mbedtls is 4.x, whose API the TLS
#   layer does not know.
# - the SQLite log storage driver (needs the SQLite amalgamation in
#   third_party/sqlite); the logging API takes an application's own storage.
# - the examples (not installed by upstream), the Python and .NET bindings.
VERSION=1.6.3; GIT=https://github.com/mz-automation/libiec61850.git; REF=v1.6.3
BUILDSYS=cmake
CMAKE_ARGS_EXTRA=( -DBUILD_EXAMPLES=OFF -DBUILD_TESTS=OFF -DBUILD_PYTHON_BINDINGS=OFF )
