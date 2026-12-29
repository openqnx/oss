# pytorch/cpuinfo has no releases; pinned to the commit TensorFlow Lite 2.22.1
# uses (ports/tensorflow-lite), together with pthreadpool and xnnpack. patches/:
# the QNX layer (cpuinfo has none), from qnx-ports.
VERSION=0-git-20260730; GIT=https://github.com/pytorch/cpuinfo.git; COMMIT=8ce83db858065145192c97af90cb668ad72a12e9
CMAKE_ARGS_EXTRA=( -DCPUINFO_BUILD_TOOLS=OFF -DCPUINFO_BUILD_UNIT_TESTS=OFF -DCPUINFO_BUILD_MOCK_TESTS=OFF
                   -DCPUINFO_BUILD_BENCHMARKS=OFF -DCPUINFO_LIBRARY_TYPE=shared -DCMAKE_POSITION_INDEPENDENT_CODE=ON )
