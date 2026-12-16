# gz-fuel-tools: the client of Gazebo Fuel (app.gazebosim.org), the online
# library of models and worlds -- list, download and cache models and worlds
# (HTTP through curl, metadata as JSON/YAML, archives through libzip), and
# the gz-fuel command-line tool.
VERSION=11.0.2; GIT=https://github.com/gazebosim/gz-fuel-tools.git; REF=gz-fuel-tools11_11.0.2
DEPS="gz-cmake gz-utils gz-math gz-common gz-msgs curl jsoncpp libyaml libzip tinyxml2"
CMAKE_ARGS_EXTRA=( -DBUILD_DOCS=OFF )
