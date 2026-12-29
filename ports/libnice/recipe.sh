# libnice: an implementation of ICE (Interactive Connectivity Establishment,
# RFC 8445/5245), STUN (RFC 5389) and TURN (RFC 5766) on GLib -- NAT
# traversal for peer-to-peer media: gathering host, server-reflexive and
# relayed candidates, connectivity checks, pseudo-TCP. With the GStreamer
# elements nicesrc and nicesink; GStreamer's webrtcbin needs it.
VERSION=0.1.24; GIT=https://gitlab.freedesktop.org/libnice/libnice.git; REF=0.1.24
# glib: GObject/GIO; openssl: HMAC-SHA1/MD5 for STUN message integrity and
# the random numbers; gstreamer: the nicesrc/nicesink plugin (libgstnice.so).
DEPS="glib openssl gstreamer"
BUILDSYS=meson
# crypto-library=openssl: named, so that "auto" cannot take GnuTLS when it
# is staged. No UPnP port mapping (gupnp-igd is not ported), no
# introspection data (cross build), no examples, tests or API documentation.
# The interface list comes from getifaddrs(), which QNX has.
MESON_ARGS_EXTRA=( -Dcrypto-library=openssl -Dgstreamer=enabled -Dgupnp=disabled
                   -Dintrospection=disabled -Dexamples=disabled -Dtests=disabled -Dgtk_doc=disabled )
