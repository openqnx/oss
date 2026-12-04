# libnfc: <what it is, in one line>. Ported by request; see ports/libnfc/README.md.
# <why it is built the way it is: options, what is left out and why>
VERSION=1.8.0; GIT=https://github.com/nfc-tools/libnfc.git; REF=libnfc-1.8.0
# Readers on a serial line (PN532 UART, ACR122S, ARYGON) are built. The two USB drivers
# (ACR122 USB, PN53x USB) need the old libusb 0.1 API, which is not ported, and are off;
# PC/SC is off as upstream has it.
DEPS=""
BUILDSYS=cmake
CMAKE_ARGS_EXTRA=( -DBUILD_TESTING=OFF -DLIBNFC_DRIVER_ACR122_USB=OFF -DLIBNFC_DRIVER_PN53X_USB=OFF -DLIBNFC_DRIVER_PN532_I2C=OFF -DLIBNFC_DRIVER_PN532_SPI=OFF )
