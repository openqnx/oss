# llama.cpp: LLM inference in C/C++ on ggml -- the llama library, llama-cli,
# llama-server, llama-quantize and the other tools. CPU inference, and a Vulkan
# backend for systems that have a Vulkan driver.
# Upstream now tags releases v<major>.<minor>.<patch> next to the
# build tags bNNNN: v1.2.0 is b13368 (the same commit). The version is the
# v-tag; the build number is still given (LLAMA_BUILD_NUMBER), as the tools
# report it and the web UI below is named by it. b9006 (the base of QNX's own
# port, github.com/qnx-ports/llama.cpp) is kept in versions/0_b9006; its
# Vulkan patch is gone with the code it changed.
VERSION=1.2.0; GIT=https://github.com/ggml-org/llama.cpp.git; REF=v1.2.0
DEPS=""
BUILDSYS=cmake
# It carries its own ggml (libggml*.so, ggml.h), as stable-diffusion.cpp and
# whisper.cpp each do, in versions that are not interchangeable: each gets a
# prefix of its own, /usr/local/opt/llama.cpp, its commands linked into bin/.
# The run path is that prefix's lib/, absolute: QNX's loader does not expand
# $ORIGIN (docs/porting-hazards.md).
# No libcurl (models are given as files, not downloaded), no OpenMP (QNX's GCC
# has no OpenMP runtime: ggml's own thread pool).
OPT="$PREFIX/opt/llama.cpp"
# Vulkan: the SDP has the loader (libvulkan.so.1) and its headers, the drivers
# come with a board's graphics packages -- a virtual machine or a board
# without one has no loader at all, and everything here still has to run
# there. So the backend is not linked into libggml:
# - it is a module of its own, $OPT/lib/ggml/libggml-vulkan.so, which
#   ggml_backend_load_all() opens (patch 0004: GGML_VULKAN_MODULE). Upstream's
#   switch for that, GGML_BACKEND_DL, makes the CPU backend a module too and
#   leaves out the tools that link it; here the CPU backend stays linked and
#   registered as before, and the libraries keep their names and sonames;
# - the module does not link the loader either: it opens libvulkan.so.1 when
#   the backend starts and reports no device when there is none (patch 0005:
#   GGML_VULKAN_DLOPEN_LOADER), so loading it never fails for want of Vulkan.
# The tools open the module when they are given a device (--device Vulkan0,
# --list-devices names them; patch 0007 for llama-bench and llama-mtmd-cli); a
# program using the library calls ggml_backend_load_all(). Without that
# everything computes on the CPU.
# A quantized type whose tiles do not fit the GPU's shared memory (IQ2_S on a
# GPU with 16 KiB) is left to the CPU (patch 0006).
# On a board the SDP's Vulkan loader needs QNX Screen running: without it the
# SDP's libraries end the process that opens a Vulkan device.
# The shaders are compiled on the target when a pipeline is first used, by a
# Shaderc that upstream builds into the module from pinned source archives
# (ggml/src/ggml-vulkan/cmake/shaderc/sources.json: Shaderc v2026.4 with its
# glslang, SPIRV-Tools and SPIRV-Headers) -- hidden symbols, nothing installed,
# independent of the shaderc and glslang components. The build would download
# them while configuring: do_patch fetches the same four archives, checks them
# against the SHA-256 in that file and lays them out as a Shaderc checkout
# (GGML_VULKAN_SHADERC_SOURCE_DIR). The nested Shaderc build is given the
# build machine's Python through CMAKE_TRY_COMPILE_PLATFORM_VARIABLES, the
# list of variables upstream forwards to it: its find modules would otherwise
# take the target's python3 from the SDP.
VK_SHADERC="$SRC_DIR/llama.cpp/vk-shaderc"
CMAKE_ARGS_EXTRA=( -DCMAKE_INSTALL_PREFIX="$OPT" -DCMAKE_INSTALL_RPATH="$OPT/lib" -DCMAKE_BUILD_WITH_INSTALL_RPATH=ON -DBUILD_SHARED_LIBS=ON
                   -DLLAMA_BUILD_TESTS=OFF -DLLAMA_BUILD_EXAMPLES=OFF -DLLAMA_BUILD_TOOLS=ON -DLLAMA_BUILD_SERVER=ON
                   -DGGML_NATIVE=OFF -DGGML_OPENMP=OFF -DGGML_BACKEND_DL=OFF -DLLAMA_BUILD_NUMBER=13368
                   -DGGML_VULKAN=ON -DGGML_VULKAN_MODULE=ON -DGGML_VULKAN_DLOPEN_LOADER=ON -DGGML_BACKEND_DIR="$OPT/lib/ggml"
                   -DGGML_VULKAN_SHADERC_SOURCE_DIR="$VK_SHADERC"
                   "-DCMAKE_TRY_COMPILE_PLATFORM_VARIABLES=PYTHON_EXECUTABLE;Python_EXECUTABLE;Python3_EXECUTABLE"
                   -DPYTHON_EXECUTABLE=/usr/bin/python3 -DPython_EXECUTABLE=/usr/bin/python3 -DPython3_EXECUTABLE=/usr/bin/python3
                   -DLLAMA_BUILD_UI=OFF -DLLAMA_USE_PREBUILT_UI=OFF )
