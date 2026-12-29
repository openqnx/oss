# libsixel: encoder and decoder for SIXEL, the DEC terminal graphics format
# that many terminal emulators draw (foot, xterm -ti vt340, mlterm, WezTerm)
# -- libsixel, img2sixel (image file -> SIXEL on the terminal) and sixel2png.
# mpv's "sixel" video output plays video in such a terminal.
# 1.10.5 (2025) is the newest release of the maintained fork.
VERSION=1.10.5; GIT=https://github.com/libsixel/libsixel.git; REF=v1.10.5
# libjpeg-turbo, libpng: img2sixel reads JPEG and PNG with the libraries
# (its built-in stb_image loader covers the rest: GIF, BMP, TGA, PNM, PSD);
# sixel2png writes PNG with libpng.
DEPS="libjpeg-turbo libpng"
BUILDSYS=meson
# gd, gdk-pixbuf2 and libcurl loaders off (the two above cover the usual
# formats; URLs can be piped in), no Python module, no tests.
# c_std=gnu99: upstream asks for strict c99, which hides the POSIX
# declarations (fileno, select's struct timeval, termios) in QNX's headers.
MESON_ARGS_EXTRA=( -Dc_std=gnu99 -Dimg2sixel=enabled -Dsixel2png=enabled -Djpeg=enabled -Dpng=enabled
                   -Dgd=disabled -Dgdk-pixbuf2=disabled -Dlibcurl=disabled -Dpython=disabled -Dtests=disabled )
