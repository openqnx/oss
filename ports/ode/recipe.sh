# ode: the Open Dynamics Engine, a rigid-body physics library (bodies, joints,
# collision detection with boxes, spheres, capsules, trimeshes; a world
# stepper) used in robotics simulators and games. Ported by request; see
# ports/ode/README.md.
# Double precision (upstream's default), OPCODE trimesh collider, the built-in
# thread pool. The demos and their DrawStuff library are left out (they draw
# with OpenGL through GLX/X11, which QNX does not have), and so are upstream's
# unit tests (UnitTest++ run on the build host); tests/src/test_ode.c drops a
# body under gravity and checks the result against the closed-form answer.
VERSION=0.16.6; GIT=https://bitbucket.org/odedevs/ode.git; REF=0.16.6
DEPS=""
BUILDSYS=cmake
CMAKE_ARGS_EXTRA=( -DODE_WITH_DEMOS=OFF -DODE_WITH_TESTS=OFF -DBUILD_TESTING=OFF )
