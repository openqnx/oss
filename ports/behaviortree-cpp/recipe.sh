# BehaviorTree.CPP 4: behavior trees for robots, loaded from XML at run time;
# with the Groot2 connection (ZeroMQ) and the SQLite logger, and the
# bt4_* command line tools.
# In a prefix of its own, /usr/local/opt/behaviortree-cpp: the
# ros2-jazzy-nav2 component has the version Nav2 is made for (4.9.0) in the ROS
# prefix, with the same library name, headers and CMake package and another
# ABI. In /usr/local this one would be found first when Nav2 or another ROS
# package is built. To use it:
#   cmake -DCMAKE_PREFIX_PATH=/usr/local/opt/behaviortree-cpp ...
VERSION=4.11.2; GIT=https://github.com/BehaviorTree/BehaviorTree.CPP.git; REF=4.11.2
DEPS="tinyxml2 libzmq cppzmq sqlite nlohmann_json"
RUNTIME_DEPS="tinyxml2 libzmq sqlite"
BUILDSYS=cmake
OWN_PREFIX="$PREFIX/opt/behaviortree-cpp"
# nlohmann_json: this tree's, not the bundled copy. The public headers include
# it, and two versions in one program are two incompatible sets of types.
# The other bundled libraries (minitrace, minicoro, flatbuffers' base header,
# magic_enum) are compiled in or have headers under behaviortree_cpp/.
CMAKE_ARGS_EXTRA=( -DCMAKE_INSTALL_PREFIX="$OWN_PREFIX" -DCMAKE_INSTALL_LIBDIR=lib
                   -DCMAKE_INSTALL_RPATH="$OWN_PREFIX/lib"
                   -DBTCPP_SHARED_LIBS=ON -DBTCPP_BUILD_TOOLS=ON -DBTCPP_EXAMPLES=OFF
                   -DBTCPP_GROOT_INTERFACE=ON -DBTCPP_SQLITE_LOGGING=ON
                   -DUSE_VENDORED_TINYXML2=OFF -DUSE_VENDORED_CPPZMQ=OFF -DUSE_VENDORED_JSON=OFF
                   -DCMAKE_DISABLE_FIND_PACKAGE_ament_cmake=ON )
