# aws-crt-cpp v0.44.9 pins v1.1.4 as its submodule; v1.1.5 is the patch
# release after it (TLS error handling on macOS and Windows only: the
# sources built for QNX are the same), so the AWS C runtime is still one
# consistent set.
VERSION=1.1.5; GIT=https://github.com/awslabs/aws-c-io.git; REF=v1.1.5
DEPS="aws-c-common aws-c-cal s2n-tls"
CMAKE_ARGS_EXTRA=( -DBUILD_SHARED_LIBS=ON -DCMAKE_PREFIX_PATH="$STAGE$PREFIX" -DAWS_WARNINGS_ARE_ERRORS=OFF  )
