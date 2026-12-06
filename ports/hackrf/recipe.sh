# hackrf: host library and tools (hackrf_info, hackrf_transfer, hackrf_sweep, ...) for the HackRF One SDR.
# Only the host side (host/: libhackrf + hackrf-tools) is built; the firmware is for the radio's own
# microcontroller. No udev rules (QNX has no udev).
VERSION=2026.01.3; GIT=https://github.com/greatscottgadgets/hackrf.git; REF=v2026.01.3
DEPS="libusb fftw"
BUILDSYS=cmake
SUBDIR=host
# RELEASE: the release name the library and tools report (hackrf_info,
# hackrf_library_release()). Without it CMake asks git and reports the
# checkout's commit ("git-1cfe7df*") instead of the release.
CMAKE_ARGS_EXTRA=( -DBUILD_TESTING=OFF -DINSTALL_UDEV_RULES=OFF -DRELEASE=$VERSION )
