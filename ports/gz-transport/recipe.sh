# gz-transport: Gazebo's middleware -- topics (publish/subscribe of gz-msgs
# messages) and services between processes, discovered over UDP multicast and
# carried by ZeroMQ, plus the "log" component (record and play back topics to
# and from SQLite files), the "parameters" component and the gz-transport
# command-line tools (topic, service, log).
VERSION=15.2.1; GIT=https://github.com/gazebosim/gz-transport.git; REF=gz-transport15_15.2.1
DEPS="gz-cmake gz-utils gz-msgs protobuf libzmq cppzmq libuuid sqlite"
# Zenoh (Jetty's optional second implementation) is off: no zenoh-c/zenoh-cpp
# here; ZeroMQ, upstream's default, carries everything. No Python bindings.
# The build machine's python3 by name (the project looks for one; FindPython3
# would otherwise find the SDP's QNX python3 and fail to run it).
CMAKE_ARGS_EXTRA=( -DBUILD_DOCS=OFF -DGZ_TRANSPORT_ENABLE_ZENOH=OFF -DSKIP_PYBIND11=ON -DPython3_EXECUTABLE=/usr/bin/python3 )
