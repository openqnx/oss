# The release aws-crt-cpp v0.44.9 pins as its submodule, so the
# whole AWS C runtime is one consistent set.
VERSION=1.2.1; GIT=https://github.com/awslabs/aws-c-auth.git; REF=v1.2.1
DEPS="aws-c-http aws-c-sdkutils"
CMAKE_ARGS_EXTRA=( -DBUILD_SHARED_LIBS=ON -DCMAKE_PREFIX_PATH="$STAGE$PREFIX" -DAWS_WARNINGS_ARE_ERRORS=OFF  )
