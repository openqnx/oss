VERSION=3.4.22; GIT=https://github.com/libsdl-org/SDL.git; REF=release-3.4.22
# Also linked at run time (found by scripts/gen-dependency-index): libiconv libxtst
DEPS="libx11 libxext libxcursor libxi libxfixes libxrandr libxrender libxscrnsaver libxkbcommon libiconv libxtst"
BUILDSYS=cmake
# Video: SDL's QNX Screen driver ("qnx") first, with OpenGL ES through the
# SDP's EGL/GLESv2 -- the SDL2 recipe's driver (patch 0002 brings its fixes
# to SDL3's driver interface; as shipped, src/video/qnx does not even
# compile against SDL3). CheckQNXScreen needs EGL, so SDL_OPENGLES=ON: it
# finds the SDP's <EGL/egl.h>, <GLES2/gl2.h> and <screen/screen.h>, and
# libSDL3 links libscreen.so.1 and libEGL.so.1 and opens libGLESv2.so.1 at
# run time (QNX OS libraries: Screen images have them in /system/lib,
# target-bootstrap copies them to vanilla ones; scripts/check-sdp-leak
# allows them). It also builds SDL3's GLES2 renderer.
# X11 stays built, after Screen (patch 0003 moves "qnx" ahead of "x11" in
# SDL's driver list): with no Screen running the qnx driver steps aside and
# X11 is next, and SDL_VIDEO_DRIVER=x11 picks it on purpose (programs under
# an X server). Its windows have no OpenGL ES -- QNX's EGL takes Screen
# windows only -- so X11 draws with the software renderer, as before.
# Wayland stays off: SDL3's Wayland check requires "wayland-egl" and an EGL
# that presents on a wl_display, which the SDP's Screen-only EGL cannot do
# (and Mesa's EGL is kept out of library paths, ports/mesa/README.md).
# Desktop GL and Vulkan stay off. Headless: SDL_VIDEO_DRIVER=dummy|offscreen.
CMAKE_ARGS_EXTRA=( -DSDL_SHARED=ON -DSDL_STATIC=OFF
                   -DSDL_TEST_LIBRARY=OFF -DSDL_TESTS=OFF -DSDL_EXAMPLES=OFF
                   -DSDL_X11=ON -DSDL_X11_SHARED=OFF -DSDL_WAYLAND=OFF
                   -DSDL_KMSDRM=OFF -DSDL_RPI=OFF
                   -DSDL_OPENGL=OFF -DSDL_OPENGLES=ON -DSDL_VULKAN=OFF
                   -DSDL_PULSEAUDIO=OFF -DSDL_ALSA=ON -DSDL_ALSA_SHARED=OFF
                   -DSDL_JACK=OFF -DSDL_PIPEWIRE=OFF -DSDL_SNDIO=OFF
                   -DSDL_LIBUDEV=OFF -DSDL_DBUS=OFF -DSDL_IBUS=OFF )
