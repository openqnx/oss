# OSQP 1.0: the Operator Splitting QP solver -- convex quadratic programs
# (min 1/2 x'Px + q'x subject to l <= Ax <= u) with sparse matrices, by ADMM,
# with the built-in algebra and the QDLDL direct linear solver. The 1.0 API:
# osqp_setup(&solver, P, q, A, l, u, m, n, settings) on an OSQPSolver, with
# OSQPInt/OSQPFloat/OSQPCscMatrix in place of 0.6's c_int/c_float/csc and
# OSQPData; code written for 0.6 (osqp-eigen < 0.9, ROS Jazzy's MoveIt)
# does not compile against it unchanged -- 0.6.3 is in versions/.
# The C library, shared (libosqp.so) and static (libosqpstatic.a; 0.6 named
# it libosqp.a); its demo program and unit tests (Catch2, fetched at
# configure time) are not built, nor the MKL and CUDA algebra backends.
VERSION=1.0.0; GIT=https://github.com/osqp/osqp.git; REF=v1.0.0
DEPS=""
BUILDSYS=cmake
# QDLDL: 0.6 had it as a git submodule; 1.0 has CMake's FetchContent clone
# https://github.com/osqp/qdldl.git at tag v0.1.8 while configuring. Fetch
# that tag's commit here instead (checked archive, once, with the source) and
# hand its directory to FetchContent, so that configuring needs no network.
# Its objects go into libosqp itself: no separate libqdldl is built (0.6
# installed libqdldl.so/.a and a qdldl CMake package; nothing here used them).
QDLDL_VERSION=0.1.8
QDLDL_COMMIT=138fdac58b9cd1c4137ff1b99152c8108a6cff5b
QDLDL_SHA256=a91dda060d9a777898c047a2898f56a76314fa0fd273f3decac7b5389414df14
QDLDL_DIR="$SRC_DIR/osqp/qdldl-$QDLDL_VERSION"
do_patch() {
  local tb="$DIST_DIR/qdldl-$QDLDL_COMMIT.tar.gz"
  [ -f "$tb" ] || curl -fsSL --retry 3 -o "$tb" "https://github.com/osqp/qdldl/archive/$QDLDL_COMMIT.tar.gz" || return 1
  echo "$QDLDL_SHA256  $tb" | sha256sum -c - || return 1
  rm -rf "$QDLDL_DIR"; mkdir -p "$QDLDL_DIR" && tar xf "$tb" -C "$QDLDL_DIR" --strip-components=1
}
# OSQP_VERSION: the CMake files take the version from this variable (the
# release workflow passes it); left out, the package version file says 0.0.0.
# Indices stay 64-bit (OSQP_USE_LONG, the default on 64-bit targets, as
# 0.6's DLONG) and values double.
CMAKE_ARGS_EXTRA=( -DOSQP_VERSION=$VERSION -DOSQP_ALGEBRA_BACKEND=builtin
                   -DOSQP_BUILD_SHARED_LIB=ON -DOSQP_BUILD_STATIC_LIB=ON
                   -DOSQP_BUILD_DEMO_EXE=OFF -DOSQP_BUILD_UNITTESTS=OFF
                   -DFETCHCONTENT_SOURCE_DIR_QDLDL="$QDLDL_DIR" -DFETCHCONTENT_FULLY_DISCONNECTED=ON )
