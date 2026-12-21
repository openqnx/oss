# GStreamer RTSP server: libgstrtspserver-1.0, the library for serving media
# over RTSP (RFC 2326/7826) from a GStreamer pipeline -- mount points, shared
# or per-client media, RTP over UDP, UDP multicast or interleaved in TCP,
# RTCP, authentication, SRTP (with gst-plugins-bad's srtp elements), ONVIF
# backchannel, recording (RECORD) -- plus the rtspclientsink element that
# pushes a stream to an RTSP server. The same release as the other gst-*
# components, from the same source tree.
VERSION=1.28.10
SRCROOT="$SRC_DIR/gstreamer"
SUBDIR=subprojects/gst-rtsp-server
DEPS="gst-plugins-base"
# What a served pipeline needs at run time: rtpbin, the RTP payloaders and
# udpsrc/udpsink are in gst-plugins-good.
RUNTIME_DEPS="gst-plugins-good"
BUILDSYS=meson
# No example programs (test-launch and friends are not installed by the
# build), unit tests, introspection or documentation.
MESON_ARGS_EXTRA=( -Drtspclientsink=enabled -Dexamples=disabled -Dtests=disabled
                   -Dintrospection=disabled -Ddoc=disabled )

# GStreamer 1.26 requires meson >= 1.4, newer than the build image's default
HOSTTOOLS_NEW=1
