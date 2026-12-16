# gz-sim: the Gazebo simulator -- the entity-component-system server with its
# systems (physics, sensors, user commands, scene broadcaster, controllers,
# thrusters, buoyancy, ...), the GUI client plugins, levels, distributed
# simulation and logging, the websocket server (libwebsockets) and the
# gz-sim command-line entry point (libexec gz-sim-main).
VERSION=10.7.0; GIT=https://github.com/gazebosim/gz-sim.git; REF=gz-sim10_10.7.0
DEPS="gz-cmake gz-utils gz-math gz-common gz-plugin gz-msgs gz-transport sdformat gz-fuel-tools gz-physics gz-rendering gz-sensors gz-gui protobuf tinyxml2 qt6 libwebsockets"
# gz-sim generates its private messages (gz.sim.private_msgs) with gz-msgs'
# generator, so protoc, gz-msgs' protoc plugin and python3 must run on the
# build machine: the gz-msgs recipe's host builds (in $BUILD_DIR/host/gz-msgs,
# made when gz-msgs is built) and the build machine's python3, passed to the
# generator by patch 0002. No Python bindings (pybind11).
CMAKE_ARGS_EXTRA=( -DBUILD_DOCS=OFF -DSKIP_PYBIND11=ON -DPython3_EXECUTABLE=/usr/bin/python3
                   -Dgz-msgs_PROTO_GENERATOR_PLUGIN="$BUILD_DIR/host/gz-msgs/gz-msgs_protoc_plugin"
                   -Dgz-msgs_PROTOC_EXECUTABLE="$BUILD_DIR/host/gz-msgs/protoc"
                   -Dgz-msgs_PYTHON_INTERPRETER=/usr/bin/python3
                   -DSTACK_DETAILS_AUTO_DETECT=OFF )
# STACK_DETAILS_AUTO_DETECT=OFF: the vendored backward-cpp (crash stack
# traces of the gz-sim programs) otherwise links whatever debug-info reader
# it finds in the staging tree -- binutils' static libbfd.a (GPL-3.0, into
# Apache-2.0 programs; it also wants libiberty, which is not installed).
# Without a reader nothing decodes debug info: a trace shows addresses.
# Upstream installs every system plugin twice, in lib/ (to link against) and
# in lib/gz-sim-10/plugins/ (where the server looks for systems): two
# identical copies of one soname. Keep the lib/ copy and make the plugins/
# entries symbolic links to it, so one file exists (as for gz-physics).
# Every link names the library file itself (libgz-sim-<name>-system.so.10.7.0),
# never lib/'s unversioned name: that one is the link-time name, which the
# -dev package carries, and the server opens the unversioned name in
# plugins/ -- with only the runtime package installed the link would lead
# nowhere ("Failed to load system plugin ...: Could not find shared library").
do_install() {
  DESTDIR="$STAGE" cmake --install "$B"
  local e="$STAGE$PREFIX/lib/gz-sim-10/plugins" f
  for f in "$e"/libgz-sim-*.so*; do
    [ -e "$STAGE$PREFIX/lib/$(basename "$f")" ] || continue
    rm -f "$f"; ln -s "../../$(basename "$(readlink -f "$STAGE$PREFIX/lib/$(basename "$f")")")" "$f"
  done
}
