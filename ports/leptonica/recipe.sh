# Leptonica: image processing and analysis library -- morphology, binarization,
# connected components, rotation/deskew, scaling, colour quantization, page
# segmentation -- with readers and writers for PNG, JPEG, TIFF (incl. G4 fax),
# GIF, WebP, JPEG 2000, PNM, BMP, PostScript and PDF output. The image layer
# under Tesseract OCR (ports/tesseract).
VERSION=1.87.0; GIT=https://github.com/DanBloomberg/leptonica.git; REF=1.87.0
DEPS="zlib libpng libjpeg-turbo libtiff giflib libwebp openjpeg"
BUILDSYS=cmake
# Every image format on, and STRICT_CONF so a library that is not found fails
# the configure instead of silently dropping its format. lept.pc and the
# CMake package are installed (Tesseract finds it either way). The ~150
# demonstration/regression programs (BUILD_PROG) are not built.
CMAKE_ARGS_EXTRA=( -DBUILD_SHARED_LIBS=ON -DBUILD_PROG=OFF -DSW_BUILD=OFF -DSTRICT_CONF=ON
                   -DENABLE_ZLIB=ON -DENABLE_PNG=ON -DENABLE_JPEG=ON -DENABLE_TIFF=ON -DENABLE_GIF=ON
                   -DENABLE_WEBP=ON -DENABLE_OPENJPEG=ON )
