# PySDL2: Python bindings for SDL2 written with ctypes (the sdl2 package:
# the SDL2 API as it is in C, also SDL2_image, SDL2_mixer, SDL2_ttf and
# SDL2_gfx when those libraries are installed) and sdl2.ext, a more Pythonic
# layer on top (windows, renderers, sprites, colours, pixel access).
# Pure Python: nothing is compiled, the SDL2 library is opened at import
# time. Built from the source distribution (scripts/lib/pywheel.sh), which
# takes the patch. Patch 0001: the libraries are opened by their file names
# when ctypes.util.find_library() finds nothing, which it never does on QNX
# (no ldconfig, no compiler on the target).
VERSION=0.9.17
TARBALL=https://files.pythonhosted.org/packages/d7/ff/8704d84ad4d25f0a7bf7912504f64575e432e8d57dfba2fe35f5b2db7e04/pysdl2-0.9.17.tar.gz
SHA256=48c6ef01a4eb123db5f7e46e1a1b565675755b07e615f3fe20a623c94735b52b
DEPS="python3 sdl2"
# Python modules are imported, not linked; libSDL2 is dlopen()ed.
RUNTIME_DEPS="python3 sdl2"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_sdist; }
do_build() { qnx_py_wheel_pure; }
do_install() { qnx_py_install; }
