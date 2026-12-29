# aws-crt-cpp v0.44.9 pins v1.7.16 as its submodule; v1.7.17 is the release
# after it (fixes, and new functions only: the same soname).
VERSION=1.7.17; GIT=https://github.com/aws/s2n-tls.git; REF=v1.7.17
DEPS="openssl"
CMAKE_ARGS_EXTRA=( -DBUILD_SHARED_LIBS=ON -DUNSAFE_TREAT_WARNINGS_AS_ERRORS=OFF -DBUILD_TESTING=OFF )
