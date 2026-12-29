# Rubber Band: changes the tempo and the pitch of audio independently of
# each other (time-stretching and pitch-shifting) -- librubberband (C++ and
# C API) and the rubberband command-line tool. mpv's "rubberband" audio
# filter keeps the pitch when the playback speed changes.
VERSION=4.0.0; GIT=https://github.com/breakfastquay/rubberband.git; REF=v4.0.0
# fftw: the FFT; libsamplerate: the resampler of the pitch shifter;
# libsndfile: reads and writes the audio files of the command-line tool.
DEPS="fftw libsamplerate libsndfile"
BUILDSYS=meson
# - fft=fftw, resampler=libsamplerate: the ported libraries rather than the
#   built-in implementations (upstream: the built-in FFT is the slowest
#   choice; these two are what distributions build with).
# - cmdline=enabled: the rubberband and rubberband-r3 programs.
# - no plugins (LADSPA, LV2 and Vamp hosts are not ported), no Java
#   bindings, no unit tests (they need Boost.Test and are not installed).
MESON_ARGS_EXTRA=( -Dfft=fftw -Dresampler=libsamplerate -Dcmdline=enabled
                   -Djni=disabled -Dladspa=disabled -Dlv2=disabled -Dvamp=disabled -Dtests=disabled )
