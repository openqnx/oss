VERSION=3.0.1; GIT=https://github.com/ros/urdfdom_headers.git; REF=3.0.1
CMAKE_ARGS_EXTRA=( )
# 3.0: JointLimits gained acceleration, deceleration and jerk, and its
# lower/upper/effort/velocity now start at -inf/+inf instead of 0 (URDF 1.2);
# the headers are <urdf_model/model.hpp> ... with the old .h names kept as
# forwarding headers; include/urdf_model_state/ is gone (removed in 2.0).
# urdfdom 6 needs this series; the 1.1.x one (for urdfdom 4.0) is in versions/.
