VERSION=12.2.1; GIT=https://github.com/fmtlib/fmt.git; REF=12.2.1
# fmt 12 (11.2.0 kept in versions/): libfmt.so.12 (SOVERSION is the major
# version, not libtool), symbols in namespace fmt::v12 -- every component
# linking libfmt.so.11 is rebuilt with it. 12 removed fmt::localtime,
# has_formatter and the is_*char traits; none of the dependent ports use
# them. 12.2 adds a C API (fmt/fmt-c.h), installed as the static libfmt-c.a.
CMAKE_ARGS_EXTRA=( -DFMT_TEST=OFF -DFMT_DOC=OFF -DBUILD_SHARED_LIBS=ON -DCMAKE_POSITION_INDEPENDENT_CODE=ON )
