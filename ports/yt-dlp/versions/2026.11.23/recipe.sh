# yt-dlp: download or stream video and audio from YouTube and many other
# sites (a command line program). Pure Python: the published wheel is
# platform independent, so it is installed as released (scripts/lib/pywheel.sh);
# its console script is written as a launcher (qnx_py_scripts). Without the
# optional extras it needs only Python; ffmpeg (ported) merges separate
# video and audio streams and converts formats when it is installed.
# It plays nothing itself: hand its stream URL to a player (parole, vlc).
# No DRM: sites protected by Widevine (Netflix and the like) are not supported.
VERSION=2026.11.23
TARBALL=https://files.pythonhosted.org/packages/30/1e/f4bf64ca733135e609696c6df77a6c22c6d4909b6e293e4563ae51ea335c/yt_dlp-2026.11.23-py3-none-any.whl
SHA256=e9188e0c559905f7ee05acc1ba0b6fb3f310e7565bf6dea5f62b5300e0775e35
DEPS="python3"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure && qnx_py_scripts "$SRCROOT"/*.whl; }
