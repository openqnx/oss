# libmavlike: a MAVLink library whose message set is defined at run time --
# it loads the XML message definitions (mav::MessageSet), builds, serialises
# and parses messages by field name (mav::Message, mav::BufferParser), and
# works without exceptions. A fork of libmav made for MAVSDK, which uses it
# for its MavlinkDirect plugin and JSON message interception. It installs as
# the CMake package "mav" (libmav.a, <mav/MessageSet.h>).
# No releases: this is the commit MAVSDK 4.4.0 pins; 0.1.0 is the version its
# CMake package reports, the date that of the commit.
VERSION=0.1.0-git-20260928; GIT=https://github.com/julianoes/libmavlike.git; COMMIT=1fa194035bf309ddeba3e12890d1c161c790a0b1
DEPS="tinyxml2 picosha2"
BUILDSYS=cmake
# Upstream only builds a static library (add_library(mav STATIC ...)). It ends
# up inside the shared libmavsdk, so it has to be position independent.
CMAKE_ARGS_EXTRA=( -DCMAKE_POSITION_INDEPENDENT_CODE=ON -DBUILD_TESTING=OFF )
# Upstream wraps the compiler in ccache whenever the build machine has one,
# without an option to turn that off: make ccache pass every call through.
do_build() { CCACHE_DISABLE=1 cmake --build "$B" -j"$(nproc)"; }
