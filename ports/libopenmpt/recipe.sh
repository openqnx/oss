# libopenmpt: plays tracker module music (MOD, S3M, XM, IT, MPTM and some
# sixty older formats) -- the OpenMPT playback engine as a library with C
# and C++ APIs, and the openmpt123 command-line player. GStreamer's
# openmptdec and FFmpeg's libopenmpt demuxer are built on it.
# The "autotools" source package is the one upstream makes for Unix-like
# systems (configure, no Windows-only parts).
VERSION=0.8.11
TARBALL=https://lib.openmpt.org/files/libopenmpt/src/libopenmpt-0.8.11+release.autotools.tar.gz
SHA256=8cb9e1952fa7dc362a31cce97a6c4586de22edf042de427121a8d4919d77e724
# zlib: compressed modules (and ITZ/XMZ containers); mpg123, libogg,
# libvorbis: MP3 and Vorbis compressed samples; portaudio: openmpt123's
# sound output (PortAudio's ALSA host API, on the SDP's libasound and
# io-snd); libsndfile, flac: openmpt123 --render to WAV/FLAC files.
DEPS="zlib mpg123 libogg libvorbis portaudio libsndfile flac"
BUILDSYS=autotools
# No PulseAudio (not on QNX), no SDL2 or PortAudio C++ output (PortAudio's
# C API is used), no example programs, no test suite (it runs target
# programs at build time), no doxygen documentation.
CONF_ARGS_EXTRA=( --enable-shared --enable-static --enable-openmpt123
                  --with-zlib --with-mpg123 --with-ogg --with-vorbis --with-vorbisfile
                  --with-portaudio --with-sndfile --with-flac
                  --without-pulseaudio --without-portaudiocpp --without-sdl2
                  --disable-examples --disable-tests --disable-doxygen-doc )
