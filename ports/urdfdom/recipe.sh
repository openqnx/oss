# urdfdom: the URDF (Unified Robot Description Format) parser of ROS, on
# urdfdom_headers' model classes, console_bridge for its messages and
# tinyxml2 for the XML.
VERSION=6.0.2; GIT=https://github.com/ros/urdfdom.git; REF=6.0.2
DEPS="urdfdom_headers console_bridge tinyxml2"
CMAKE_ARGS_EXTRA=( -DBUILD_SHARED_LIBS=ON -DBUILD_TESTING=OFF )
# 6.0.x is the series for urdfdom_headers 3.0 (URDF specification 1.2:
# acceleration/deceleration/jerk limits, capsule geometry, quaternions in
# origins); the libraries are liburdfdom_{model,sensor,world}.so.6 (4.0.x:
# .so.4.0), so dartsim, pinocchio and sdformat are rebuilt with it. ROS 2
# Jazzy keeps its own urdfdom 4.0 / urdfdom_headers 1.1 inside the ROS
# prefix (ports/ros2); 4.0.3 is in versions/.