# llama-server's web UI is no longer in the source tree: upstream builds it
# with npm or downloads it from a Hugging Face bucket while building, by build
# number, falling back to "latest". Neither is wanted in a build here (no
# network while building, the same files every time): the bucket's archive for
# b13368 is fetched with the source, checked against its SHA-256 and unpacked
# where the build takes prebuilt assets first (ui/apps/chat/dist,
# scripts/ui-assets.cmake), and both other ways are switched off above.
LLAMA_UI_URL="https://huggingface.co/buckets/ggml-org/llama-ui/resolve/b13368/dist.tar.gz?download=true"
LLAMA_UI_SHA256=6362dd4391467b2fa53f2bfa4a4784cf248aab5c0f3c4a5240d76bcf4c25873e
do_patch() {
  local t="$WS/dist/llama.cpp-ui-b13368-dist.tar.gz" d="$SRCROOT/ui/apps/chat/dist"
  mkdir -p "$WS/dist"
  [ -f "$t" ] || curl -fsSL --retry 3 -o "$t" "$LLAMA_UI_URL" || { rm -f "$t"; return 1; }
  echo "$LLAMA_UI_SHA256  $t" | sha256sum -c --status || { echo "checksum mismatch: $t"; rm -f "$t"; return 1; }
  mkdir -p "$d" && tar xzf "$t" -C "$d" && [ -f "$d/index.html" ] || return 1
  # Shaderc and its three dependencies for the Vulkan backend (see above).
  local name url sum f
  while read -r name url sum; do
    f="$WS/dist/llama.cpp-vk-$name-${url##*/}.tar.gz"
    case $name in shaderc) d="$VK_SHADERC";; *) d="$VK_SHADERC/third_party/$name";; esac
    [ -f "$f" ] || curl -fsSL --retry 3 -o "$f" "$url" || { rm -f "$f"; return 1; }
    echo "$sum  $f" | sha256sum -c --status || { echo "checksum mismatch: $f"; rm -f "$f"; return 1; }
    mkdir -p "$d" && tar xzf "$f" -C "$d" --strip-components=1 || return 1
  done < <(python3 -c 'import json, sys; [print(k, v["url"], v["sha256"]) for k, v in json.load(open(sys.argv[1])).items()]' \
             "$SRCROOT/ggml/src/ggml-vulkan/cmake/shaderc/sources.json")
  [ -f "$VK_SHADERC/CMakeLists.txt" ] && [ -f "$VK_SHADERC/third_party/spirv-headers/CMakeLists.txt" ]
}
# The commands go to the prefix's bin/ and are linked into bin/: the llama-*
# tools and "llama", one program with the main tools as subcommands (app/).
# The installed ggml CMake package lists every GGML_ cache variable, and with
# them the Shaderc source directory of this build: that line is taken out.
# The licences of what is built into the Vulkan module go with the package.
do_install() {
  DESTDIR="$STAGE" cmake --install "$B" || return 1
  sed -i '/^set(GGML_VULKAN_SHADERC_SOURCE_DIR /d' "$STAGE$OPT/lib/cmake/ggml/ggml-config.cmake" || return 1
  local n l="$STAGE$PREFIX/share/licenses/llama.cpp"
  install -Dm644 "$S/LICENSE" "$l/LICENSE" && install -m644 "$VK_SHADERC/LICENSE" "$l/LICENSE.shaderc" || return 1
  install -m644 "$VK_SHADERC/third_party/glslang/LICENSE.txt" "$l/LICENSE.glslang" || return 1
  for n in spirv-tools spirv-headers; do
    install -m644 "$VK_SHADERC/third_party/$n/LICENSE" "$l/LICENSE.$n" || return 1
  done
  local p; mkdir -p "$STAGE$PREFIX/bin"
  for p in "$STAGE$OPT"/bin/llama "$STAGE$OPT"/bin/llama-*; do [ -e "$p" ] && ln -sf "../opt/llama.cpp/bin/${p##*/}" "$STAGE$PREFIX/bin/${p##*/}"; done; return 0
}
