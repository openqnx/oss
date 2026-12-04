# nats-c: <what it is, in one line>. Ported by request; see ports/nats-c/README.md.
# <why it is built the way it is: options, what is left out and why>
VERSION=3.15.0; GIT=https://github.com/nats-io/nats.c.git; REF=v3.15.0
DEPS=""            # components it needs first (ports/<name>), space separated
BUILDSYS=cmake
CMAKE_ARGS_EXTRA=( -DBUILD_TESTING=OFF )
