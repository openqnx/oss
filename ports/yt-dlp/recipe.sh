# yt-dlp: download or stream video and audio from YouTube and many other
# sites (a command line program). Pure Python: the published wheel is
# platform independent, so it is installed as released (scripts/lib/pywheel.sh);
# its console script is written as a launcher (qnx_py_scripts). Without the
# optional extras it needs only Python; ffmpeg (ported) merges separate
# video and audio streams and converts formats when it is installed.
# It plays nothing itself: hand its stream URL to a player (parole, vlc).
# No DRM: sites protected by Widevine (Netflix and the like) are not supported.
VERSION=2026.12.6
TARBALL=https://files.pythonhosted.org/packages/0c/76/fe095c284a3f5e2e58d13e3df86a9b0469685e1807472d23a3e8891b7ded/yt_dlp-2026.12.6-py3-none-any.whl
SHA256=68889fa4cd4a5fc89487cd0c53bb7e33ec1ec8213df249604a6a6bb7adde1992
DEPS="python3"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure && qnx_py_scripts "$SRCROOT"/*.whl; }
