# nats-c: C client library for the NATS messaging system.
VERSION=3.15.0; GIT=https://github.com/nats-io/nats.c.git; REF=v3.15.0
DEPS=""
BUILDSYS=cmake
CMAKE_ARGS_EXTRA=( -DBUILD_TESTING=OFF )
