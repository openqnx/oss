# SDL3_image: image loading (and saving) for SDL3, the SDL3 counterpart of
# sdl2-image. A separate library with its own soname (libSDL3_image.so.0),
# headers (SDL3_image/) and CMake package, so it installs next to sdl2-image.
VERSION=3.4.10; GIT=https://github.com/libsdl-org/SDL_image.git; REF=release-3.4.10
DEPS="sdl3 libpng libjpeg-turbo libtiff libwebp libavif libjxl"
# The same formats as sdl2-image, through the same ported libraries:
# PNG (libpng, so APNG too), JPEG (libjpeg-turbo, not the bundled stb_image:
# SDLIMAGE_BACKEND_STB=OFF, as sdl2-image does), TIFF, WebP, AVIF and JPEG XL.
# Linked, not dlopened (SDLIMAGE_DEPS_SHARED=OFF): a library loaded by name
# at run time is invisible to the package's dependencies. No vendored copies
# (SDLIMAGE_VENDORED=OFF), and SDLIMAGE_STRICT=ON makes a missing one a
# configure error instead of a silently smaller library. The formats SDL_image
# decodes itself (BMP, GIF, ICO/CUR, ANI, LBM, PCX, PNM, QOI, SVG through the
# bundled nanosvg, TGA, XCF, XPM, XV) need nothing. JPEG XL is off upstream by
# default; on here as in sdl2-image. Samples and tests are not installed.
CMAKE_ARGS_EXTRA=( -DBUILD_SHARED_LIBS=ON -DSDLIMAGE_SAMPLES=OFF -DSDLIMAGE_TESTS=OFF
                   -DSDLIMAGE_DEPS_SHARED=OFF -DSDLIMAGE_VENDORED=OFF -DSDLIMAGE_STRICT=ON
                   -DSDLIMAGE_BACKEND_STB=OFF -DSDLIMAGE_BACKEND_IMAGEIO=OFF
                   -DSDLIMAGE_JXL=ON -DSDLIMAGE_AVIF=ON -DSDLIMAGE_TIF=ON -DSDLIMAGE_WEBP=ON )
