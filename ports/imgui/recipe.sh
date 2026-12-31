# Dear ImGui: immediate mode user interfaces for tools, debug panels and
# visualisation. Upstream ships sources without a build; the CMakeLists.txt
# here (ports/imgui/imgui-CMakeLists.txt) makes:
#   libimgui          the library, the demo window and imgui_stdlib
#   libimgui_sdl2     platform + SDL_Renderer backend for SDL2
#   libimgui_sdl3     platform + SDL_Renderer backend for SDL3
#   libimgui_qnx      QNX Screen platform backend + OpenGL ES 3 renderer
# The SDL_Renderer backends work without a GPU (SDL_RENDER_DRIVER=software) and
# without a display (SDL's dummy driver). libimgui_qnx is the one that uses the
# GPU; a program gets it only by linking it. All backends are also installed as
# source, in /usr/local/share/imgui, among them Vulkan and GLFW: on QNX, GLFW's
# Wayland windows have no OpenGL, so only Vulkan could draw in them.
# The interface changes with every release: the soname is the full version.
VERSION=1.93.1; GIT=https://github.com/ocornut/imgui.git; REF=v1.93.1
DEPS="sdl2 sdl3"
BUILDSYS=cmake
do_patch() { cp "$RECIPE_DIR/imgui/imgui-CMakeLists.txt" "$SRCROOT/CMakeLists.txt"; }
# SDL2 from the sdl2 component's own package root: sdl2-compat installs the same
# files over it in staging.
CMAKE_ARGS_EXTRA=( -DBUILD_SHARED_LIBS=ON
                   -DSDL2_DIR="$WS/pkgroot/$QNX_ARCH/sdl2$PREFIX/lib/cmake/SDL2" )
