# SDL3_ttf: TrueType/OpenType text rendering for SDL3, the SDL3 counterpart
# of sdl2-ttf. Its own soname (libSDL3_ttf.so.0) and headers (SDL3_ttf/), so
# it installs next to sdl2-ttf.
VERSION=3.2.2; GIT=https://github.com/libsdl-org/SDL_ttf.git; REF=release-3.2.2
DEPS="sdl3 freetype harfbuzz"
# FreeType and HarfBuzz (text shaping) from the ported libraries, no vendored
# copies; SDLTTF_STRICT=ON makes a missing one a configure error. PlutoSVG
# (colour emoji in SVG-in-OpenType fonts) is off: not ported here; other
# colour fonts still render through FreeType. Samples are not built.
CMAKE_ARGS_EXTRA=( -DBUILD_SHARED_LIBS=ON -DSDLTTF_SAMPLES=OFF -DSDLTTF_VENDORED=OFF
                   -DSDLTTF_STRICT=ON -DSDLTTF_HARFBUZZ=ON -DSDLTTF_PLUTOSVG=OFF )
