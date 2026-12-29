# FluidSynth: a real-time software synthesizer for SoundFont 2/3 (and DLS)
# instruments -- libfluidsynth (synthesizer, MIDI file player, sequencer,
# audio and MIDI drivers) and the fluidsynth program (plays MIDI files,
# renders them to audio files, interactive shell). The MIDI backend of
# SDL_mixer and GStreamer's fluiddec.
# No SoundFont is installed with it: name one on the command line or in
# the application, or put one at share/soundfonts/default.sf2.
VERSION=2.6.4; GIT=https://github.com/FluidSynth/fluidsynth.git; REF=v2.6.4
# libsndfile: rendering to WAV/FLAC/OGG files and SoundFont 3 (Vorbis
# compressed samples); readline: line editing in the fluidsynth shell.
DEPS="libsndfile readline"
BUILDSYS=cmake
# Audio output: the "alsa" driver on the SDP's libasound (an ALSA-compatible
# API, playing through io-snd), as SDL, PortAudio and mpv use it here; plus
# the "file" driver (enable-aufile). MIDI input: ALSA sequencer (alsa_seq);
# patches/0001 leaves the raw MIDI driver out, which QNX's libasound has no
# interface for.
# osal=cpp11 (upstream's default): threads, mutexes and timers from the C++
# standard library, no GLib needed.
# Off: sound servers that are not on QNX (PulseAudio, PipeWire, JACK, OSS,
# MidiShare), D-Bus (only used to ask rtkit for real-time priority), systemd,
# LADSPA effect hosting (no LADSPA here), SDL3 and PortAudio outputs (alsa
# already reaches io-snd), OpenMP (the SDP's GCC has no libgomp to link).
CMAKE_ARGS_EXTRA=( -DBUILD_SHARED_LIBS=ON -Dosal=cpp11
                   -Denable-alsa=on -Denable-aufile=on -Denable-libsndfile=on -Denable-readline=on
                   -Denable-network=on -Denable-ipv6=on -Denable-threads=on
                   -Denable-native-dls=on -Denable-signalsmith=on
                   -Denable-pulseaudio=off -Denable-pipewire=off -Denable-jack=off -Denable-oss=off
                   -Denable-midishare=off -Denable-dbus=off -Denable-systemd=off -Denable-ladspa=off
                   -Denable-sdl3=off -Denable-portaudio=off -Denable-openmp=off )
# fluidsynth.pc lists "alsa" in Requires.private, but the SDP's libasound
# comes without an alsa.pc: every "pkg-config --cflags fluidsynth" would
# fail on it. Name the library in Libs.private instead.
do_install() {
  DESTDIR="$STAGE" cmake --install "$B" || return 1
  sed -i -e '/^Requires.private:/{s/\balsa\b//;s/, *,/,/;s/: *, */: /;s/, *$//;s/  */ /g}' \
         -e '/^Libs.private:/s/$/ -lasound/' "$STAGE$PREFIX/lib/pkgconfig/fluidsynth.pc"
}
