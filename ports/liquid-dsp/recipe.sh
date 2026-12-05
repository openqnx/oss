# liquid-dsp: <what it is, in one line>. Ported by request; see ports/liquid-dsp/README.md.
# <why it is built the way it is: options, what is left out and why>
VERSION=1.8.4; GIT=https://github.com/jgaeddert/liquid-dsp.git; REF=v1.8.4
# The SIMD variants (SSE/AVX, NEON) are found upstream by compiling and RUNNING test
# programs, which a cross build cannot do: the search is off and the portable C code
# is built. The examples, the autotest and the benchmark programs are not built.
# ENABLE_TIMESTAMPS (on upstream) compiles the build machine's host name and the build
# time into the library: off, so the build is reproducible and names no machine.
DEPS="fftw"
BUILDSYS=cmake
CMAKE_ARGS_EXTRA=( -DBUILD_TESTING=OFF -DFIND_SIMD=OFF -DBUILD_EXAMPLES=OFF -DBUILD_AUTOTESTS=OFF -DBUILD_BENCHMARKS=OFF -DENABLE_TIMESTAMPS=OFF )
