# gz-sensors: Gazebo's sensor models -- air pressure and speed, altimeter,
# IMU, force/torque, magnetometer, NavSat, logical camera, CPU lidar, and the
# rendering sensors (cameras of every kind, GPU lidar, DVL) built on
# gz-rendering -- with their noise models and gz-transport publishers.
VERSION=10.2.0; GIT=https://github.com/gazebosim/gz-sensors.git; REF=gz-sensors10_10.2.0
DEPS="gz-cmake gz-utils gz-math gz-common gz-msgs gz-transport gz-rendering sdformat protobuf eigen"
CMAKE_ARGS_EXTRA=( -DBUILD_DOCS=OFF )
