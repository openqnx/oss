# librealsense: depth, colour and infrared streams from RealSense cameras over
# USB, recordings (.bag and .db3) and the post-processing filters; the rs-*
# command line tools. Cameras go through libusb (RSUSB backend); depth cameras
# send their streams over bulk endpoints, which libusb's QNX backend has.
# Not there: isochronous transfers, a reset of the USB device, and hotplug from
# libusb -- the library polls the device list for new cameras.
# Off: the viewer and OpenGL examples, Python bindings, DDS (network cameras).
# Off, network use at run time: ENABLE_STATS (upstream's default collects usage
# statistics and lets the viewer upload them), CHECK_FOR_UPDATES (asks the
# vendor's server for new versions), ENABLE_AI_ASSISTANT.
VERSION=2.59.2; GIT=https://github.com/realsenseai/librealsense.git; REF=v2.59.2
DEPS="libusb nlohmann_json sqlite libdeflate yaml-cpp"
# yaml-cpp: a header is asked for; nothing links it.
RUNTIME_DEPS="libusb sqlite libdeflate"
BUILDSYS=cmake
# Fast-CDR 1.x for .db3 recordings, compiled in with its symbols hidden: the
# tree's fastcdr is version 2, which has another interface.
FASTCDR_GIT=https://github.com/eProsima/Fast-CDR.git; FASTCDR_REF=v1.0.25
do_patch() {
  git clone -q --depth 1 --branch "$FASTCDR_REF" "$FASTCDR_GIT" "$SRCROOT/third-party/fastcdr"
}
CMAKE_ARGS_EXTRA=( -DBUILD_SHARED_LIBS=ON -DFORCE_RSUSB_BACKEND=ON -DBUILD_TOOLS=ON
                   -DBUILD_EXAMPLES=OFF -DBUILD_GRAPHICAL_EXAMPLES=OFF -DBUILD_GLSL_EXTENSIONS=OFF
                   -DBUILD_UNIT_TESTS=OFF -DBUILD_WITH_DDS=OFF -DBUILD_ROSBAG2=ON -DBUILD_RS2_ALL=OFF
                   -DENABLE_STATS=OFF -DCHECK_FOR_UPDATES=OFF -DENABLE_AI_ASSISTANT=OFF
                   -DUSE_EXTERNAL_NLOHMANN_JSON=ON -DUSE_EXTERNAL_LZ4=OFF -DENABLE_CCACHE=OFF )
