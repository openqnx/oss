# gsl: the GNU Scientific Library -- numerical routines in C: special
# functions, linear algebra and eigensystems, FFTs, integration, root finding
# and minimisation, least-squares fitting, interpolation, statistics, random
# numbers and distributions, ODE solvers. libgsl and its reference BLAS,
# libgslcblas (link "-lgsl -lgslcblas -lm", or another CBLAS in its place),
# with gsl-config, gsl.pc and the gsl-histogram and gsl-randist programs.
# Ported by request (oss.qnx.com has gsl).
VERSION=2.9
TARBALL=https://ftp.gnu.org/gnu/gsl/gsl-2.9.tar.gz
SHA256=9af74cd9f2dde82f36eb9bab12b6c56e408f2f635f56e0b117cb29ba6dd1b31e
DEPS=""
BUILDSYS=autotools
# Shared libraries only, as the other libraries here.
CONF_ARGS_EXTRA=( --enable-shared --disable-static )
# configure runs a program to see whether printf and scanf handle long double
# ("%Lg"); a cross build cannot run it and assumes "no", which compiles the
# long double fprintf/fscanf functions (gsl_vector_long_double_fprintf, ...)
# into stubs that only report an error. QNX's C library handles %Lg:
# tests/src/test_gsl.c writes a long double vector and reads it back on the
# target. The other run-time checks keep their cross-build answers, which are
# right for QNX: IEEE comparisons and denormals work, ldexp/frexp handle
# subnormals (also checked by the test).
# The floating-point control interface (gsl_ieee_set_mode, the GSL_IEEE_MODE
# variable) is "unknown" for QNX, as on every system configure has no entry
# for: QNX has no feenableexcept(), so the C99 <fenv.h> implementation is not
# selected either. gsl_ieee_set_mode() reports GSL_EUNSUP; nothing else in the
# library depends on it.
CONF_ENV=( ac_cv_func_printf_longdouble=yes )
