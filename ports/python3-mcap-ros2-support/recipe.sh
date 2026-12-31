# mcap-ros2-support: ROS 2 messages in MCAP files without a ROS 2
# installation -- mcap_ros2.decoder (a decoder factory that turns the CDR
# bytes of a channel into Python objects from the ros2msg schema stored in
# the file), mcap_ros2.reader (read_ros2_messages) and mcap_ros2.writer
# (writes dictionaries as CDR with a ros2msg schema). Pure Python: the
# published wheel is installed as released (scripts/lib/pywheel.sh). It
# carries a modified copy of rosidl_adapter's message parser
# (mcap_ros2/_vendor, Apache-2.0, notice in the file).
VERSION=0.7.0
TARBALL=https://files.pythonhosted.org/packages/a0/b1/4dd1887c49bef703f47d56a3c8622e54098b123665c463c69722f8d619c4/mcap_ros2_support-0.7.0-py3-none-any.whl
SHA256=865841fcd3af182f87a4ba94c274e027beced069c42134760e6fd1fec2e6268a
DEPS="python3 python3-mcap"
# Python modules are imported, not linked: what they need is named here
# (Requires-Dist: mcap >= 1.6.0).
RUNTIME_DEPS="python3 python3-mcap"
# The wheel carries no licence text: upstream's LICENSE (the same file for
# every package of the repository) is fetched from the release tag and
# installed with the package.
LICENSE_URL=https://raw.githubusercontent.com/foxglove/mcap/releases/python/mcap-ros2-support/v$VERSION/LICENSE
LICENSE_SHA256=da11235665c17d4c1634072dae92b8ba1b38d6fdde2ccf19a6bbede33253f58d
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() {
  qnx_py_fetch_wheel || return 1
  { curl -fsSL -o "$SRCROOT/LICENSE" "$LICENSE_URL" && echo "$LICENSE_SHA256  $SRCROOT/LICENSE" | sha256sum -c --status; } \
    || { echo "licence text: download or checksum failed"; rm -rf "$SRCROOT"; return 1; }
}
do_build() { :; }
do_install() {
  qnx_py_install_pure || return 1
  install -Dm644 "$SRCROOT/LICENSE" "$STAGE$PREFIX/share/licenses/python3-mcap-ros2-support/LICENSE"
}
