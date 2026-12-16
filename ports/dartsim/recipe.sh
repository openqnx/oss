# dartsim: DART (Dynamic Animation and Robotics Toolkit), a rigid-body
# dynamics library for robotics -- skeletons of bodies and joints in
# generalized coordinates, forward/inverse dynamics, a constraint solver
# (contacts, joint limits, friction), collision detection through FCL (the
# default), Bullet, ODE or DART's own detector, and URDF/SDF/SKEL/MJCF
# parsers. Gazebo's default physics engine (gz-physics' dartsim plugin)
# is built on it.
# 6.20.4: gz-physics 9.6.1 (Gazebo Jetty) asks for DART >= 6.10 with the
# collision-bullet, collision-ode, utils and utils-urdf components, and its
# dartsim plugin carries code for the 6.20 series (CustomMeshShape builds a
# TriMesh from 6.20.0 on); 6.20.4 is the newest release of that series
# (bug fixes only after 6.20.2: small Bullet shapes, OctoMap ray length).
VERSION=6.20.4; GIT=https://github.com/dartsim/dart.git; REF=v6.20.4
# Required: eigen, fmt, fcl (with libccd, double precision as DART requires,
# and octomap), assimp. The components gz-physics needs: tinyxml2 (utils),
# urdfdom (utils-urdf), bullet3 (collision-bullet), ode (collision-ode).
# spdlog is DART's logging back end when it is found, octomap gives
# VoxelGridShape.
DEPS="eigen fmt spdlog libccd fcl octomap assimp ode bullet3 tinyxml2 urdfdom urdfdom_headers console_bridge"
CMAKE_ARGS_EXTRA=(
  # The libraries and their CMake/pkg-config files only. Upstream's unit
  # tests, examples and tutorials are programs for the build machine's
  # test runner or need the OSG GUI; tests/src/test_dartsim.cpp tests the
  # library on the target instead.
  -DBUILD_TESTING=OFF -DDART_BUILD_EXAMPLES=OFF -DDART_BUILD_TUTORIALS=OFF
  # No GUI: dart-gui-osg needs OpenSceneGraph (not ported) and a display,
  # and the bundled ImGui it uses would be downloaded during configure
  # (DART_SKIP_OPENGL skips the dart-external-imgui component, which only
  # the GUI uses). Simulation, collision and parsing need no GUI.
  -DDART_BUILD_GUI_OSG=OFF -DDART_SKIP_OPENGL=ON
  # No dartpy (the Python bindings): a separate python3 extension module
  # built with pybind11; nothing here asks for it yet.
  # Python3 is only looked for to build dartpy, and FindPython3 would pick
  # up the SDP's QNX python3 (see gz-msgs). (Doxygen is left alone: the API
  # docs are a separate "docs" target, never built by default, and DART's
  # check macro fails when Doxygen's find_package is switched off.)
  -DDART_BUILD_DARTPY=OFF -DCMAKE_DISABLE_FIND_PACKAGE_Python3=ON
  # The tree's own ODE, Bullet and fmt instead of the copies DART would
  # download and build (DART's defaults already, stated here because a
  # download during the build is never wanted).
  -DDART_USE_SYSTEM_ODE=ON -DDART_USE_SYSTEM_BULLET=ON -DDART_USE_SYSTEM_FMT=ON
  # Release builds turn every warning into an error; GCC 12 (qcc) warns
  # where upstream's CI compilers do not.
  -DDART_TREAT_WARNINGS_AS_ERRORS=OFF
  # No -march=native: the build machine is not the target.
  -DDART_ENABLE_SIMD=OFF
  # Never unload the DART libraries (DF_1_NODELETE). DART keeps scratch
  # buffers in thread_local objects with destructors (constraint solver,
  # FCL/ODE detectors, profiler). A program that dlopen()s DART through a
  # plugin (gz-physics' dartsim engine, loaded by gz-plugin) and dlclose()s it
  # again before it exits died with SIGSEGV at exit on QNX 8.0.6: the
  # thread's TLS destructors still point into the unmapped libraries. glibc
  # keeps a library loaded while destructors of its thread_local objects are
  # pending; QNX's loader does not, so DART stays loaded once it is loaded.
  # A release-configuration flag, added to the toolchain's own linker flags.
  -DCMAKE_SHARED_LINKER_FLAGS_RELEASE=-Wl,-z,nodelete
)
# dart.pc's Cflags is the configure-time CMAKE_CXX_FLAGS, which here holds the
# cross toolchain's -isystem <staging>/include and the prefix-map flags with
# the build machine's paths. A consumer needs only the include directory.
do_install() {
  DESTDIR="$STAGE" cmake --install "$B" || return 1
  local pc="$STAGE$PREFIX/lib/pkgconfig/dart.pc"
  [ -f "$pc" ] && sed -i 's|^Cflags:.*|Cflags: -I${prefix}/include|' "$pc"
}
