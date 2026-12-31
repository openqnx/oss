# mcap-protobuf-support: Protocol Buffers messages in MCAP files --
# mcap_protobuf.writer (registers a message's FileDescriptorSet as the
# channel schema and writes serialized messages), mcap_protobuf.decoder (a
# decoder factory that builds the message classes from the schema stored in
# the file) and mcap_protobuf.reader (read_protobuf_messages). Pure Python:
# the published wheel is installed as released (scripts/lib/pywheel.sh).
VERSION=0.6.0
TARBALL=https://files.pythonhosted.org/packages/0a/a7/9ff7159b8fe081d2d658e1a6823b444b208dc91020d9fa43b7209a1a1cd2/mcap_protobuf_support-0.6.0-py3-none-any.whl
SHA256=11318f7c51ad72ef595fb1e239c0d3ce6f76f1ae7bc79bbffac94065edd436a2
DEPS="python3 python3-mcap python3-protobuf"
# Python modules are imported, not linked: what they need is named here
# (Requires-Dist: mcap >= 1.6.0, protobuf >= 4.25).
RUNTIME_DEPS="python3 python3-mcap python3-protobuf"
# The wheel carries no licence text: upstream's LICENSE (the same file for
# every package of the repository) is fetched from the release tag and
# installed with the package.
LICENSE_URL=https://raw.githubusercontent.com/foxglove/mcap/releases/python/mcap-protobuf-support/v$VERSION/LICENSE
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
  install -Dm644 "$SRCROOT/LICENSE" "$STAGE$PREFIX/share/licenses/python3-mcap-protobuf-support/LICENSE"
}
