# JAX: composable transformations of NumPy programs -- automatic
# differentiation (grad), just-in-time compilation to XLA (jit),
# vectorisation (vmap). This is the pure Python half; the compiled half (XLA
# and its Python bindings) is the python3-jaxlib port, built from the same
# source archive. Carries QNX's own port (qnx-ports/aports extra/jax, the
# python3-jax 0.4.30 package oss.qnx.com ships): its qnx.patch is
# patches/0001, unchanged; of it, this half uses the change to
# jax/_src/basearray.py.
# The wheel is platform independent: the build machine's Python of the
# target's version makes it (scripts/lib/pywheel.sh). JAX_RELEASE: version
# 0.4.30 without a date suffix.
VERSION=0.4.30
TARBALL=https://github.com/jax-ml/jax/archive/refs/tags/jax-v0.4.30.tar.gz
SHA256=55bec6a738d115c0cfd56be3a80a2c3e98cd8618ec4c9b63afa1880ee9f06180
DEPS="python3"
# Python modules are imported, not linked: jax's setup.py names jaxlib,
# ml_dtypes, numpy, opt_einsum and scipy.
RUNTIME_DEPS="python3 python3-jaxlib numpy python3-scipy python3-ml-dtypes python3-opt-einsum python3-flatbuffers"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_build() { JAX_RELEASE=1 qnx_py_wheel_pure; }
do_install() { qnx_py_install; }
