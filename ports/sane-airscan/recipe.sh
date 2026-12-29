# sane-airscan: the SANE driver for network scanners and multifunction
# printers that speak eSCL (Apple AirScan/AirPrint scanning) or WSD (WS-Scan)
# -- most network scanners made since about 2015 work with it without a
# vendor driver. Installed as lib/sane/libsane-airscan.so.1 with an entry in
# etc/sane.d/dll.d, so every SANE program (scanimage, saned) finds it;
# airscan-discover lists the scanners it sees on the network.
VERSION=0.99.38; GIT=https://github.com/alexpevzner/sane-airscan.git; REF=0.99.38
BUILDSYS=meson
# sane-backends: <sane/sane.h>, and libsane's loader at run time. avahi:
# finds scanners with mDNS/DNS-SD. gnutls: random UUIDs and digests.
# libxml2: scanner capabilities and SOAP. libjpeg-turbo, libpng, libtiff:
# decoding what the scanner sends.
DEPS="sane-backends avahi gnutls libxml2 libjpeg-turbo libpng libtiff"
RUNTIME_DEPS="sane-backends"
# The configuration goes next to sane-backends' (etc/sane.d under the prefix).
MESON_ARGS_EXTRA=( --sysconfdir="$PREFIX/etc" )
