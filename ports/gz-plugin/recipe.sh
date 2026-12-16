# gz-plugin: Gazebo's plugin system -- the "register" component (macros a
# plugin library uses to declare its plugins) and the "loader" component
# (dlopen a library, list and instantiate its plugins), plus the gz-plugin
# command-line tool that lists the plugins of a library.
VERSION=4.0.0; GIT=https://github.com/gazebosim/gz-plugin.git; REF=gz-plugin4_4.0.0
DEPS="gz-cmake gz-utils"
CMAKE_ARGS_EXTRA=( -DBUILD_DOCS=OFF )
# QNX's port (qnx-ports/gz-plugin, qnx-gz-plugin4_4.0.0) changes only what the
# upstream tests link (stdc++fs, the whole-archive flags); the tests are not
# built here, so nothing of it is needed.
