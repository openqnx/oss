# libcanberra: the XDG sound theme event-sound library -- a program asks for a
# named event ("message-new-instant", "bell", "dialog-error") or a sound file
# and libcanberra looks the event up in the freedesktop sound theme and plays
# it; libcanberra-gtk3 fills in the window and application properties and
# follows GTK's sound settings; canberra-gtk-play plays an event or a file from
# the shell. xfce4-notifyd's notification sounds use it. 0.30 is the last
# release (2012); the two patches bring it up to date for this desktop.
VERSION=0.30
TARBALL=https://0pointer.de/lennart/projects/libcanberra/libcanberra-0.30.tar.xz
SHA256=c2b671e67e0c288a69fc33dc1b6f1b534d07882c2aceed37004bf48c601afa72
# libtool: libltdl, with which the library loads its output drivers;
# libvorbis/libogg: it reads Ogg Vorbis (and WAV) sound files itself;
# gtk3 (with its X11 headers, libx11): libcanberra-gtk3 and the GTK module.
DEPS="glib libtool libvorbis libogg gstreamer gst-plugins-base gtk3 libx11"
# The GStreamer driver decodes with decodebin and plays with autoaudiosink:
# the base plugins (audioconvert, audioresample, the Ogg/Vorbis and WAV
# decoders of base and good) must be installed for any sound to come out.
RUNTIME_DEPS="gst-plugins-base gst-plugins-good"
BUILDSYS=autotools
# Output drivers (loaded as modules from lib/libcanberra-0.30, --with-builtin=dso):
# - gstreamer: the one that plays -- autoaudiosink picks gst-plugins-base's
#   alsasink, which plays through the SDP's ALSA-compatible libasound to
#   io-snd (and GStreamer falls back to a fake sink where there is no sound);
# - null: plays nothing and reports success (CANBERRA_DRIVER=null, tests);
# - no alsa driver of its own: the GStreamer driver already reaches the same
#   libasound, so there is one sound path to keep working, and the SDP has
#   no alsa.pc for libcanberra's configure; no oss (no /dev/dsp), no pulse
#   (PulseAudio is not ported), no udev (Linux);
# - no tdb lookup cache (optional; every lookup reads the theme directory),
#   no GTK 2 (not ported), no systemd units (canberra-boot needs udev anyway),
#   no lynx (it renders the README at build time), no gtk-doc rebuild.
CONF_ARGS_EXTRA=( --disable-static --with-builtin=dso
                  --enable-gstreamer --enable-null --disable-alsa --disable-oss
                  --disable-pulse --disable-udev --disable-tdb
                  --disable-gtk --enable-gtk3 --disable-lynx --disable-gtk-doc
                  --with-systemdsystemunitdir=no )
