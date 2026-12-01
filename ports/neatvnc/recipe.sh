# neatvnc: a VNC (RFB) server library: Tight, ZRLE, Raw and JPEG-based
# encodings done in a thread pool, damage tracking, TLS (VeNCrypt) and RSA-AES
# authentication, WebSocket transport. wayvnc is built on it.
VERSION=1.0.4; GIT=https://github.com/any1/neatvnc.git; REF=v1.0.4
DEPS="aml pixman zlib libjpeg-turbo gnutls nettle gmp libdrm-headers"
BUILDSYS=meson
# - jpeg, tls, nettle: on (Tight JPEG, VeNCrypt, RSA-AES and Apple DH);
# - gbm and h264 off: both need GPU buffers (GBM, a hardware or FFmpeg VAAPI
#   encoder); the frame buffers here are CPU memory;
# - drm_include_path: only drm_fourcc.h is needed (pixel format codes), taken
#   from libdrm-headers instead of asking pkg-config for a libdrm library.
MESON_ARGS_EXTRA=( -Djpeg=enabled -Dtls=enabled -Dnettle=enabled
                   -Dgbm=disabled -Dh264=disabled
                   "-Ddrm_include_path=$STAGE$PREFIX/include/libdrm-uapi"
                   -Dtests=false -Dexamples=false -Dbenchmarks=false )
