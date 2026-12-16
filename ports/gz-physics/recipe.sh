# gz-physics: Gazebo's physics abstraction -- a feature-based plugin API
# (worlds, models, links, joints, shapes, collisions, ...) with engine
# plugins loaded at run time: TPE (trivial physics engine, kinematics and
# collision checks only, built in), dartsim (Gazebo's default engine, on
# this tree's DART), bullet and bullet-featherstone (on this tree's
# bullet3), plus the sdf, mesh and heightmap feature components.
VERSION=9.6.1; GIT=https://github.com/gazebosim/gz-physics.git; REF=gz-physics9_9.6.1
# dartsim: DART >= 6.10 with its collision-bullet, collision-ode, utils and
# utils-urdf components (ports/dartsim, 6.20.4); without it gz-cmake would
# skip the dartsim component and gz-sim's default engine would be missing.
DEPS="gz-cmake gz-utils gz-math gz-plugin gz-common sdformat eigen bullet3 dartsim"
CMAKE_ARGS_EXTRA=( -DBUILD_DOCS=OFF )
# Upstream installs every engine plugin twice, in lib/ (to link against) and
# in lib/gz-physics-9/engine-plugins/ (where gz-sim looks for engines): two
# identical copies of one soname. Keep the lib/ copy and make the
# engine-plugins entries symbolic links to it, so one file exists. Every
# link names the library file itself (libgz-physics-<engine>-plugin.so.9.6.1),
# never lib/'s unversioned name: that one is the link-time name, which the
# -dev package carries, and engines are looked up by the unversioned name
# in engine-plugins/ -- with only the runtime package installed the link
# would lead nowhere and no engine would be found.
do_install() {
  DESTDIR="$STAGE" cmake --install "$B"
  local e="$STAGE$PREFIX/lib/gz-physics-9/engine-plugins" f
  for f in "$e"/libgz-physics-*-plugin.so*; do
    [ -e "$STAGE$PREFIX/lib/$(basename "$f")" ] || continue
    rm -f "$f"; ln -s "../../$(basename "$(readlink -f "$STAGE$PREFIX/lib/$(basename "$f")")")" "$f"
  done
  # The dartsim component's exported target carries DART's include directory
  # as the absolute path it was found at -- the staging tree of the build
  # machine, which a target never has (CMake refuses an imported target with
  # an include directory that does not exist). DART's headers are installed
  # under the same prefix: name it relative to the installed package.
  local t="$STAGE$PREFIX/lib/cmake/gz-physics-dartsim/gz-physics-dartsim-targets.cmake" s
  if [ -f "$t" ]; then
    for s in "$STAGE_SYSROOT" "$(readlink -f "$STAGE_SYSROOT")"; do
      sed -i "s|\"$s$PREFIX/include\"|\"\${_IMPORT_PREFIX}/include\"|g" "$t"
    done
  fi
}
