# dlib: a C++ toolkit of machine-learning algorithms and the tools around
# them -- linear algebra (matrix, BLAS/LAPACK backed), optimization, SVMs and
# other classic learners, a deep-learning API (CPU), image processing with
# object and face detection, serialization, threading, networking. The
# shared library libdlib with the headers, pkg-config and CMake files.
# BSL-1.0.
VERSION=20.1; GIT=https://github.com/davisking/dlib.git; REF=v20.1
# openblas: BLAS and LAPACK for the matrix code (it carries LAPACK).
# libpng, libjpeg-turbo, giflib, libwebp: load_image()/save_*() of those
# formats, from the staged libraries instead of dlib's bundled libpng/zlib
# and libjpeg sources. sqlite: dlib::database.
DEPS="openblas libpng zlib libjpeg-turbo giflib libwebp sqlite"
BUILDSYS=cmake
CMAKE_ARGS_EXTRA=(
  -DBUILD_SHARED_LIBS=ON
  # The GUI classes are written for X11, which QNX does not have.
  -DDLIB_NO_GUI_SUPPORT=ON
  # No CUDA or MKL on QNX; the FFmpeg video classes and JPEG XL are left out
  # (two large dependencies for one loader each).
  -DDLIB_USE_CUDA=OFF -DDLIB_USE_MKL_FFT=OFF -DDLIB_USE_MKL_SEQUENTIAL=OFF -DDLIB_USE_MKL_WITH_TBB=OFF
  -DDLIB_USE_FFMPEG=OFF -DDLIB_JXL_SUPPORT=OFF
  -DDLIB_USE_BLAS=ON -DDLIB_USE_LAPACK=ON
  -DDLIB_PNG_SUPPORT=ON -DDLIB_JPEG_SUPPORT=ON -DDLIB_GIF_SUPPORT=ON -DDLIB_WEBP_SUPPORT=ON
  -DDLIB_LINK_WITH_SQLITE3=ON
)
