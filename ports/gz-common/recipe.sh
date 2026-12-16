# gz-common: Gazebo's common library -- console/logging, filesystem, string
# and URI helpers, worker pools, the event system (events), meshes, images,
# animations and the mesh loaders (graphics: COLLADA, OBJ, STL, glTF/FBX
# through assimp), heightmaps and DEMs (geospatial, through GDAL), audio and
# video encoding/decoding (av, through FFmpeg), io helpers, the profiler
# (Remotery) and test helpers (testing).
VERSION=7.4.0; GIT=https://github.com/gazebosim/gz-common.git; REF=gz-common7_7.4.0
DEPS="gz-cmake gz-utils gz-math tinyxml2 libuuid gdal ffmpeg assimp spdlog"
CMAKE_ARGS_EXTRA=( -DBUILD_DOCS=OFF )
# The profiler component's Remotery is built (as upstream); it is only active
# in programs built with ENABLE_PROFILER (gz-sim, gz-physics option).
