# WavPack: lossless (and hybrid lossy) audio compression -- libwavpack and the
# wavpack, wvunpack, wvgain and wvtag tools. Used by GStreamer (wavpackenc/
# wavpackdec), SDL_mixer, FFmpeg-free players.
VERSION=5.9.0; GIT=https://github.com/dbry/WavPack.git; REF=5.9.0
DEPS=""
BUILDSYS=cmake
# Shared library, the four programs, wavpack.pc and the CMake package; no
# documentation (man pages need asciidoctor); DSD and threads on (pthreads),
# libiconv off: QNX's libc iconv converts the tag text (wvtag/wvunpack -x).
CMAKE_ARGS_EXTRA=( -DBUILD_SHARED_LIBS=ON -DBUILD_TESTING=OFF -DWAVPACK_BUILD_PROGRAMS=ON
                   -DWAVPACK_INSTALL_DOCS=OFF -DWAVPACK_ENABLE_LIBICONV=OFF
                   -DWAVPACK_ENABLE_THREADS=ON -DWAVPACK_ENABLE_DSD=ON )
