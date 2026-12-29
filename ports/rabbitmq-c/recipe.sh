# rabbitmq-c: C client library for AMQP 0-9-1 brokers such as RabbitMQ.
VERSION=0.18.2; GIT=https://github.com/alanxz/rabbitmq-c.git; REF=v0.18.2
DEPS=""
BUILDSYS=cmake
CMAKE_ARGS_EXTRA=( -DBUILD_TESTING=OFF )
