# extra-cmake-modules (ECM): KDE's collection of CMake modules -- find modules
# (XCB, Wayland, WaylandScanner, EGL, ...) and helpers (version headers, export
# headers, uninstall targets). A build-time component only: fcitx5, its
# engines and toolkit modules, and xcb-imdkit call find_package(ECM). It holds
# CMake scripts and nothing that runs on the target, so one build serves both
# architectures' staging trees (share/ECM).
VERSION=6.33.0; GIT=https://github.com/KDE/extra-cmake-modules.git; REF=v6.33.0
BUILDSYS=cmake
# ECM 6.33's own CMakeLists asks for CMake >= 3.30; the modules it installs
# work with the default CMake (they set their policies to 3.16).
HOSTTOOLS_NEW=1
# No documentation (it needs Sphinx on the build machine and is KDE's API
# reference for these modules) and no tests (they need a Qt for the build machine).
CMAKE_ARGS_EXTRA=( -DBUILD_DOC=OFF -DBUILD_TESTING=OFF )
