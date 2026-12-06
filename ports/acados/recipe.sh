# acados: fast solvers for nonlinear optimal control (model predictive control, moving horizon estimation), C library. Ported by request; see ports/acados/README.md.
VERSION=0.6.1; GIT=https://github.com/acados/acados.git; REF=v0.6.1
DEPS=""
BUILDSYS=cmake
# BLASFEO (its linear algebra, a git submodule built with it) picks its
# kernels by running test programs on the build machine (X64_AUTOMATIC),
# which a cross build cannot. Fixed targets instead: on x86_64 the SSE3
# kernels of X64_INTEL_CORE (every x86_64 CPU QNX runs on has SSE3), on
# aarch64 the NEON kernels of ARMV8A_ARM_CORTEX_A57 (acados' own aarch64
# default; also right for the Cortex-A72/A76 of the Raspberry Pi 4/5).
# HPIPM, the QP solver, is built with it; the optional third-party QP
# solvers (qpOASES, OSQP, DAQP, ...) are off, as upstream's default.
CMAKE_ARGS_EXTRA=( -DBUILD_TESTING=OFF -DACADOS_UNIT_TESTS=OFF -DACADOS_EXAMPLES=OFF -DACADOS_WITH_OPENMP=OFF -DBLASFEO_EXAMPLES=OFF
                   -DBLASFEO_TARGET=$( [ "$QNX_ARCH" = aarch64le ] && echo ARMV8A_ARM_CORTEX_A57 || echo X64_INTEL_CORE )
                   -DHPIPM_TARGET=GENERIC -DBUILD_SHARED_LIBS=ON )
