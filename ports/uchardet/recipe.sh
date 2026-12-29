# uchardet: guesses the character encoding of text whose encoding is not
# known (Mozilla's universal charset detector as a C library, with the
# uchardet command-line tool): UTF-8/16/32, the ISO-8859 and Windows code
# pages, EUC-KR/UHC, Shift_JIS, EUC-JP, GB18030, Big5 and more. mpv uses it
# to pick the encoding of subtitle files that are not UTF-8.
# 0.0.8 (2022) is the newest release.
VERSION=0.0.8; GIT=https://gitlab.freedesktop.org/uchardet/uchardet.git; REF=v0.0.8
DEPS=""
BUILDSYS=cmake
# Shared and static library, the uchardet program, uchardet.pc and the CMake
# package. The x86_64 build takes upstream's -msse2 -mfpmath=sse (the
# language models compare floating point confidences; SSE math gives the
# same results on every x86 build).
CMAKE_ARGS_EXTRA=( -DBUILD_SHARED_LIBS=ON -DBUILD_STATIC=ON -DBUILD_BINARY=ON )
