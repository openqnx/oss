# sox: converts, plays, records and processes sound files on the command line
# ("sox in.wav -r 16000 out.flac", "soxi file", "play", "rec"), and libsox.
#
# The source is SoX_ng. The original SoX (sox.sourceforge.net) made its last
# release, 14.4.2, in 2015; distributions carry their own sets of security
# patches for it. SoX_ng is the fork that collects those fixes, is maintained
# and makes regular releases. --enable-replace installs the original names
# (sox, soxi, play, rec, sox.h) as links next to its own (sox_ng ...).
VERSION=14.9.0.2
TARBALL=https://codeberg.org/sox_ng/sox_ng/releases/download/sox_ng-14.9.0.2/sox_ng-14.9.0.2.tar.gz
SHA256=f78eba14ef4efb2f10cdf9bfff3ea6bc192f34879881a4baa5158dc89d0a8d58
DEPS="lame gsm flac libogg libvorbis opus opusfile libsndfile wavpack libpng zlib file fftw speexdsp"
BUILDSYS=autotools
CONF_ARGS_EXTRA=( --enable-replace --disable-static
  # Every format is part of the library: nothing to load at run time.
  --without-libltdl --without-ladspa
  # No compiler support for OpenMP in the QNX toolchain.
  --disable-openmp
  # MP3 is read with LAME's decoder; there are no ports of these.
  --without-mad --without-id3tag --without-twolame
  # Sound goes through the ALSA library of the QNX SDP.
  --with-alsa=yes --with-ao=no --with-pulseaudio=no --with-sndio=no
  --with-oss=no --with-sunaudio=no )
do_install() {
  make -C "$B" DESTDIR="$STAGE" install
  install -Dm644 "$S/COPYING" "$STAGE$PREFIX/share/licenses/sox/COPYING"
  install -Dm644 "$S/libebur128/COPYING" "$STAGE$PREFIX/share/licenses/sox/COPYING.libebur128"
}
