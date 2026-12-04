VERSION=2.17; GIT=https://github.com/mm2/Little-CMS.git; REF=lcms2.17
DEPS="zlib"
BUILDSYS=meson
MESON_ARGS_EXTRA=( -Dutils=false -Djpeg=disabled -Dtiff=disabled )
