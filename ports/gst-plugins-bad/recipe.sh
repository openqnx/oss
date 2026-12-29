VERSION=1.28.10
SRCROOT="$SRC_DIR/gstreamer"
SUBDIR=subprojects/gst-plugins-bad
# libsrtp: the srtpenc/srtpdec elements (SRTP/SRTCP, RFC 3711) for RTSP and
# RTP streaming and webrtcbin.
# libnice + usrsctp: webrtcbin (WebRTC peer connections: ICE through
# libnice, DTLS-SRTP media, data channels as SCTP inside DTLS) and the
# sctpenc/sctpdec elements.
# srt: srtsrc/srtsink. fluidsynth: fluiddec
# (MIDI to audio; needs a SoundFont at run time). libopenmpt: openmptdec
# (tracker modules). libdvdnav/libdvdread: rsndvdsrc/rsndvdbin (resindvd).
DEPS="gst-plugins-base x265 openh264 aom svt-av1 fdk-aac libwebp openssl pango cairo wayland wayland-protocols libdrm-headers libsrtp
      srt fluidsynth libopenmpt libdvdnav libdvdread libnice usrsctp"
BUILDSYS=meson
# This plugin set probes for well over a hundred optional dependencies, most of
# them desktop-Linux only. Turn the auto-detection off and name what we ported.
MESON_ARGS_EXTRA=(
  -Dtests=disabled -Dexamples=disabled -Ddoc=disabled -Dnls=enabled
  -Dauto_features=disabled
  -Dgpl=enabled
  # codecs we built from source in this workspace
  -Dx265=enabled -Dopenh264=enabled -Daom=enabled
  -Dsvtav1=enabled -Dfdkaac=enabled -Dwebp=enabled
  -Dsrtp=enabled
  # webrtcbin with its DTLS elements (OpenSSL). The build makes the sctp
  # plugin mandatory with webrtc; it is linked against the usrsctp component
  # (libusrsctp.so.2) instead of the copy inside the plugin set, which has
  # no QNX configuration ("Unknown system: qnx").
  -Dwebrtc=enabled -Dsctp=enabled -Dsctp-internal-usrsctp=disabled
  -Ddtls=enabled
  -Dsrt=enabled -Dfluidsynth=enabled -Dopenmpt=enabled -Dresindvd=enabled
  # pure-C element sets with no external dependency
  -Dvideoparsers=enabled -Dmpegtsdemux=enabled -Dmpegtsmux=enabled
  -Dmpegpsmux=enabled -Dclosedcaption=enabled -Dcodecalpha=enabled
  -Dcodectimestamper=enabled -Dinterlace=enabled -Divfparse=enabled -Divtc=enabled
  -Djpegformat=enabled -Dmxf=enabled -Dpcapparse=enabled -Dsdp=enabled
  -Dsegmentclip=enabled -Dsiren=enabled -Dspeed=enabled -Dsubenc=enabled
  -Dtimecode=enabled -Dvideofilters=enabled -Dvideoframe_audiolevel=enabled
  -Daudiobuffersplit=enabled -Daudiolatency=enabled
  -Daudiomixmatrix=enabled -Dautoconvert=enabled -Dbayer=enabled
  -Dcamerabin2=enabled -Ddebugutils=enabled -Dfieldanalysis=enabled
  -Dfreeverb=enabled -Dgaudieffects=enabled -Dgeometrictransform=enabled
  -Dinter=enabled -Dproxy=enabled -Drawparse=enabled -Dremovesilence=enabled
  -Dsmooth=enabled -Dspeed=enabled -Dvideosignal=enabled -Dwebrtcdsp=disabled
  -Dwayland=enabled
  # libgstmse (Media Source Extensions library): built unconditionally up to
  # 1.26; 1.28 made it the feature option 'mse', which auto_features=disabled turns off
  -Dmse=enabled
)
# waylandsink (video in a window on the desktop: labwc / any Wayland
# compositor) needs only drm_fourcc.h from libdrm; the SDP's libdrm.so is
# found through scripts/lib/sdp-pc.sh, as for wlroots.
source "$WS/scripts/lib/sdp-pc.sh"
do_configure() { qnx_sdp_pc && qnx_meson_setup; }


# y4m (y4mdec) moved to gst-plugins-good in 1.28: enabled there.
# GStreamer 1.26 requires meson >= 1.4, newer than the build image's default
HOSTTOOLS_NEW=1
