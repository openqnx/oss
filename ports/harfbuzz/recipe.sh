VERSION=15.2.0; GIT=https://github.com/harfbuzz/harfbuzz.git; REF=15.2.0
# HarfBuzz 15 (10.1.0 kept in versions/): the soname stays libharfbuzz.so.0
# (the file is .so.0.61520.0; HarfBuzz keeps its ABI), so its users need no
# rebuild. 15 changed behaviour: scaled glyph extents round outward, empty
# glyphs have zero extents, and the deprecated hb_font_set_face() does
# nothing (no dependent port calls it).
# New libraries, built (no new dependencies): harfbuzz-raster (glyph
# rasterizer, PNG in/out with libpng), harfbuzz-vector (SVG/PDF output,
# zlib) and harfbuzz-gpu (GLSL shader sources and glyph encoding; it does not
# link GL). png and zlib are named, not "auto": both are already in
# HarfBuzz's closure through freetype. The GLFW/GLEW demo is off.
DEPS="freetype glib icu graphite2 libpng zlib"
BUILDSYS=meson
MESON_ARGS_EXTRA=( -Dtests=disabled -Ddocs=disabled -Dbenchmark=disabled
                   -Dutilities=disabled -Dintrospection=disabled
                   -Dfreetype=enabled -Dglib=enabled -Dicu=enabled
                   -Dgraphite2=enabled -Dcairo=disabled -Dchafa=disabled
                   -Dpng=enabled -Dzlib=enabled
                   -Draster=enabled -Dvector=enabled -Dgpu=enabled -Dgpu_demo=disabled )
