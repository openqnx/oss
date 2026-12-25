VERSION=2.0.0; GIT=https://github.com/libgit2/libgit2.git; REF=v2.0.0
DEPS="openssl zlib pcre2"
# 2.0 renamed three options: REGEX_BACKEND -> USE_REGEX, USE_NTLMCLIENT ->
# USE_AUTH_NTLM, USE_GSSAPI -> USE_AUTH_NEGOTIATE. The old names are still
# read as a fallback; the recipe uses the names this version documents.
#  USE_HTTPS=OpenSSL       TLS (and with it SHA-256) from the openssl component
#  USE_REGEX=pcre2         the pcre2 component, not the bundled copy
#  USE_HTTP_PARSER=builtin no separate parser library
#  USE_SSH=OFF, USE_AUTH_NTLM=OFF, USE_AUTH_NEGOTIATE=OFF
#                          no libssh2, NTLM or GSSAPI dependency
#  BUILD_TESTS/BUILD_CLI   the library only
CMAKE_ARGS_EXTRA=( -DBUILD_SHARED_LIBS=ON -DBUILD_TESTS=OFF -DBUILD_CLI=OFF -DUSE_SSH=OFF
                   -DUSE_HTTPS=OpenSSL -DUSE_REGEX=pcre2 -DUSE_HTTP_PARSER=builtin
                   -DUSE_AUTH_NEGOTIATE=OFF -DUSE_AUTH_NTLM=OFF )
