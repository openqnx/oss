# SDL3_mixer: audio mixing and decoding for SDL3, the SDL3 counterpart of
# sdl2-mixer. SDL_mixer 3 is a new API (MIX_Mixer, MIX_Audio, MIX_Track)
# with its own soname (libSDL3_mixer.so.0) and headers (SDL3_mixer/), so it
# installs next to sdl2-mixer.
VERSION=3.2.6; GIT=https://github.com/libsdl-org/SDL_mixer.git; REF=release-3.2.6
DEPS="sdl3 opusfile wavpack fluidsynth"
# The decoders chosen as in sdl2-mixer: WAV/AIFF/AU/VOC (built in), FLAC
# (dr_flac), MP3 (dr_mp3), Ogg Vorbis (stb_vorbis), MIDI (Timidity) -- all
# bundled with SDL_mixer, no library needed -- plus Opus through the ported
# opusfile, WavPack through the ported wavpack and FluidSynth (MIDI with a
# SoundFont the application or SDL_SOUNDFONTS names; Timidity otherwise)
# through the ported fluidsynth. Linked, not dlopened
# (SDLMIXER_DEPS_SHARED=OFF: what is loaded at run time is invisible to the
# package's dependencies); SDLMIXER_STRICT=ON makes a missing one a configure
# error. The library alternatives for the bundled decoders (libFLAC, mpg123,
# vorbisfile) are off so the same decoder is used on every build; MOD
# (libxmp) and game-music-emu are off. Tests and examples are not installed.
CMAKE_ARGS_EXTRA=( -DBUILD_SHARED_LIBS=ON -DSDLMIXER_TESTS=OFF -DSDLMIXER_EXAMPLES=OFF
                   -DSDLMIXER_VENDORED=OFF -DSDLMIXER_DEPS_SHARED=OFF -DSDLMIXER_STRICT=ON
                   -DSDLMIXER_FLAC=ON -DSDLMIXER_FLAC_DRFLAC=ON -DSDLMIXER_FLAC_LIBFLAC=OFF
                   -DSDLMIXER_MP3=ON -DSDLMIXER_MP3_DRMP3=ON -DSDLMIXER_MP3_MPG123=OFF
                   -DSDLMIXER_VORBIS_STB=ON -DSDLMIXER_VORBIS_VORBISFILE=OFF -DSDLMIXER_VORBIS_TREMOR=OFF
                   -DSDLMIXER_OPUS=ON -DSDLMIXER_WAVPACK=ON -DSDLMIXER_WAVPACK_DSD=OFF
                   -DSDLMIXER_MOD=OFF -DSDLMIXER_GME=OFF
                   -DSDLMIXER_MIDI=ON -DSDLMIXER_MIDI_TIMIDITY=ON -DSDLMIXER_MIDI_FLUIDSYNTH=ON )
