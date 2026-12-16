# sdformat: libsdformat, the parser and object model of SDF (Simulation
# Description Format), the XML format Gazebo describes worlds, models,
# links, joints, sensors and plugins in; reads URDF too (through urdfdom),
# converts between SDF versions, and the gz-sdf command-line tool (check,
# describe, print).
VERSION=16.1.0; GIT=https://github.com/gazebosim/sdformat.git; REF=sdformat16_16.1.0
DEPS="gz-cmake gz-utils gz-math tinyxml2 urdfdom urdfdom_headers"
# URDF through this tree's urdfdom (USE_INTERNAL_URDF off) rather than the
# copy sdformat carries. The SDF descriptions (sdf/<version>/*.sdf) are
# embedded into the library at build time by a Python script, which runs on
# the build machine's python3, named explicitly: FindPython3 otherwise takes
# the SDP's QNX python3 (the toolchain's prefix path holds the SDP's target
# usr/), which cannot run here. No Python bindings (pybind11).
CMAKE_ARGS_EXTRA=( -DBUILD_DOCS=OFF -DUSE_INTERNAL_URDF=OFF -DSKIP_PYBIND11=ON -DPython3_EXECUTABLE=/usr/bin/python3 )
