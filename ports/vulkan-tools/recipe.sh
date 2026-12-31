# vulkan-tools: the Khronos Vulkan utilities -- vulkaninfo (what the Vulkan
# loader and the drivers behind it report: instance version, layers,
# extensions, every physical device with its limits, features, formats and
# surface capabilities; text, HTML or Vulkan Profiles JSON), the vkcube and
# vkcubepp demos (a spinning textured cube, the usual "does Vulkan draw"
# check), and the mock driver (libVkICD_mock_icd.so: a Vulkan driver that
# answers every call and renders nothing).
# The tag is the Vulkan SDK release the shader toolchain here (spirv-headers,
# spirv-tools, glslang) is pinned to.
# The SDP ships its own vulkaninfo, vkcube and vkcubepp in /usr/bin; this
# port installs the upstream release named below in the port prefix, next to
# them and under the same names: give the full path, or mind the order of
# PATH, to pick one.
# Nothing links libvulkan: all three programs open libvulkan.so.1 at run time
# (dlopen), which on QNX is the loader of the SDP's Vulkan package
# (/usr/lib/libvulkan.so.1). Vulkan needs a running Screen whose graphics
# configuration names a Vulkan driver. Window system: QNX Screen
# (VK_QNX_screen_surface, patches 0001-0003; upstream's sources have the
# code, its CMake files do not know QNX) and VK_KHR_display.
VERSION=1.4.370.0; GIT=https://github.com/KhronosGroup/Vulkan-Tools.git; REF=vulkan-sdk-1.4.370.0
DEPS=""
BUILDSYS=cmake
# The Vulkan headers of the same SDK release, for this build only (nothing of
# them is installed): vulkaninfo's and the mock driver's generated code must
# be compiled against the headers they were generated from, and the build
# asks for exactly that version (find_package(VulkanHeaders 1.4.370 CONFIG)).
# The SDP's own Vulkan headers are an older release and have no CMake package.
VULKAN_HEADERS_GIT=https://github.com/KhronosGroup/Vulkan-Headers.git; VULKAN_HEADERS_REF=vulkan-sdk-1.4.370.0
do_patch() {
  git clone -q --depth 1 --branch "$VULKAN_HEADERS_REF" "$VULKAN_HEADERS_GIT" "$SRCROOT/external/Vulkan-Headers"
}
do_configure() {
  # Vulkan-Headers: header-only, installed inside the build directory.
  local vh="$B/vulkan-headers"
  cmake -S "$SRCROOT/external/Vulkan-Headers" -B "$vh/build" -G Ninja \
    -DCMAKE_TOOLCHAIN_FILE="$TOOLCHAIN_DIR/qnx-$arch.cmake" \
    -DCMAKE_INSTALL_PREFIX="$vh/install" \
    -DVULKAN_HEADERS_ENABLE_INSTALL=ON -DVULKAN_HEADERS_ENABLE_TESTS=OFF \
    -DVULKAN_HEADERS_ENABLE_MODULE=OFF || return 1
  cmake --install "$vh/build" || return 1
  # -I for those headers: the toolchain file puts the SDP's include directory
  # (with its older vulkan/) on every compile line as -isystem, ahead of the
  # include directory of the Vulkan::Headers target; -I is searched first.
  # CMAKE_C_FLAGS / CMAKE_CXX_FLAGS replace the toolchain's defaults, so those
  # are repeated here.
  # The two extra -ffile-prefix-map: vulkaninfo prints __FILE__ in its error
  # messages; the source and build directories become plain relative names.
  local map="$QNX_PREFIX_MAP_FLAGS -ffile-prefix-map=$S=vulkan-tools -ffile-prefix-map=$B=vulkan-tools-build"
  # The mock driver is built but not installed by upstream's rule
  # (INSTALL_ICD puts its manifest into share/vulkan/icd.d, where a loader
  # that scans that directory would offer it as a real driver): do_install
  # puts it in a directory of its own. No tests (they need GoogleTest and a
  # loader built with its test hooks), no -Werror, no regeneration of the
  # generated sources.
  cmake -S "$S" -B "$B" -G Ninja \
    -DCMAKE_TOOLCHAIN_FILE="$TOOLCHAIN_DIR/qnx-$arch.cmake" \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_PREFIX="$PREFIX" \
    -DVulkanHeaders_DIR="$vh/install/share/cmake/VulkanHeaders" \
    -DCMAKE_C_FLAGS="-I$vh/install/include -isystem $STAGE$PREFIX/include $map" \
    -DCMAKE_CXX_FLAGS="-std=gnu++17 -I$vh/install/include -isystem $STAGE$PREFIX/include $map" \
    -DBUILD_VULKANINFO=ON -DBUILD_CUBE=ON -DBUILD_ICD=ON -DINSTALL_ICD=OFF \
    -DBUILD_TESTS=OFF -DBUILD_WERROR=OFF -DTOOLS_CODEGEN=OFF
}
do_install() {
  DESTDIR="$STAGE" cmake --install "$B"
  # The mock driver and its manifest (library_path "./libVkICD_mock_icd.so",
  # relative to the manifest) side by side, in a directory of their own.
  local d="$STAGE$PREFIX/lib/vulkan-tools/mock_icd"
  mkdir -p "$d"
  cp "$B/icd/libVkICD_mock_icd.so" "$B/icd/VkICD_mock_icd.json" "$d/"
}
