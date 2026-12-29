# raspi-utils: Raspberry Pi's own command line tools (the raspi-utils
# packages of Raspberry Pi OS), the three that have a meaning on QNX:
#
#   vcgencmd    ask the VideoCore firmware: measure_temp, measure_volts,
#               measure_clock arm, get_throttled, get_config, version,
#               otp_dump, commands ... (the "gencmd" property)
#   vcmailbox   send a raw property message: `vcmailbox 0x00010002 4 0 0`
#               is the board revision (man 7 vcmailbox, raspirev, raspiotp)
#   pinctrl     show and set the GPIOs of the RP1 (the 40-pin header):
#               `pinctrl get`, `pinctrl -p`, `pinctrl set 17 op dh`,
#               `pinctrl funcs 2`, `pinctrl poll 4`
#
# for the Raspberry Pi 5 (Compute Module 5, Pi 500) running QNX. On Linux
# they go through kernel drivers (/dev/vcio, /dev/gpiomem, the device tree
# in /sys); the QNX BSP has none of these, and the patches make the tools
# reach the hardware the way the BSP's own mbox-bcm and gpio-rp1 utilities
# do: the mailbox and the RP1 registers mapped with mmap_device_memory()
# (patches/0002, 0003). They must run as root, and they refuse to start on
# a machine that is not such a board.
#
# Not built (patches/0004): the device tree tools (dtoverlay, dtparam,
# dtmerge, ovmerge, overlaycheck -- QNX has no run-time device tree; the
# firmware applies config.txt at boot), vclog, otpset, rpieepromab,
# rpifwcrypto, rpi-pmic, piolib, rpi-gpu-usage, and the scripts raspinfo,
# kdtc, otamaker and eeptools.
#
# Upstream has no release and no tag (Raspberry Pi OS versions its packages
# by date): the source is pinned to a commit and the version is its date.
VERSION=0-git-20261222; GIT=https://github.com/raspberrypi/utils.git; COMMIT=c766eb31efe79da8ad9043ca058351f3811f0382
# The hardware is the BCM2712 and its RP1.
ARCHES_SUPPORTED="aarch64le"
# pinctrl's gpiolib is linked into it: the install rules place an archive
# only, so a shared libgpiolib would not be installed.
CMAKE_ARGS_EXTRA=( -DBUILD_SHARED_LIBS=OFF )
