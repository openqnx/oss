# micro-xrce-dds-agent: the agent (broker) of eProsima Micro XRCE-DDS: microcontroller clients reach it over UDP, TCP or serial. Ported by request; see ports/micro-xrce-dds-agent/README.md.
VERSION=3.0.2; GIT=https://github.com/eProsima/Micro-XRCE-DDS-Agent.git; REF=v3.0.2
# Fast CDR (serialisation) and spdlog (logging) from this repository instead
# of the superbuild, which clones and builds its own copies during the build.
DEPS="fastcdr spdlog"
BUILDSYS=cmake
# UAGENT_SUPERBUILD=OFF with the system Fast CDR and spdlog: no downloads
# while building.
# UAGENT_FAST_PROFILE=OFF: agent 3.x needs Fast DDS 3; the Fast DDS here is
# 2.14 (the ROS 2 Jazzy one). The agent keeps its own "ced" middleware, which
# relays data between XRCE clients without DDS.
# UAGENT_P2P_PROFILE=OFF: it needs the Micro XRCE-DDS client library (and
# Micro CDR), not ported.
# UAGENT_SOCKETCAN_PROFILE=OFF: Linux SocketCAN; QNX has no AF_CAN.
CMAKE_ARGS_EXTRA=( -DBUILD_TESTING=OFF -DUAGENT_SUPERBUILD=OFF -DUAGENT_USE_SYSTEM_FASTCDR=ON
                   -DUAGENT_USE_SYSTEM_LOGGER=ON -DUAGENT_FAST_PROFILE=OFF -DUAGENT_P2P_PROFILE=OFF
                   -DUAGENT_SOCKETCAN_PROFILE=OFF -DUAGENT_BUILD_TESTS=OFF )
