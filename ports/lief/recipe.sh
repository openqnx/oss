# lief: Library to Instrument Executable Formats -- parse, inspect, modify
# and rebuild ELF, PE/COFF and Mach-O binaries and Android OAT/DEX/VDEX/ART
# files, from C++ (LIEF/LIEF.hpp) and C (LIEF/ELF.h ...). Its Python
# binding is python3-lief, a component of its own.
# Its third-party code (spdlog, mbedtls 4, nlohmann/json, frozen, utfcpp,
# tl::expected, tcb::span) is vendored as zip files in the source tree and
# linked statically into libLIEF.so with --exclude-libs,ALL: nothing of it
# is exported, so it cannot clash with the spdlog or mbedtls components.
# The runtime (process inspection) feature stays off: it only exists for
# Linux, Android, macOS and Windows.
VERSION=1.0.0; GIT=https://github.com/lief-project/LIEF.git; REF=1.0.0
DEPS=""
BUILDSYS=cmake
CMAKE_ARGS_EXTRA=(
  -DBUILD_SHARED_LIBS=ON
  # libLIEF.so.1: upstream sets no soname unless asked (LIEF_SO_VERSION);
  # an unversioned libLIEF.so in DT_NEEDED would put the development link
  # in the run-time package. Upstream's SOVERSION is the major version only.
  -DLIEF_SO_VERSION=ON
  -DLIEF_C_API=ON -DLIEF_PYTHON_API=OFF -DLIEF_RUNTIME=OFF
  -DLIEF_EXAMPLES=OFF -DLIEF_TESTS=OFF -DLIEF_USE_CCACHE=OFF
  -DLIEF_LOGGING=ON -DLIEF_LOGGING_DEBUG=OFF
  # Bundled mbedtls 4 / spdlog headers before the staged mbedtls 3.6 and
  # spdlog ones: see files/qcc-isystem.cmake.
  -DCMAKE_USER_MAKE_RULES_OVERRIDE="$RECIPE_DIR/lief/files/qcc-isystem.cmake"
)
