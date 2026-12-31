# stable-diffusion.cpp: Stable Diffusion / FLUX image generation in C/C++ on
# ggml (the sd-cli and sd-server commands and the library), computing on the CPU
# and, where a system has a Vulkan driver, on the GPU, with QNX's changes
# (patches/0001, from github.com/qnx-ports/stable-diffusion.cpp, carried to
# this newer commit). The commands download models over HTTPS with openssl.
VERSION=0_git20261227; GIT=https://github.com/leejet/stable-diffusion.cpp.git; COMMIT=400a53052b71177602590abfb33f8a39829d7d0a
DEPS="openssl"
BUILDSYS=cmake
# It carries its own ggml (libggml*.so, ggml.h), as stable-diffusion.cpp and
# whisper.cpp each do, in versions that are not interchangeable: each gets a
# prefix of its own, /usr/local/opt/stable-diffusion.cpp, its commands linked into bin/.
# The run path is that prefix's lib/, absolute: QNX's loader does not expand
# $ORIGIN (docs/porting-hazards.md).
OPT="$PREFIX/opt/stable-diffusion.cpp"
# Vulkan: the SDP has the loader (libvulkan.so.1) and its headers, the drivers
# come with a board's graphics packages -- a virtual machine or a board
# without one has no loader at all, and everything here still has to run
# there. So the backend is a module of its own,
# $OPT/lib/ggml/libggml-vulkan.so (patch 0002: GGML_VULKAN_MODULE), and neither
# it nor libstable-diffusion links the loader: they open libvulkan.so.1 at run
# time (patches 0003 and 0004: GGML_VULKAN_DLOPEN_LOADER). The CPU is the
# default; "--backend vulkan0" (or, for a part, "--backend vae=vulkan0") asks
# for the GPU and --list-devices names what there is (patch 0004). A quantized
# type whose tiles do not fit the GPU's shared memory (IQ2_S on a GPU with 16
# KiB) is left to the CPU (patch 0005).
# On a board the SDP's Vulkan loader needs QNX Screen running: without it the
# SDP's libraries end the process that opens a Vulkan device.
# The module needs ggml's symbols, so ggml is built as shared libraries in
# $OPT/lib (SD_BUILD_SHARED_GGML_LIB) instead of into libstable-diffusion.
# Shaders: ggml's own are compiled on the target when a pipeline is first
# used, by a Shaderc that upstream builds into the module from pinned source
# archives (ggml/src/ggml-vulkan/cmake/shaderc/sources.json). Those of
# stable-diffusion.cpp's extra operators are compiled while building, by a
# glslc for the build machine made from the same archives. do_patch fetches
# them, checks them against the SHA-256 in that file and lays them out as a
# Shaderc checkout: nothing is downloaded while building.
# CMAKE_TRY_COMPILE_PLATFORM_VARIABLES is the list of variables upstream
# forwards to the nested Shaderc build, whose find modules would otherwise
# take the target's python3 from the SDP.
VK_SHADERC="$SRC_DIR/stable-diffusion.cpp/vk-shaderc"
CMAKE_ARGS_EXTRA=( -DCMAKE_INSTALL_PREFIX="$OPT" -DCMAKE_INSTALL_RPATH="$OPT/lib" -DCMAKE_BUILD_WITH_INSTALL_RPATH=ON -DSD_BUILD_SHARED_LIBS=ON -DSD_BUILD_EXAMPLES=ON -DGGML_NATIVE=OFF -DGGML_OPENMP=OFF
                   -DSD_BUILD_SHARED_GGML_LIB=ON -DBUILD_SHARED_LIBS=ON
                   -DSD_VULKAN=ON -DGGML_VULKAN_MODULE=ON -DGGML_VULKAN_DLOPEN_LOADER=ON -DGGML_BACKEND_DIR="$OPT/lib/ggml"
                   -DGGML_VULKAN_SHADERC_SOURCE_DIR="$VK_SHADERC"
                   "-DCMAKE_TRY_COMPILE_PLATFORM_VARIABLES=PYTHON_EXECUTABLE;Python_EXECUTABLE;Python3_EXECUTABLE"
                   -DPYTHON_EXECUTABLE=/usr/bin/python3 -DPython_EXECUTABLE=/usr/bin/python3 -DPython3_EXECUTABLE=/usr/bin/python3 )
do_patch() {
  local name url sum f d
  while read -r name url sum; do
    f="$WS/dist/stable-diffusion.cpp-vk-$name-${url##*/}.tar.gz"
    case $name in shaderc) d="$VK_SHADERC";; *) d="$VK_SHADERC/third_party/$name";; esac
    [ -f "$f" ] || curl -fsSL --retry 3 -o "$f" "$url" || { rm -f "$f"; return 1; }
    echo "$sum  $f" | sha256sum -c --status || { echo "checksum mismatch: $f"; rm -f "$f"; return 1; }
    mkdir -p "$d" && tar xzf "$f" -C "$d" --strip-components=1 || return 1
  done < <(python3 -c 'import json, sys; [print(k, v["url"], v["sha256"]) for k, v in json.load(open(sys.argv[1])).items()]' \
             "$SRCROOT/ggml/src/ggml-vulkan/cmake/shaderc/sources.json")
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
}
# The default configuration of a CMake component, after the build machine's
# glslc.
do_configure() {
  _host_glslc && cmake -S "$S" -B "$B" -G Ninja \
    -DCMAKE_TOOLCHAIN_FILE="$TOOLCHAIN_DIR/qnx-$arch.cmake" -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF "${CMAKE_ARGS_EXTRA[@]}" \
    -DVulkan_GLSLC_EXECUTABLE="$B/vk-host/bin/glslc"
}
# The installed ggml CMake package lists every GGML_ cache variable, and with
# them the Shaderc source directory of this build: that line is taken out.
# The licences of what is built into the Vulkan module go with the package.
do_install() {
  DESTDIR="$STAGE" cmake --install "$B" || return 1
  sed -i '/^set(GGML_VULKAN_SHADERC_SOURCE_DIR /d' "$STAGE$OPT/lib/cmake/ggml/ggml-config.cmake" || return 1
  local n l="$STAGE$PREFIX/share/licenses/stable-diffusion.cpp"
  install -Dm644 "$S/LICENSE" "$l/LICENSE" && install -m644 "$VK_SHADERC/LICENSE" "$l/LICENSE.shaderc" || return 1
  install -m644 "$VK_SHADERC/third_party/glslang/LICENSE.txt" "$l/LICENSE.glslang" || return 1
  for n in spirv-tools spirv-headers; do
    install -m644 "$VK_SHADERC/third_party/$n/LICENSE" "$l/LICENSE.$n" || return 1
  done
  local p; mkdir -p "$STAGE$PREFIX/bin"
  for p in sd-cli sd-server; do [ -e "$STAGE$OPT/bin/$p" ] && ln -sf "../opt/stable-diffusion.cpp/bin/$p" "$STAGE$PREFIX/bin/$p"; done; return 0
}
