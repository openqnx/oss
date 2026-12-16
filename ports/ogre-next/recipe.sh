# ogre-next: OGRE-Next 2.3, the 3D engine gz-rendering's default "ogre2"
# render engine is built on -- the scene manager with HLMS materials (PBS,
# Unlit), compositor, overlays, planar reflections, mesh LOD, the ParticleFX
# plugin and the command-line mesh tool (OgreMeshTool) -- with the OpenGL 3+
# render system in its headless EGL form (pbuffers, no window system).
VERSION=2.3.3; GIT=https://github.com/OGRECave/ogre-next.git; REF=v2.3.3
DEPS="mesa freetype zlib rapidjson freeimage"
# The package needs Mesa at run time (RenderSystem_GL3Plus needs
# libEGL_mesa.so.1), and has to say so: Mesa's libraries are under its
# private prefix, which no package provides by library name, so the
# dependency is not found from the libraries the way the others are.
RUNTIME_DEPS="mesa"
# QNX has no desktop OpenGL of its own (the SDP's EGL gives OpenGL ES only):
# the GL3+ render system runs on Mesa (ports/mesa: OpenGL 4.6 core on
# llvmpipe, under /usr/local/opt/mesa), through EGL. OGRE_CONFIG_UNIX_NO_X11
# makes OGRE take every GL entry point from eglGetProcAddress (no libGL, which
# Mesa without GLX does not have) and OGRE_GLSUPPORT_USE_EGL_HEADLESS selects
# the EGL device/pbuffer windowing. FindOpenGL is pointed at Mesa's libEGL and
# headers (the "legacy" libGL variables: that library is what the render
# system needs at run time), and the libraries carry Mesa's library
# directory as run path -- Mesa is never on the default library path, a
# program opts in.
# OGRE_USE_NEW_PROJECT_NAME: libOgreNext*.so, include/OGRE-Next, OGRE-Next.pc
# (as Linux distributions package 2.3), so nothing clashes with the OGRE 1.12
# that RViz carries (libOgreMain.so.1.12).
# No samples, unit tests, Vulkan or GLES render systems.
CMAKE_ARGS_EXTRA=( -DOGRE_USE_NEW_PROJECT_NAME=ON -DOGRE_STATIC=OFF
  -DOGRE_BUILD_SAMPLES2=OFF -DOGRE_BUILD_TESTS=OFF -DOGRE_BUILD_TOOLS=ON
  -DOGRE_BUILD_RENDERSYSTEM_GL3PLUS=ON -DOGRE_BUILD_RENDERSYSTEM_VULKAN=OFF -DOGRE_BUILD_RENDERSYSTEM_GLES2=OFF
  -DOGRE_CONFIG_UNIX_NO_X11=ON -DOGRE_GLSUPPORT_USE_GLX=OFF -DOGRE_GLSUPPORT_USE_EGL_HEADLESS=ON
  -DOGRE_BUILD_COMPONENT_PLANAR_REFLECTIONS=ON -DOGRE_BUILD_COMPONENT_OVERLAY=ON
  -DOGRE_BUILD_COMPONENT_HLMS_PBS=ON -DOGRE_BUILD_COMPONENT_HLMS_UNLIT=ON
  -DOGRE_CONFIG_ENABLE_FREEIMAGE=ON -DOGRE_CONFIG_ENABLE_JSON=ON
  -DOGRE_INSTALL_SAMPLES=OFF -DOGRE_INSTALL_DOCS=OFF -DOGRE_BUILD_DOCS=OFF
  -DOpenGL_GL_PREFERENCE=LEGACY
  -DOPENGL_gl_LIBRARY="$STAGE_SYSROOT$PREFIX/opt/mesa/lib/libEGL_mesa.so"
  -DOPENGL_INCLUDE_DIR="$STAGE_SYSROOT$PREFIX/opt/mesa/include"
  -DEGL_egl_LIBRARY="$STAGE_SYSROOT$PREFIX/opt/mesa/lib/libEGL_mesa.so"
  -DEGL_INCLUDE_DIR="$STAGE_SYSROOT$PREFIX/opt/mesa/include"
  -DCMAKE_INSTALL_RPATH="$PREFIX/opt/mesa/lib" -DCMAKE_SKIP_INSTALL_RPATH=OFF )
