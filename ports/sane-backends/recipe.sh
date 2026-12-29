# SANE backends: the scanner access library libsane (the SANE API,
# <sane/sane.h>) with its loadable scanner drivers (lib/sane/libsane-*.so:
# USB flatbed, sheet-fed and multifunction scanners, the eSCL/AirScan
# network driver, the net driver for a remote saned, and the test driver
# that produces known pictures without hardware), scanimage (command-line
# scanning to PNM, TIFF, PNG, JPEG and PDF), sane-find-scanner, sane-config
# and saned (the network scanning daemon).
VERSION=1.4.0
TARBALL=https://gitlab.com/-/project/429008/uploads/843c156420e211859e974f78f64c3ea3/sane-backends-1.4.0.tar.gz
SHA256=f99205c903dfe2fb8990f0c531232c9a00ec9c2c66ac7cb0ce50b4af9f407a72
BUILDSYS=autotools
# libusb: how every USB scanner is reached. libjpeg-turbo, libpng, libtiff:
# scanimage's output formats and the drivers of scanners that deliver JPEG.
# avahi, curl, libxml2: the escl driver (finds network scanners with mDNS,
# talks HTTP, parses XML capabilities). gettext: translated option names.
DEPS="libusb libjpeg-turbo libpng libtiff avahi curl libxml2 gettext libiconv zlib"
# The driver configuration is in etc/sane.d, lock files in var/lock/sane.
# --enable-pthread: scanners' reader tasks are threads, not forked processes.
# Left out: v4l and gphoto2 (cameras; no libv4l, no libgphoto2), SNMP
# discovery (no net-snmp), systemd socket activation, PDF from eSCL scanners
# through poppler. SCSI and parallel-port scanners have no transport on QNX:
# their drivers build on the stub SCSI layer and report no devices.
# configure decides whether mmap() works by running a program, which a cross
# build cannot do, and then assumes it does not; the pieusb driver refuses
# to build without it. QNX's mmap() maps files MAP_SHARED and MAP_PRIVATE.
CONF_ENV=( ac_cv_func_mmap_fixed_mapped=yes )
CONF_ARGS_EXTRA=(
  --sysconfdir="$PREFIX/etc" --localstatedir="$PREFIX/var"
  --enable-pthread --disable-rpath
  --with-usb --with-avahi --with-libcurl
  --without-v4l --without-gphoto2 --without-snmp --without-systemd --without-poppler-glib
)
# -k: some 90 drivers are compiled; when one does not build, make goes on so
# that the log names every file that fails, and still ends with an error.
do_build() { make -C "$B" -j"$(nproc)" -k; }
# The drivers' lock files go to var/lock/sane; packages leave out empty directories.
do_install() {
  make -C "$B" DESTDIR="$STAGE" install || return 1
  install -d "$STAGE$PREFIX/var/lock/sane" && : > "$STAGE$PREFIX/var/lock/sane/.keep"
}
