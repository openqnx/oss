# whisper.cpp: OpenAI Whisper speech recognition in C/C++ on ggml (the library,
# whisper-cli, the server), computing on the CPU and, where a system has a
# Vulkan driver, on the GPU, with QNX's changes
# (patches/0001, from github.com/qnx-ports/whisper.cpp, carried over to
# the upstream release; COMMIT is the commit of the v1.9.6 tag).
VERSION=1.9.6; GIT=https://github.com/ggml-org/whisper.cpp.git; COMMIT=96ec4d9823e9d0211944172da35f9f29134af990
DEPS=""
BUILDSYS=cmake
# It carries its own ggml (libggml*.so, ggml.h), as stable-diffusion.cpp and
# whisper.cpp each do, in versions that are not interchangeable: each gets a
# prefix of its own, /usr/local/opt/whisper.cpp, its commands linked into bin/.
# The run path is that prefix's lib/, absolute: QNX's loader does not expand
# $ORIGIN (docs/porting-hazards.md).
OPT="$PREFIX/opt/whisper.cpp"
# Vulkan: the SDP has the loader (libvulkan.so.1) and its headers, the drivers
# come with a board's graphics packages -- a virtual machine or a board
# without one has no loader at all, and everything here still has to run
# there. So the backend is a module of its own,
# $OPT/lib/ggml/libggml-vulkan.so, which ggml_backend_load_all() opens (patch
# 0002: GGML_VULKAN_MODULE), and it does not link the loader: it opens
# libvulkan.so.1 when the backend starts (patch 0003:
# GGML_VULKAN_DLOPEN_LOADER). The commands compute on the CPU unless they are
# given -ug/--use-gpu or a device number, -dev N (patch 0004); a program using
# the library calls ggml_backend_load_all() before whisper_init_*().
# Voice activity detection always computes on the CPU (patch 0006), and a
# quantized type whose tiles do not fit the GPU's shared memory (IQ2_S on a
# GPU with 16 KiB) is left to the CPU (patch 0005).
# On a board the SDP's Vulkan loader needs QNX Screen running: without it the
# SDP's libraries end the process that opens a Vulkan device.
# This ggml compiles its shaders to SPIR-V while building, with glslc. The
# build image has none, so one is built for the build machine from the sources
# below: Shaderc v2026.4 and the glslang, SPIRV-Tools and SPIRV-Headers it is
# tested with, the archives later ggml releases pin for the same shaders. The
# backend also needs the SPIRV-Headers package at compile time (headers only).
# do_patch fetches and checks them: nothing is downloaded while building.
VK_SHADERC="$SRC_DIR/whisper.cpp/vk-shaderc"
CMAKE_ARGS_EXTRA=( -DCMAKE_INSTALL_PREFIX="$OPT" -DCMAKE_INSTALL_RPATH="$OPT/lib" -DCMAKE_BUILD_WITH_INSTALL_RPATH=ON -DBUILD_SHARED_LIBS=ON -DGGML_STATIC=OFF -DWHISPER_BUILD_TESTS=OFF -DWHISPER_BUILD_EXAMPLES=ON
                   -DWHISPER_BUILD_SERVER=ON -DWHISPER_SDL2=OFF -DGGML_NATIVE=OFF -DGGML_OPENMP=OFF -DWHISPER_CURL=OFF
                   -DWHISPER_BUILD_IS_DEV=OFF
                   -DGGML_VULKAN=ON -DGGML_VULKAN_MODULE=ON -DGGML_VULKAN_DLOPEN_LOADER=ON -DGGML_BACKEND_DIR="$OPT/lib/ggml" )
# WHISPER_BUILD_IS_DEV=OFF: this is a release tag; left at its default the
# build calls itself "1.9.6-dev" (whisper_version(), whisper.pc).
do_patch() {
  local name url sum f d
  while read -r name url sum; do
    f="$WS/dist/whisper.cpp-vk-$name-${url##*/}.tar.gz"
    case $name in shaderc) d="$VK_SHADERC";; *) d="$VK_SHADERC/third_party/$name";; esac
    [ -f "$f" ] || curl -fsSL --retry 3 -o "$f" "$url" || { rm -f "$f"; return 1; }
    echo "$sum  $f" | sha256sum -c --status || { echo "checksum mismatch: $f"; rm -f "$f"; return 1; }
    mkdir -p "$d" && tar xzf "$f" -C "$d" --strip-components=1 || return 1
  done <<'EOF'
