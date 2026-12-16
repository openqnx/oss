# gz-gui: Gazebo's Qt Quick GUI framework -- the application and main window,
# the plugin system for GUI panels and the stock plugins (minimal 3D scene,
# image display, topic echo/viewer, key publisher, grid, teleop, plotting,
# world control and stats, ...). Built on this tree's Qt 6 (Jetty is the
# first Gazebo series on Qt 6). The 3D scene plugins render through
# gz-rendering's engine plugins.
VERSION=10.2.0; GIT=https://github.com/gazebosim/gz-gui.git; REF=gz-gui10_10.2.0
DEPS="gz-cmake gz-utils gz-math gz-common gz-plugin gz-msgs gz-transport gz-rendering protobuf tinyxml2 qt6"
CMAKE_ARGS_EXTRA=( -DBUILD_DOCS=OFF )
