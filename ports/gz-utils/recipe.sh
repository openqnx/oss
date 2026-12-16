# gz-utils: Gazebo's basic utilities -- the ImplPtr/environment/subprocess
# helpers, the "cli" component (CLI11 helpers for the gz-* command-line
# tools) and the "log" component (spdlog sinks Gazebo logs through).
VERSION=4.0.0; GIT=https://github.com/gazebosim/gz-utils.git; REF=gz-utils4_4.0.0
DEPS="gz-cmake cli11 spdlog"
# The cli component takes this tree's CLI11 rather than the copy in
# vendor/CLI11 (GZ_UTILS_VENDOR_CLI11 off, upstream's default): one CLI11.
CMAKE_ARGS_EXTRA=( -DBUILD_DOCS=OFF -DGZ_UTILS_VENDOR_CLI11=OFF )
