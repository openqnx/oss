# CMAKE_USER_MAKE_RULES_OVERRIDE for gdal (same file as ports/lief/files).
# CMake before 3.29 makes qcc pass SYSTEM include directories as
# "-Wp,-isystem,<dir>". qcc hands those to the preprocessor after its own
# -isystem options, so the toolchain's "-isystem <stage>/include" (in
# CMAKE_<LANG>_FLAGS_INIT) is searched first. json-c's include directory
# (include/json-c, from the JSONC::JSONC imported target) is a SYSTEM one,
# so "#include <json.h>" took the libjson component's include/json.h
# ("'json_object' has not been declared" in port/cpl_json_header.h).
# A plain "-isystem <dir>" keeps the command-line order, so the target's own
# directories come before the stage (as newer CMake does).
set(CMAKE_INCLUDE_SYSTEM_FLAG_C "-isystem ")
set(CMAKE_INCLUDE_SYSTEM_FLAG_CXX "-isystem ")
