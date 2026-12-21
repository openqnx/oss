# SDL3_net: portable TCP/UDP networking for SDL3, the SDL3 counterpart of
# sdl2-net. SDL_net 3 is a new, non-blocking API (NET_*) with its own soname
# (libSDL3_net.so.0) and headers (SDL3_net/), so it installs next to sdl2-net.
# It uses the BSD socket path; local addresses come from getifaddrs(), which
# QNX has (Linux uses netlink instead). The sample programs are not built.
VERSION=3.2.0; GIT=https://github.com/libsdl-org/SDL_net.git; REF=release-3.2.0
DEPS="sdl3"
CMAKE_ARGS_EXTRA=( -DBUILD_SHARED_LIBS=ON -DSDLNET_SAMPLES=OFF )
