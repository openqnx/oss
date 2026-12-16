# gz-rendering: Gazebo's rendering abstraction -- scenes, visuals, cameras
# (RGB, depth, thermal, segmentation, bounding-box, wide-angle), GPU rays,
# lights, materials, markers, heightmaps and particle emitters -- with the
# render engines as plugins loaded at run time.
VERSION=10.1.0; GIT=https://github.com/gazebosim/gz-rendering.git; REF=gz-rendering10_10.1.0
DEPS="gz-cmake gz-utils gz-math gz-common gz-plugin eigen ogre-next mesa"
# The package needs Mesa at run time (the ogre2 engine needs libEGL_mesa.so.1
# and libGLESv2_mesa.so.2), and has to say so: Mesa's libraries are under its
# private prefix, which no package provides by library name, so the
# dependency is not found from the libraries the way the others are. Without
# Mesa installed the engine library does not load ("Library cannot be found").
RUNTIME_DEPS="mesa"
# Engines: ogre2 (gz-rendering-ogre2, Gazebo's default) on ogre-next 2.3,
# headless: OpenGL 3+ through Mesa's EGL (pbuffers on llvmpipe), no GLX
# (USE_GLX=OFF; QNX has no X11). The ogre (OGRE 1.x) engine is not built
# and gz-cmake skips it, as it does any engine whose library is missing.
# OpenGL: QNX has EGL and OpenGL ES but no desktop libGL/libOpenGL, so
# patch 0001 looks for the EGL and GLES2 components on QNX (required by the
# engine components only). They are pointed at Mesa's libraries -- the ones
# ogre-next's render system uses -- so the ogre2 engine never loads the
# SDP's EGL next to Mesa's; the engine library carries Mesa's library
# directory as run path (Mesa is never on the default library path).
# FREEIMAGE_RUNS: the answer of gz-cmake's FreeImage version check (a test
# program returning 1 for FreeImage >= 3.9), which cannot run when cross-
# compiling; this tree's freeimage is 3.18.
CMAKE_ARGS_EXTRA=( -DBUILD_DOCS=OFF -DFREEIMAGE_RUNS=1 -DFREEIMAGE_RUNS__TRYRUN_OUTPUT= -DUSE_GLX=OFF
  -DOPENGL_egl_LIBRARY="$STAGE_SYSROOT$PREFIX/opt/mesa/lib/libEGL_mesa.so"
  -DOPENGL_gles2_LIBRARY="$STAGE_SYSROOT$PREFIX/opt/mesa/lib/libGLESv2_mesa.so"
  -DOPENGL_EGL_INCLUDE_DIR="$STAGE_SYSROOT$PREFIX/opt/mesa/include"
  -DOPENGL_GLES2_INCLUDE_DIR="$STAGE_SYSROOT$PREFIX/opt/mesa/include"
  -DCMAKE_INSTALL_RPATH="$PREFIX/opt/mesa/lib" )
# Upstream installs the engine library twice, in lib/ (to link against) and
# in lib/gz-rendering-10/engine-plugins/ (where the engine manager looks):
# two identical copies of one soname. Keep the lib/ copy and make the
# engine-plugins entries symbolic links to it, so one file exists. Every
# link names the library file itself (libgz-rendering-ogre2.so.10.1.0),
# never lib/'s unversioned name: that one is the link-time name, which the
# -dev package carries, and the engine manager opens the unversioned name
# in engine-plugins/ -- with only the runtime package installed the link
# would lead nowhere and the engine would not be found.
do_install() {
  DESTDIR="$STAGE" cmake --install "$B"
  local e="$STAGE$PREFIX/lib/gz-rendering-10/engine-plugins" f
  for f in "$e"/libgz-rendering-*.so*; do
    [ -e "$STAGE$PREFIX/lib/$(basename "$f")" ] || continue
    rm -f "$f"; ln -s "../../$(basename "$(readlink -f "$STAGE$PREFIX/lib/$(basename "$f")")")" "$f"
  done
}
