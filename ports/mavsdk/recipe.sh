# mavsdk: MAVSDK, the C++ library for talking to MAVLink systems -- drones,
# cameras, gimbals, ground stations. An application creates a mavsdk::Mavsdk,
# adds a connection (udpin://, udpout://, tcpin://, tcpout://, serial://),
# and uses plugins (Telemetry, Action, Mission, Param, Camera, Ftp, ...) on the
# systems it discovers; the *Server plugins implement the vehicle side.
VERSION=4.4.0; GIT=https://github.com/mavlink/MAVSDK.git; REF=v4.4.0
# Everything upstream's SUPERBUILD would download and link statically comes
# from the components here instead. The versions it would have fetched:
# asio 1-30-2, tinyxml2 11.0.0, nlohmann_json 3.12.0, fmt 12.1.0, curl 8.16.0
# (with OpenSSL 3.6.0), xz 5.4.5, mavlink at 87da370c, and libevents, picosha2
# and libmavlike at the commits their recipes pin.
DEPS="asio mavlink tinyxml2 nlohmann_json fmt curl xz picosha2 libmavlike libevents"
BUILDSYS=cmake
# The C++ library is in cpp/; the repository also holds the language bindings.
SUBDIR=cpp
# SUPERBUILD=OFF: no downloads, no bundled static OpenSSL/curl/lzma --
#   find_package() takes each dependency from the staging tree.
# BUILD_MAVSDK_SERVER=OFF: the gRPC server for the language bindings needs
#   gRPC and protobuf generated code; this is the C++ library only.
# MAVSDK_VERSION: otherwise taken from `git describe`, which a source archive
#   does not have.
# CCACHE=OFF: do not wrap the compiler when the build machine has ccache.
CMAKE_ARGS_EXTRA=( -DSUPERBUILD=OFF -DBUILD_MAVSDK_SERVER=OFF -DBUILD_SHARED_LIBS=ON
                   -DMAVSDK_VERSION=v$VERSION -DCCACHE=OFF )
# MAVSDK compiles the XML message definitions (minimal, standard, common,
# ardupilotmega) into the library, for libmavlike to parse at run time. They
# have to be the definitions the installed MAVLink headers were generated
# from; the mavlink component installs the headers only, so the XML is read
# from its source tree (message_definitions/ of the same commit).
do_configure() {
  local xml="$SRC_DIR/mavlink/message_definitions"
  [ -f "$xml/ardupilotmega.xml" ] || {
    echo "!! mavsdk reads the MAVLink XML definitions from the source tree of mavlink, which is not there: scripts/qnxbuild -a $QNX_ARCH -f mavlink"
    return 1; }
  cmake -S "$S" -B "$B" -G Ninja -DCMAKE_TOOLCHAIN_FILE="$TOOLCHAIN_DIR/qnx-$QNX_ARCH.cmake" \
    -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$PREFIX" -DCMAKE_POLICY_VERSION_MINIMUM=3.5 \
    -DBUILD_TESTING=OFF -DMAVLINK_XML_PATH="$xml" "${CMAKE_ARGS_EXTRA[@]}"
}
