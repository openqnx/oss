# libevents: the C++ side of the MAVLink events interface -- it parses the
# JSON event definitions a flight controller publishes (events::parser::Parser),
# turns a received event into its message and description text, and evaluates
# the health and arming check events. MAVSDK's Events plugin is built on it.
# (Not libevent, the event loop library: that is the component "libevent".)
# No releases: this is the commit MAVSDK 4.4.0 pins, and the version is the
# date of that commit.
VERSION=0_git20260928; GIT=https://github.com/mavlink/libevents.git; COMMIT=0ef305faa4cffdb09f01ca862ebfc108b7ff0cd5
DEPS=""
BUILDSYS=cmake
# The CMake project is in libs/cpp; the rest of the repository is the JSON
# schema and the Python generator.
SUBDIR=libs/cpp
# ENABLE_TESTING=OFF: the tests download googletest at configure time
#   (FetchContent) and are host programs.
# Static and position independent, the way MAVSDK builds it: the libraries
#   have no soname or symbol versioning, and are meant to be linked into the
#   shared libmavsdk.
# The parser is compiled with the nlohmann/json 3.11.3 that upstream carries in
#   parse/nlohmann/; its public interface takes std::string, so the json
#   version does not show in the installed headers' ABI.
CMAKE_ARGS_EXTRA=( -DENABLE_TESTING=OFF -DBUILD_SHARED_LIBS=OFF -DCMAKE_POSITION_INDEPENDENT_CODE=ON )
