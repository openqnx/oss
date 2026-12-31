# KTX-Software: the Khronos texture container (KTX 1 and 2) -- libktx for
# programs that load textures, and the ktx, toktx, ktxsc, ktxinfo, ktx2check and
# ktx2ktx2 tools, with the Basis Universal and ASTC encoders. CPU only: the
# OpenGL and Vulkan upload functions of libktx work on the context or device the
# program made, and find the functions with dlsym().
VERSION=4.4.2; GIT=https://github.com/KhronosGroup/KTX-Software.git; REF=v4.4.2
DEPS="zstd"
BUILDSYS=cmake
# KTX_FEATURE_ETC_UNPACK=OFF: external/etcdec/etcdec.cxx is under an Ericsson
# licence that is not open source. Without it ETC1/ETC2 textures are loaded and
# transcoded to as before; only unpacking them to RGB on the CPU is missing
# (ktxLoadError KTX_UNSUPPORTED_FEATURE).
# x86_64: for every processor (SSE2). Upstream's default needs AVX2 for the ASTC
# codec and SSE4.1 for the Basis encoder.
# KTX_GIT_VERSION_FULL: no version from git at build time.
CMAKE_ARGS_EXTRA=( -DBUILD_SHARED_LIBS=ON -DKTX_GIT_VERSION_FULL=v4.4.2
                   -DKTX_FEATURE_ETC_UNPACK=OFF -DKTX_FEATURE_TOOLS=ON -DKTX_FEATURE_TESTS=OFF
                   -DKTX_FEATURE_TOOLS_CTS=OFF -DKTX_FEATURE_DOC=OFF -DKTX_FEATURE_JNI=OFF
                   -DKTX_FEATURE_PY=OFF -DKTX_FEATURE_LOADTEST_APPS=OFF
                   -DBASISU_SUPPORT_SSE=OFF -DBASISU_SUPPORT_OPENCL=OFF )
[ "$QNX_ARCH" = x86_64 ] && CMAKE_ARGS_EXTRA+=( -DASTCENC_ISA_SSE2=ON )
# The licence texts of the parts that are compiled in.
do_install() {
  DESTDIR="$STAGE" cmake --install "$B" || return 1
  install -d "$STAGE$PREFIX/share/licenses/ktx-software" || return 1
  local l
  install -m 644 "$SRCROOT/LICENSE.md" "$STAGE$PREFIX/share/licenses/ktx-software/" || return 1
  for l in Apache-2.0 BSD-2-Clause BSD-3-Clause BSL-1.0 MIT Zlib; do
    install -m 644 "$SRCROOT/LICENSES/$l.txt" "$STAGE$PREFIX/share/licenses/ktx-software/" || return 1
  done
}
