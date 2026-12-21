# Speex: the Xiph speech codec (narrowband 8 kHz, wideband 16 kHz,
# ultra-wideband 32 kHz; CBR, VBR, ABR, VAD/DTX) -- libspeex, and the
# speexenc/speexdec tools that write and read Ogg Speex (.spx) files.
# Superseded by Opus for new work, but still what GStreamer's speexenc/
# speexdec, VoIP stacks and old recordings use. 1.2.1 (2022) is the newest release.
# The preprocessor, echo canceller and resampler moved to SpeexDSP
# (ports/speexdsp): speexdec resamples through it.
VERSION=1.2.1; GIT=https://github.com/xiph/speex.git; REF=Speex-1.2.1
DEPS="libogg speexdsp"
BUILDSYS=autotools
# Floating point (the default; both targets have an FPU); no SSE switch: the
# x86_64 build uses the compiler's SSE2 code generation anyway.
CONF_ARGS_EXTRA=( --enable-shared --disable-static --enable-binaries )