shaderc https://codeload.github.com/google/shaderc/tar.gz/b64fd42c4a2a9d501c47aca5d3571f7673a5e9cc b0f73c2f50df5f24e78fae6d04f1e95131c65ea3ea13fd8998a317a5d632a51f
glslang https://codeload.github.com/KhronosGroup/glslang/tar.gz/e1b562a8bed273a02f30b59b66a5d499793cede5 907174a24713c6202c146f164bf81783f1fbc79c8cb821a30f18f159eb980312
spirv-tools https://codeload.github.com/KhronosGroup/SPIRV-Tools/tar.gz/ef96ed763b43b59b33b31b362f09a02b729fa1c9 82c62146083fd558735a3171cf97cfc47903ca7d368482e87f94bd44883c0f00
spirv-headers https://codeload.github.com/KhronosGroup/SPIRV-Headers/tar.gz/04fd3caa1e8267e4d95c806cad901181728e1006 392f4801409aad9c4f1b77745f179952fd6264e4c8bd0fc1bc45dfa6807bf6d0
EOF
  [ -f "$VK_SHADERC/CMakeLists.txt" ] && [ -f "$VK_SHADERC/third_party/spirv-headers/CMakeLists.txt" ]
}
# glslc for the build machine, from the Shaderc sources of do_patch, into
# $B/vk-host.
_host_env() { env -u CC -u CXX -u CPP -u AR -u LD -u CFLAGS -u CXXFLAGS -u CPPFLAGS -u LDFLAGS -u CMAKE_TOOLCHAIN_FILE "$@"; }
_host_glslc() {
  local H="$B/vk-host"
  _host_env cmake -S "$VK_SHADERC" -B "$H/build" -G Ninja -DCMAKE_BUILD_TYPE=Release \
      -DCMAKE_C_COMPILER=/usr/bin/gcc -DCMAKE_CXX_COMPILER=/usr/bin/g++ \
      -DPython_EXECUTABLE=/usr/bin/python3 -DPython3_EXECUTABLE=/usr/bin/python3 -DPYTHON_EXECUTABLE=/usr/bin/python3 \
      -DSHADERC_SKIP_TESTS=ON -DSHADERC_SKIP_EXAMPLES=ON -DSHADERC_SKIP_COPYRIGHT_CHECK=ON -DCMAKE_SKIP_INSTALL_RULES=ON \
      -DSPIRV_SKIP_TESTS=ON -DENABLE_GLSLANG_BINARIES=OFF -DBUILD_SHARED_LIBS=OFF \
    && _host_env cmake --build "$H/build" -j"$(nproc)" --target glslc_exe \
    && install -D "$H/build/glslc/glslc" "$H/bin/glslc" || return 1
  _host_env cmake -S "$VK_SHADERC/third_party/spirv-headers" -B "$H/build-headers" -G Ninja -DCMAKE_INSTALL_PREFIX="$H" \
      -DCMAKE_C_COMPILER=/usr/bin/gcc -DCMAKE_CXX_COMPILER=/usr/bin/g++ -DSPIRV_HEADERS_ENABLE_TESTS=OFF \
    && _host_env cmake --install "$H/build-headers"
}
# The default configuration of a CMake component, after the build machine's
# glslc and SPIRV-Headers.
do_configure() {
  _host_glslc && cmake -S "$S" -B "$B" -G Ninja \
    -DCMAKE_TOOLCHAIN_FILE="$TOOLCHAIN_DIR/qnx-$arch.cmake" -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF "${CMAKE_ARGS_EXTRA[@]}" \
    -DVulkan_GLSLC_EXECUTABLE="$B/vk-host/bin/glslc" -DSPIRV-Headers_DIR="$B/vk-host/share/cmake/SPIRV-Headers"
}
do_install() {
  DESTDIR="$STAGE" cmake --install "$B" || return 1
  local p; mkdir -p "$STAGE$PREFIX/bin"
  # The Silero voice-activity model the project tests with and its JFK
  # speech sample (both small): to try it, and for the test.
  install -Dm644 "$S/models/for-tests-silero-v6.2.0-ggml.bin" "$STAGE$OPT/share/models/ggml-silero-v6.2.0.bin" || return 1
  install -Dm644 "$S/samples/jfk.wav" "$STAGE$OPT/share/samples/jfk.wav" || return 1
  for p in whisper-cli whisper-server; do [ -e "$STAGE$OPT/bin/$p" ] && ln -sf "../opt/whisper.cpp/bin/$p" "$STAGE$PREFIX/bin/$p"; done; return 0
}
