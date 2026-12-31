# imagemagick: converts, edits and composes images on the command line
# ("magick in.png -resize 50% out.jpg", "magick identify", "magick compare")
# in more than 200 formats, with the C and C++ libraries MagickCore, MagickWand
# and Magick++. Files do not clash with those of the graphicsmagick component.
VERSION=7.1.2-39
TARBALL=https://github.com/ImageMagick/ImageMagick/archive/refs/tags/7.1.2-39.tar.gz
SHA256=963130f248a8282fc5caa3cb65b1dada8cd6092229b08976839a24c9ee5a5f74
DEPS="libpng libjpeg-turbo libtiff libwebp libjxl libheif openjpeg openexr freetype fontconfig libraqm libxml2 zlib bzip2 xz zstd lcms2 libzip libtool opencl-headers opencl-icd-loader"
BUILDSYS=autotools
CONF_ENV=(
  # QNX's spawnvp() (process.h) is not the Windows one ImageMagick means;
  # fork() and exec() are right for QNX.
  ac_cv_func_spawnvp=no ac_cv_have_linux_sendfile=no )
CONF_ARGS_EXTRA=( --enable-shared --disable-static --with-modules=no
  --with-quantum-depth=16 --enable-hdri --disable-openmp
  # OpenCL is used only when it is asked for: without the environment variable
  # MAGICK_OCL_DEVICE (true, GPU or CPU) everything runs on the CPU. libOpenCL
  # is then loaded at run time (the opencl-icd-loader component).
  --enable-opencl
  # No windows (display, import, animate) and no Perl module.
  --with-x=no --without-perl
  --without-fftw --without-pango --without-djvu --without-jbig --without-lqr
  --without-raw --without-thorvg --without-rsvg --without-dmr --without-gvc
  --sysconfdir=/usr/local/etc )
do_install() {
  make -C "$B" DESTDIR="$STAGE" install
  # What the build recorded of itself: the target's pkg-config, no build paths.
  sed -i "s#[^ \`\"]*/bin/pkg-config#pkg-config#g" "$STAGE$PREFIX"/bin/Magick{Core,Wand,++}-config
  sed -i -E '/name="(CFLAGS|CPPFLAGS|CXXFLAGS|LDFLAGS|LIBS|PCFLAGS|CONFIGURE|DISTCHECK_CONFIG_FLAGS)"/s/value="[^"]*"/value=""/' \
    "$STAGE$PREFIX"/lib/ImageMagick-*/config-*/configure.xml
  # The license asks for a copy of itself and of the notices with every
  # distribution.
  local l="$STAGE$PREFIX/share/licenses/imagemagick"
  install -Dm644 "$S/LICENSE" "$l/LICENSE"
  install -Dm644 "$S/NOTICE" "$l/NOTICE"
}
