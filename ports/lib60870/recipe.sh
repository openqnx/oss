# lib60870-C: IEC 60870-5 telecontrol protocols in C -- IEC 60870-5-104
# (CS 104, over TCP/IP: client, server and redundancy groups) and IEC
# 60870-5-101 (CS 101, over serial lines: balanced and unbalanced master and
# slave), with the application layer's information objects and the file
# service. SCADA masters and RTUs speak it.
#
# Built: liblib60870 (upstream's library name; shared and static) and the
# headers in include/lib60870. The platform layer for QNX is the BSD socket
# code with the POSIX thread and time sources and the termios serial port
# (patch 0001).
# Left out: TLS and secure authentication (the library takes Mbed TLS 2.28
# or 3.6 from a source tree in dependencies/; ports/mbedtls is 4.x), the
# examples and the tests (neither is installed by upstream).
VERSION=2.4.1; GIT=https://github.com/mz-automation/lib60870.git; REF=v2.4.1
SUBDIR=lib60870-C
BUILDSYS=cmake
CMAKE_ARGS_EXTRA=( -DBUILD_EXAMPLES=OFF -DBUILD_TESTS=OFF )
