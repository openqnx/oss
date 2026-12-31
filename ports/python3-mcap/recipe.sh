# mcap: the Python library for MCAP, the container format for timestamped
# multi-channel messages (ROS 2 bags, robotics logging) -- mcap.writer
# (schemas, channels, messages, attachments, metadata, chunks with indexes)
# and mcap.reader (seeking and streaming readers, summary, time and topic
# filters, decoder factories). Pure Python: the published wheel is installed
# as released (scripts/lib/pywheel.sh). Chunks are compressed with
# python3-zstandard (the writer's default) and python3-lz4; files written by
# mcap-cpp and by rosbag2 are read with the same two.
VERSION=1.7.0
TARBALL=https://files.pythonhosted.org/packages/d3/e9/964210a03ee2b43cae1cac77e4ec5158b89c151876b660dabaa160864bcd/mcap-1.7.0-py3-none-any.whl
SHA256=472c93a96511a24342b1b6c70fe3021a555de27c1d91ecfd3c6a2e2fb9ba37b3
DEPS="python3 python3-lz4 python3-zstandard"
# Python modules are imported, not linked: what they need is named here
# (Requires-Dist: lz4, zstandard).
RUNTIME_DEPS="python3 python3-lz4 python3-zstandard"
# The wheel carries no licence text: upstream's LICENSE (the same file for
# every package of the repository) is fetched from the release tag and
# installed with the package.
LICENSE_URL=https://raw.githubusercontent.com/foxglove/mcap/releases/python/mcap/v$VERSION/LICENSE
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
  install -Dm644 "$SRCROOT/LICENSE" "$STAGE$PREFIX/share/licenses/python3-mcap/LICENSE"
}
