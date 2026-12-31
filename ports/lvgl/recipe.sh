# LVGL: graphical user interfaces for embedded devices.
# LVGL is configured when it is compiled (lv_conf.h). A program that has its
# own configuration still compiles LVGL's sources itself; this is one shared
# library for everyone else, with the lv_conf.h it was built with installed
# next to the headers (as the Linux distributions do).
# Display and input drivers:
# - lv_qnx_window_create(): LVGL's own QNX Screen driver;
# - lv_sdl_window_create(): SDL2, for programs written for a PC simulator, and
#   for running without a display (SDL_VIDEODRIVER=dummy).
# Both show a buffer that LVGL's software renderer drew: no GPU is asked for.
# libSDL2 links libscreen.so.1 already, so the Screen driver adds no library
# that a target would not need anyway.
VERSION=9.6.1; GIT=https://github.com/lvgl/lvgl.git; REF=v9.6.1
DEPS="sdl2 libjpeg-turbo"
BUILDSYS=cmake
# lv_conf.h from upstream's template; every setting that differs is here.
do_patch() {
  local c="$SRCROOT/lv_conf.h" kv k v
  sed 's|^#if 0 /\* Set this to "1" to enable content \*/|#if 1|' "$SRCROOT/lv_conf_template.h" > "$c" || return 1
  # C library, POSIX threads, 32-bit colour (both drivers need it).
  # Decoders: PNG (LodePNG), BMP, GIF inside LVGL; JPEG through libjpeg-turbo.
  # LV_SDL_ACCELERATED 0 with the software backend: SDL's software renderer.
  # LV_SDL_DIRECT_EXIT 0: a library must not call exit() when a window closes.
  for kv in LV_USE_STDLIB_MALLOC=LV_STDLIB_CLIB LV_USE_STDLIB_STRING=LV_STDLIB_CLIB \
      LV_USE_STDLIB_SPRINTF=LV_STDLIB_CLIB LV_USE_OS=LV_OS_PTHREAD \
      LV_COLOR_FORMAT_DEFAULT=LV_COLOR_FORMAT_XRGB8888 LV_DRAW_THREAD_STACK_SIZE=65536 \
      LV_USE_DRAW_SW_COMPLEX_GRADIENTS=1 LV_USE_FLOAT=1 LV_USE_SNAPSHOT=1 LV_USE_OBJ_NAME=1 \
      LV_USE_TRANSLATION=1 LV_USE_GRIDNAV=1 LV_USE_LOG=1 LV_LOG_PRINTF=1 \
      LV_USE_LODEPNG=1 LV_USE_BMP=1 LV_USE_GIF=1 LV_USE_LIBJPEG_TURBO=1 LV_USE_LZ4=1 LV_USE_RLE=1 \
      LV_USE_QRCODE=1 LV_USE_BARCODE=1 LV_USE_TINY_TTF=1 LV_TINY_TTF_FILE_SUPPORT=1 \
      LV_USE_FONT_COMPRESSED=1 LV_USE_BIDI=1 LV_USE_ARABIC_PERSIAN_CHARS=1 \
      LV_FONT_MONTSERRAT_12=1 LV_FONT_MONTSERRAT_16=1 LV_FONT_MONTSERRAT_18=1 LV_FONT_MONTSERRAT_20=1 \
      LV_FONT_MONTSERRAT_24=1 LV_FONT_MONTSERRAT_28=1 LV_FONT_MONTSERRAT_32=1 LV_FONT_MONTSERRAT_48=1 \
      LV_USE_FS_POSIX=1 "LV_FS_POSIX_LETTER='A'" \
      LV_USE_QNX=1 LV_QNX_BUF_COUNT=2 \
      LV_USE_SDL=1 LV_SDL_AUTO_BACKEND=0 LV_SDL_ACCELERATED=0 LV_SDL_DIRECT_EXIT=0 \
      LV_BUILD_EXAMPLES=0 LV_BUILD_DEMOS=0; do
    k=${kv%%=*}; v=${kv#*=}
    grep -q "^ *#define $k " "$c" || { echo "lv_conf_template.h has no $k"; return 1; }
    sed -i "s|^\( *\)#define $k .*|\1#define $k $v|" "$c" || return 1
  done
}
# LV_BUILD_SET_CONFIG_OPTS: the build reads lv_conf.h to find which system
# libraries it needs. Nothing is downloaded. SDL2 from the sdl2 component's own
# package root: sdl2-compat installs the same files over it in staging.
CMAKE_ARGS_EXTRA=( -DBUILD_SHARED_LIBS=ON -DLV_BUILD_CONF_DIR= -DLV_BUILD_SET_CONFIG_OPTS=ON
                   -DLV_FETCH_DEPENDENCIES=OFF -DCONFIG_LV_BUILD_DEMOS=OFF -DCONFIG_LV_BUILD_EXAMPLES=OFF
                   -DCONFIG_LV_USE_THORVG=OFF -DCONFIG_LV_USE_THORVG_INTERNAL=OFF
                   -DPython_EXECUTABLE=/usr/bin/python3
                   -DSDL2_DIR="$WS/pkgroot/$QNX_ARCH/sdl2$PREFIX/lib/cmake/SDL2"
                   -DCMAKE_SHARED_LINKER_FLAGS_RELEASE=-lscreen )
