# libuvc: cameras of the USB Video Class (UVC) in user space through libusb:
# lists them, sets their controls (exposure, white balance, zoom ...) and
# streams frames, with conversion of YUYV, NV12 and MJPEG to RGB or BGR.
VERSION=0.0.10
TARBALL=https://github.com/libuvc/libuvc/archive/refs/tags/v0.0.10.tar.gz
SHA256=a6ca56ce8688be5d593951476faf2e11a4e07d260ebd59596e7fd561ed8d7345
# libusb's QNX backend has no isochronous transfers, which most cameras stream
# with: for those only the device list and the controls work. Cameras that
# stream over a bulk endpoint are the ones to use.
DEPS="libusb libjpeg-turbo"
BUILDSYS=cmake
CMAKE_ARGS_EXTRA=( -DCMAKE_BUILD_TARGET=Shared -DBUILD_EXAMPLE=OFF
  # Threads are in QNX's C library; there is no -pthread option.
  -DTHREADS_HAVE_PTHREAD_ARG=OFF )
do_install() {
  DESTDIR="$STAGE" cmake --install "$B"
  install -Dm644 "$S/LICENSE.txt" "$STAGE$PREFIX/share/licenses/libuvc/LICENSE.txt"
}
