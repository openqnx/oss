# llama.cpp: LLM inference in C/C++ on ggml -- the llama library, llama-cli,
# llama-server, llama-quantize and the other tools, CPU inference.
# Upstream now tags releases v<major>.<minor>.<patch> next to the
# build tags bNNNN: v1.1.1 is b12977 (the same commit). The version is the
# v-tag; the build number is still given (LLAMA_BUILD_NUMBER), as the tools
# report it and the web UI below is named by it. b9006 (the base of QNX's own
# port, github.com/qnx-ports/llama.cpp) is kept in versions/0_b9006; its
# Vulkan patch is gone with the code it changed (not built here anyway).
VERSION=1.1.1; GIT=https://github.com/ggml-org/llama.cpp.git; REF=v1.1.1
DEPS=""
BUILDSYS=cmake
# It carries its own ggml (libggml*.so, ggml.h), as stable-diffusion.cpp and
# whisper.cpp each do, in versions that are not interchangeable: each gets a
# prefix of its own, /usr/local/opt/llama.cpp, its commands linked into bin/.
# The run path is that prefix's lib/, absolute: QNX's loader does not expand
# $ORIGIN (docs/porting-hazards.md).
# No libcurl (models are given as files, not downloaded), no OpenMP (QNX's GCC
# has no OpenMP runtime: ggml's own thread pool), no Vulkan (this
# version is built for the CPU only).
OPT="$PREFIX/opt/llama.cpp"
CMAKE_ARGS_EXTRA=( -DCMAKE_INSTALL_PREFIX="$OPT" -DCMAKE_INSTALL_RPATH="$OPT/lib" -DCMAKE_BUILD_WITH_INSTALL_RPATH=ON -DBUILD_SHARED_LIBS=ON
                   -DLLAMA_BUILD_TESTS=OFF -DLLAMA_BUILD_EXAMPLES=OFF -DLLAMA_BUILD_TOOLS=ON -DLLAMA_BUILD_SERVER=ON
                   -DGGML_NATIVE=OFF -DGGML_OPENMP=OFF -DGGML_VULKAN=OFF -DGGML_BACKEND_DL=OFF -DLLAMA_BUILD_NUMBER=12977
                   -DLLAMA_BUILD_UI=OFF -DLLAMA_USE_PREBUILT_UI=OFF )
# llama-server's web UI is no longer in the source tree: upstream builds it
# with npm or downloads it from a Hugging Face bucket while building, by build
# number, falling back to "latest". Neither is wanted in a build here (no
# network while building, the same files every time): the bucket's archive for
# b12977 is fetched with the source, checked against its SHA-256 and unpacked
# where the build takes prebuilt assets first (ui/apps/chat/dist,
# scripts/ui-assets.cmake), and both other ways are switched off above.
LLAMA_UI_URL="https://huggingface.co/buckets/ggml-org/llama-ui/resolve/b12977/dist.tar.gz?download=true"
LLAMA_UI_SHA256=854a2ba30cb0f650c493ba1bac2e326047a5a3beeef8e1b2580f0a32ce5d2b1a
do_patch() {
  local t="$WS/dist/llama.cpp-ui-b12977-dist.tar.gz" d="$SRCROOT/ui/apps/chat/dist"
  mkdir -p "$WS/dist"
  [ -f "$t" ] || curl -fsSL --retry 3 -o "$t" "$LLAMA_UI_URL" || { rm -f "$t"; return 1; }
  echo "$LLAMA_UI_SHA256  $t" | sha256sum -c --status || { echo "checksum mismatch: $t"; rm -f "$t"; return 1; }
  mkdir -p "$d" && tar xzf "$t" -C "$d" && [ -f "$d/index.html" ]
}
# The commands go to the prefix's bin/ and are linked into bin/: the llama-*
# tools and "llama", one program with the main tools as subcommands (app/).
do_install() {
  DESTDIR="$STAGE" cmake --install "$B" || return 1
  local p; mkdir -p "$STAGE$PREFIX/bin"
  for p in "$STAGE$OPT"/bin/llama "$STAGE$OPT"/bin/llama-*; do [ -e "$p" ] && ln -sf "../opt/llama.cpp/bin/${p##*/}" "$STAGE$PREFIX/bin/${p##*/}"; done; return 0
}
