# gz-cmake: the CMake modules every Gazebo library is built with (find
# modules, gz_configure_project, gz_create_packages, ...). Gazebo Jetty
# (gz-sim 10): gz-cmake 5. Nothing is compiled; it installs CMake files only.
#
# Jetty, not Harmonic (the ROS 2 Jazzy pairing): Harmonic's gz-gui 8 and
# gz-sim 8 require Qt 5, and this tree has Qt 6 only; Jetty's gz-gui 10 and
# gz-sim 10 are on Qt 6.
VERSION=5.2.0; GIT=https://github.com/gazebosim/gz-cmake.git; REF=gz-cmake5_5.2.0
CMAKE_ARGS_EXTRA=( -DBUILD_DOCS=OFF )
