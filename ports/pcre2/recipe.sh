VERSION=10.49; GIT=https://github.com/PCRE2Project/pcre2.git; REF=pcre2-10.49
DEPS="zlib bzip2"
CMAKE_ARGS_EXTRA=( -DBUILD_SHARED_LIBS=ON -DPCRE2_BUILD_PCRE2_8=ON
                   -DPCRE2_BUILD_PCRE2_16=ON -DPCRE2_BUILD_PCRE2_32=ON
                   -DPCRE2_BUILD_TESTS=OFF -DPCRE2_BUILD_PCRE2GREP=OFF
                   # JIT (sljit) supports x86-64 and ARM64; QNX allows PROT_EXEC
                   # anonymous mappings for root and ordinary users.
                   -DPCRE2_SUPPORT_JIT=ON
                   -DCMAKE_POSITION_INDEPENDENT_CODE=ON )
