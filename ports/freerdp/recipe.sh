# freerdp: Remote Desktop Protocol (RDP) client library and the X11 client xfreerdp. Ported by request; see ports/freerdp/README.md.
VERSION=3.34.1; GIT=https://github.com/FreeRDP/FreeRDP.git; REF=3.34.1
# OpenSSL (TLS, NTLM, crypto), zlib, FFmpeg (H.264 for the graphics
# pipeline, audio codecs), jansson (WinPR JSON: Azure AD sign-in), libjpeg;
# for xfreerdp the X11 libraries with the extensions it uses (keyboard map,
# cursors, multi-monitor, input, render, randr, fixes).
DEPS="openssl zlib ffmpeg jansson libjpeg-turbo libx11 libxext libxkbfile libxcursor libxinerama libxi libxrender libxrandr libxfixes"
BUILDSYS=cmake
# The client only: no server, shadow server, proxy or samples (WITH_SERVER
# and friends). Not on QNX: Kerberos (not ported), PC/SC smart cards,
# CUPS printing, PulseAudio, FUSE (clipboard file transfer), USB redirection
# (urbdrc needs libusb hotplug and udev), Wayland and the SDL client (X11 is
# the desktop here). Xv: no libXv here. Man pages need xsltproc docbook.
# WITH_CCACHE=OFF: FreeRDP looks for ccache on its own and found the QNX
# ccache in the staging tree, which cannot run on the build machine.
CMAKE_ARGS_EXTRA=( -DBUILD_TESTING=OFF -DWITH_SERVER=OFF -DWITH_SAMPLE=OFF -DWITH_PROXY=OFF -DWITH_SHADOW=OFF
                   -DWITH_KRB5=OFF -DWITH_PCSC=OFF -DWITH_CUPS=OFF -DWITH_PULSE=OFF -DWITH_FUSE=OFF
                   -DCHANNEL_URBDRC=OFF -DWITH_WAYLAND=OFF -DWITH_CLIENT_SDL=OFF -DWITH_XV=OFF
                   -DWITH_MANPAGES=OFF -DWITH_X11=ON -DWITH_FFMPEG=ON -DWITH_SWSCALE=ON -DWITH_JPEG=ON
                   -DWITH_OPENH264=OFF -DWITH_WEBVIEW=OFF -DWITH_SIMD=ON -DWITH_CCACHE=OFF )
