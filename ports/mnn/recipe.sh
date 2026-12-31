# MNN: Alibaba's lightweight deep-learning inference engine, as the shared
# libraries libMNN (CPU) and libMNN_Express (the express API that builds and
# runs graphs in code, and the Module API), and the Vulkan backend
# libMNN_Vulkan. QNX's changes
# (github.com/qnx-ports/MNN, "add compatibility support for QNX Neutrino") are
# upstream since 3.1.2.
VERSION=3.6.2; GIT=https://github.com/alibaba/MNN.git; REF=3.6.2
DEPS=""
BUILDSYS=cmake
# Threads through MNN's own pool: QNX's GCC has no OpenMP runtime. No OpenCL
# or OpenGL backend, no model converter (it would
# need its own protobuf), no tools (MNN does not install them). -fPIC: the
# library is linked from CMake object libraries, which on x86_64 are not PIC
# by themselves.
# Vulkan: a library of its own (MNN_SEP_BUILD), which libMNN neither links nor
# opens. A program that wants the GPU links libMNN_Vulkan or opens it with
# dlopen() -- loading it registers the backend -- and asks for
# MNN_FORWARD_VULKAN (or MNN_FORWARD_AUTO); every other program computes on
# the CPU as before. libMNN_Vulkan does not link the Vulkan loader
# (MNN_USE_SYSTEM_LIB=OFF, upstream's default): it opens libvulkan.so.1 when a
# session asks for the backend, and without a loader or a device MNN falls
# back to the CPU. The image shaders need a GPU that writes storage images
# without a format (shaderStorageImageWriteWithoutFormat); without that, as on
# Broadcom's V3D, MNN says so and computes on the CPU (patch 0002). Its shaders are in the source tree as SPIR-V, and it has
# its own copy of the Vulkan headers: nothing more is needed to build it.
# On a board the SDP's Vulkan loader needs QNX Screen running: without it the
# SDP's libraries end the process that opens a Vulkan device.
CMAKE_ARGS_EXTRA=( -DMNN_BUILD_SHARED_LIBS=ON -DCMAKE_POSITION_INDEPENDENT_CODE=ON -DMNN_SEP_BUILD=ON -DMNN_USE_THREAD_POOL=ON -DMNN_OPENMP=OFF
                   -DMNN_VULKAN=ON -DMNN_USE_SYSTEM_LIB=OFF -DMNN_OPENCL=OFF -DMNN_OPENGL=OFF -DMNN_BUILD_CONVERTER=OFF
                   -DMNN_BUILD_TOOLS=OFF -DMNN_BUILD_DEMO=OFF -DMNN_BUILD_TEST=OFF -DMNN_BUILD_BENCHMARK=OFF )
