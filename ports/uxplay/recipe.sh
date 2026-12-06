# uxplay: AirPlay mirroring and audio server (receives the screen of an Apple device). Ported by request; see ports/uxplay/README.md.
# NO_MARCH_NATIVE: -march=native would tune for the build machine's CPU, not the target's.
VERSION=1.73.7; GIT=https://github.com/FDH2/UxPlay.git; REF=v1.73.7
# OpenSSL (the AirPlay pairing and stream crypto), libplist (AirPlay's
# messages), GStreamer with gst-plugins-base (video/audio decoding and
# output), Avahi's libdns_sd compatibility library (Bonjour announcement)
# and D-Bus (Avahi's client side). X11 (libX11 with Xext, SM and ICE): the
# window and its full-screen toggle when the video is shown in X.
DEPS="openssl libplist gstreamer gst-plugins-base avahi dbus libx11 libxext libsm libice"
BUILDSYS=cmake
CMAKE_ARGS_EXTRA=( -DBUILD_TESTING=OFF -DNO_MARCH_NATIVE=ON )
