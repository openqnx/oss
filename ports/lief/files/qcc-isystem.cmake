# CMAKE_USER_MAKE_RULES_OVERRIDE for lief and python3-lief.
# CMake before 3.29 makes qcc pass SYSTEM include directories as
# "-Wp,-isystem,<dir>". qcc hands those to the preprocessor after its own
# -isystem options, so the toolchain's "-isystem <stage>/include" (in
# CMAKE_<LANG>_FLAGS_INIT) is searched first. LIEF compiles its bundled
# mbedtls 4 and spdlog through SYSTEM include directories; with the stage
# first, psa/ and mbedtls/ headers come from the mbedtls 3.6 component
# ("Do not include psa/crypto_adjust_*.h manually!", "Expecting mbedtls
# 4.0.0"). A plain "-isystem <dir>" keeps the command-line order, so the
# target's own directories come before the stage (as newer CMake does).
set(CMAKE_INCLUDE_SYSTEM_FLAG_C "-isystem ")
set(CMAKE_INCLUDE_SYSTEM_FLAG_CXX "-isystem ")
