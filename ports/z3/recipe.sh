# z3: the Z3 theorem prover (SMT solver) from Microsoft Research -- libz3
# with its C and C++ APIs (z3.h, z3++.h) and the z3 command-line solver
# (SMT-LIB 2, DIMACS, ...). Its Python API is python3-z3-solver, a
# component of its own, so that this one does not depend on python3.
# Pure C++17 with its own multi-precision arithmetic (no GMP) and std::thread
# timers: nothing QNX-specific in the library. Its build generates sources
# with the build machine's Python 3 (scripts/*.py), found on PATH.
VERSION=5.5.0; GIT=https://github.com/Z3Prover/z3.git; REF=z3-5.5.0
DEPS=""
BUILDSYS=cmake
CMAKE_ARGS_EXTRA=(
  -DBUILD_SHARED_LIBS=ON
  -DZ3_BUILD_EXECUTABLE=ON
  # the bindings are python3-z3-solver, from this same tree
  -DZ3_BUILD_PYTHON_BINDINGS=OFF -DZ3_BUILD_DOTNET_BINDINGS=OFF -DZ3_BUILD_JAVA_BINDINGS=OFF
  -DZ3_BUILD_TEST_EXECUTABLES=OFF -DZ3_ENABLE_EXAMPLE_TARGETS=OFF -DZ3_BUILD_DOCUMENTATION=OFF
  # a release tarball/shallow clone: no git hash or describe output to embed
  -DZ3_INCLUDE_GIT_HASH=OFF -DZ3_INCLUDE_GIT_DESCRIBE=OFF
  -DZ3_USE_LIB_GMP=OFF
  # z3 runs Python at build time (header generators): the host one, not the
  # target python3 that FindPython3 would pick from the stage
  -DPython3_EXECUTABLE=/usr/bin/python3
)
# libz3.so.5.5 (SOVERSION is <major>.<minor> of 5.5.0.0).
