# rabbitmq-c: <what it is, in one line>. Ported by request; see ports/rabbitmq-c/README.md.
# <why it is built the way it is: options, what is left out and why>
VERSION=0.18.1; GIT=https://github.com/alanxz/rabbitmq-c.git; REF=v0.18.1
DEPS=""            # components it needs first (ports/<name>), space separated
BUILDSYS=cmake
CMAKE_ARGS_EXTRA=( -DBUILD_TESTING=OFF )
