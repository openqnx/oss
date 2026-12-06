# nlopt: nonlinear optimization library (local and global, gradient-based and derivative-free algorithms: MMA, SLSQP, L-BFGS, COBYLA, Nelder-Mead, ...). Ported by request; see ports/nlopt/README.md.
# The C and C++ library; its Python, Octave, MATLAB, Guile and Java bindings are off
# (they need those languages' development files at build time).
VERSION=2.11.0; GIT=https://github.com/stevengj/nlopt.git; REF=v2.11.0
DEPS=""
BUILDSYS=cmake
CMAKE_ARGS_EXTRA=( -DBUILD_TESTING=OFF -DNLOPT_PYTHON=OFF -DNLOPT_OCTAVE=OFF -DNLOPT_MATLAB=OFF -DNLOPT_GUILE=OFF -DNLOPT_JAVA=OFF -DNLOPT_SWIG=OFF )
