# sdl2-compat: the SDL2 API implemented on top of SDL3 (the image's SDL2).
# Installs libSDL2-2.0 like the sdl2 component, so use one or the other.
VERSION=2.32.76; GIT=https://github.com/libsdl-org/sdl2-compat.git; REF=release-2.32.76
DEPS="sdl3"
# libSDL2 here loads libSDL3.so.0 with dlopen() at run time (it has no
# DT_NEEDED on it), so the package dependency on sdl3 has to be stated.
RUNTIME_DEPS="sdl3"
CONFLICTS="sdl2"
CMAKE_ARGS_EXTRA=( -DSDL2COMPAT_TESTS=OFF -DSDL2COMPAT_INSTALL_TESTS=OFF )
