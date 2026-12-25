# Tesseract: optical character recognition -- the LSTM engine and the legacy
# engine, 100+ languages through trained data files, output as text, hOCR,
# ALTO, TSV, searchable PDF; libtesseract (C++ and C API) and the tesseract
# program. The English model is the separate tesseract-data-eng component:
# models are data, chosen per language, and the program needs at least one.
VERSION=5.5.6; GIT=https://github.com/tesseract-ocr/tesseract.git; REF=5.5.6
DEPS="leptonica libarchive libtiff"
RUNTIME_DEPS="tesseract-data-eng"
BUILDSYS=cmake
# - libarchive: models packed in archives; libtiff: multi-page TIFF input;
#   curl off (reading images from URLs: not something an OCR on a device
#   should do on its own);
# - no training tools (they need ICU, Pango and Cairo and are for making
#   models, not using them); no ScrollView debugging viewer (a Java GUI);
# - SIMD: what the compiler supports, chosen at run time (AVX/AVX2/FMA/SSE4.1
#   on x86_64, NEON on aarch64); no -march=native (ENABLE_NATIVE OFF);
# - OpenMP off (upstream default: slower in practice, issue #1662);
# - no precompiled headers or ccache (every build starts clean);
# - LEPT_TIFF_RESULT=0: CMake asks whether Leptonica can write TIFF by
#   running a test program, which a cross build cannot; ports/leptonica is
#   built with TIFF (STRICT_CONF), so the answer is "yes" (exit status 0).
# TESSDATA_PREFIX: without it the compiled-in model directory is "./";
# $PREFIX/share makes it $PREFIX/share/tessdata/, where the configs are
# installed and tesseract-data-eng puts eng.traineddata (the environment
# variable TESSDATA_PREFIX and --tessdata-dir still override it).
CMAKE_ARGS_EXTRA=( -DBUILD_SHARED_LIBS=ON -DBUILD_TRAINING_TOOLS=OFF -DGRAPHICS_DISABLED=ON
                   -DDISABLE_CURL=ON -DDISABLE_ARCHIVE=OFF -DDISABLE_TIFF=OFF -DOPENMP_BUILD=OFF
                   -DENABLE_NATIVE=OFF -DENABLE_PRECOMPILED_HEADERS=OFF -DENABLE_CCACHE=OFF
                   -DINSTALL_CONFIGS=ON -DBUILD_TESTS=OFF -DTESSDATA_PREFIX="$PREFIX/share"
                   -DLEPT_TIFF_RESULT=0 -DLEPT_TIFF_RESULT__TRYRUN_OUTPUT= )
