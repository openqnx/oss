VERSION=1.9.2; GIT=https://github.com/flann-lib/flann.git; REF=1.9.2
DEPS="lz4"
CMAKE_ARGS_EXTRA=( -DBUILD_SHARED_LIBS=ON -DBUILD_C_BINDINGS=ON
                   -DBUILD_PYTHON_BINDINGS=OFF -DBUILD_MATLAB_BINDINGS=OFF
                   -DBUILD_EXAMPLES=OFF -DBUILD_TESTS=OFF -DBUILD_DOC=OFF
                   -DUSE_OPENMP=OFF -DCMAKE_POSITION_INDEPENDENT_CODE=ON
                   # HDF5 is only used by flann's examples and tests (both off). Without this the
                   # configure step reads a staged hdf5-config.cmake and fails on IN_LIST, because
                   # flann asks for CMake 2.6 policies (seen 2026-12-16).
                   -DCMAKE_DISABLE_FIND_PACKAGE_HDF5=ON )
