# aws-crt-cpp v0.44.9 pins v1.3.2 as its submodule; v1.3.3 is the patch
# release after it (two HTTP/2 client fixes, the same API and soname), so
# the AWS C runtime is still one consistent set.
VERSION=1.3.3; GIT=https://github.com/awslabs/aws-c-http.git; REF=v1.3.3
DEPS="aws-c-io aws-c-compression"
CMAKE_ARGS_EXTRA=( -DBUILD_SHARED_LIBS=ON -DCMAKE_PREFIX_PATH="$STAGE$PREFIX" -DAWS_WARNINGS_ARE_ERRORS=OFF  )
