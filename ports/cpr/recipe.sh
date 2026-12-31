# cpr ("C++ Requests"): HTTP requests in the style of Python's requests, on
# libcurl. Built on this tree's curl and openssl instead of the copies
# upstream's build downloads. Upstream's tests (a mongoose test server, also a
# download) are not built.
VERSION=1.15.1; GIT=https://github.com/libcpr/cpr.git; REF=1.15.1
DEPS="curl openssl"
BUILDSYS=cmake
CMAKE_ARGS_EXTRA=( -DBUILD_SHARED_LIBS=ON -DCPR_USE_SYSTEM_CURL=ON -DCPR_FORCE_OPENSSL_BACKEND=ON
                   -DCPR_BUILD_TESTS=OFF -DCPR_WARNINGS_AS_ERRORS=OFF )
