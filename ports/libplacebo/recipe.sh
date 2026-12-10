# libplacebo: the GPU video rendering library of mpv -- scaling, colour
# management, tone mapping, HDR, frame mixing, as GLSL shaders run through
# a small GPU abstraction. mpv requires it (>= 7.387.0), for both of its
# GPU video outputs and for its colour-space helpers.
# The git tag, not a release archive: the build takes glad (the OpenGL
# loader generator), Jinja and MarkupSafe (glad's and the GLSL
# preprocessor's templates) and fast_float from the repository's
# submodules under 3rdparty/, and the archives do not carry them.
VERSION=7.387.0; GIT=https://code.videolan.org/videolan/libplacebo.git; REF=v7.387.0
DEPS="lcms2"
BUILDSYS=meson
# - opengl: the one renderer built. Its loader (glad: desktop GL, GLES and
#   EGL in one header) is generated at build time by the build machine's
#   python3 from the submodules (meson.build puts 3rdparty/{glad,jinja/src,
#   markupsafe/src} on PYTHONPATH: no Python module has to be installed).
#   Nothing of GL is linked: the application hands in its context and its
#   function loader.
# - gl-proc-addr off: libplacebo's own loader (dlopen/dlsym of the GL
#   library) is only offered when meson finds a libdl
#   (src/opengl/meson.build: cc.find_library('dl')), and QNX has none --
#   dlopen() is in libc. mpv passes its own loader (eglGetProcAddress), so
#   nothing is lost for it.
# - vulkan, d3d11 off, and with them the SPIR-V compilers (shaderc, glslang:
#   only those two renderers need SPIR-V; the OpenGL renderer takes GLSL).
#   The Vulkan headers in 3rdparty/ are still on the include path -- the
#   public <libplacebo/vulkan.h> is installed either way -- but no Vulkan
#   code is built and libplacebo.pc says pl_has_vulkan=0.
# - lcms: ICC profiles (lcms2). dovi: Dolby Vision reshaping, built in;
#   libdovi (a Rust library, RPU parsing) is not ported.
# - xxhash off: the internal SipHash is used. With it on, meson.build adds
#   the "includedir" variable of libxxhash.pc to the include path, which in
#   this cross build is /usr/local/include of the build machine.
# - unwind off (no libunwind in DEPS; QNX has no <execinfo.h> either, so
#   libplacebo's own crash backtraces are simply not printed).
# - no demos (SDL/GLFW windows, the plplay player), no tests, no benchmarks.
MESON_ARGS_EXTRA=( -Dopengl=enabled -Dgl-proc-addr=disabled
                   -Dvulkan=disabled -Dvk-proc-addr=disabled -Dd3d11=disabled
                   -Dshaderc=disabled -Dglslang=disabled
                   -Dlcms=enabled -Ddovi=enabled -Dlibdovi=disabled
                   -Dxxhash=disabled -Dunwind=disabled
                   -Ddemos=false -Dtests=false -Dbench=false -Dfuzz=false )
