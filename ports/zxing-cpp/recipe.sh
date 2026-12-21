# ZXing-C++: barcode reading and writing -- QR Code, Micro QR, rMQR, Aztec,
# DataMatrix, PDF417, MaxiCode (read), EAN/UPC, Code 39/93/128, Codabar, ITF,
# DataBar, DX film edge -- from camera frames or images (any pixel format
# through ImageView), and creation of codes (Image, SVG, text). C++20 library
# and its C API (ZXing/ZXingC.h).
VERSION=3.2.2; GIT=https://github.com/zxing-cpp/zxing-cpp.git; REF=v3.2.2
DEPS=""
BUILDSYS=cmake
# - writers: ON = the new zint-based writer (all formats), built from the
#   copy of libzint in the source tree (ZXING_USE_BUNDLED_ZINT, no PNG):
#   nothing is downloaded at configure time;
# - the example programs ZXingReader/ZXingWriter are off: they need stb_image,
#   which CMake would clone from GitHub during the build (no stb component here);
# - no Python module, unit or black-box tests, documentation.
CMAKE_ARGS_EXTRA=( -DBUILD_SHARED_LIBS=ON -DZXING_READERS=ON -DZXING_WRITERS=ON -DZXING_USE_BUNDLED_ZINT=ON
                   -DZXING_C_API=ON -DZXING_EXAMPLES=OFF -DZXING_DEPENDENCIES=LOCAL
                   -DZXING_UNIT_TESTS=OFF -DZXING_BLACKBOX_TESTS=OFF -DZXING_PYTHON_MODULE=OFF )
