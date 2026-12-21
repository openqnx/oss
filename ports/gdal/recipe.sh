# GDAL: the Geospatial Data Abstraction Library -- raster (GeoTIFF/COG, PNG,
# JPEG, VRT, MEM, ...) and vector (GeoPackage,
# Shapefile, GeoJSON, CSV, FlatGeobuf, MBTiles, KML, GPX, ...) drivers
# behind one API, coordinate transformation with PROJ, warping, the
# algorithms (contour, rasterize, polygonize, viewshed, ...), /vsi virtual
# file systems (/vsimem, /vsizip, /vsigzip, /vsicurl) and the tools
# (gdal, gdalinfo, gdal_translate, gdalwarp, ogrinfo, ogr2ogr, ...).
# A small configuration, from the components already here only: the
# default "every library CMake can find" is switched off
# (GDAL_USE_EXTERNAL_LIBS=OFF) and these are named one by one: PROJ
# (required), GEOS (geometry operations), libtiff, libjpeg-turbo, libpng,
# zlib, libdeflate, zstd, liblzma, json-c, Expat (KML, GPX, OSM, ...),
# SQLite (GeoPackage, the SQLite driver, MBTiles) and curl (/vsicurl,
# WMS, ...). libgeotiff, qhull, LERC and the other small libraries are
# GDAL's internal copies. The drivers that need anything else (HDF, NetCDF,
# PDF, WebP, JPEG 2000, PostgreSQL, ...) are not built; they can be added
# with their components later.
# No Python, Java or C# bindings (BUILD_PYTHON_BINDINGS would find the build
# machine's Python and SWIG): a python3-gdal port would build them against
# the target's Python separately.
# patches/0001: QNX's struct dirent has no d_type.
# No iconv: CPLRecode() keeps to its built-in UTF-8 / ISO-8859-1 / CP437 /
# CP1252 conversions.
# The library is libgdal.so.39 (GDAL_SOVERSION of 3.13).
VERSION=3.13.4
TARBALL=https://github.com/OSGeo/gdal/releases/download/v3.13.4/gdal-3.13.4.tar.xz
SHA256=25a42ef83b89f24686aea4f6ef83c245c507100a3733543512dad468209d819b
DEPS="proj geos libtiff libjpeg-turbo libpng zlib libdeflate zstd xz json-c expat sqlite curl"
BUILDSYS=cmake
CMAKE_ARGS_EXTRA=( -DBUILD_SHARED_LIBS=ON -DBUILD_APPS=ON -DBUILD_TESTING=OFF
                   -DBUILD_PYTHON_BINDINGS=OFF -DBUILD_JAVA_BINDINGS=OFF -DBUILD_CSHARP_BINDINGS=OFF
                   -DGDAL_USE_EXTERNAL_LIBS=OFF -DGDAL_USE_INTERNAL_LIBS=WHEN_NO_EXTERNAL
                   -DGDAL_USE_GEOS=ON -DGDAL_USE_TIFF=ON -DGDAL_USE_JPEG=ON -DGDAL_USE_PNG=ON
                   -DGDAL_USE_ZLIB=ON -DGDAL_USE_DEFLATE=ON -DGDAL_USE_ZSTD=ON -DGDAL_USE_LIBLZMA=ON
                   -DGDAL_USE_JSONC=ON -DGDAL_USE_EXPAT=ON -DGDAL_USE_SQLITE3=ON -DGDAL_USE_CURL=ON
                   -DGDAL_USE_GEOTIFF_INTERNAL=ON -DGDAL_USE_ICONV=OFF
                   # json-c's own directory: FindJSONC would otherwise take the json.h of
                   # the libjson port in include/ and the build fails on json_object
                   -DJSONC_INCLUDE_DIR="$STAGE$PREFIX/include/json-c"
                   # ... and as "-isystem", ahead of the toolchain's -isystem for include/
                   # (CMake 3.28 gives qcc "-Wp,-isystem,", which goes after it)
                   -DCMAKE_USER_MAKE_RULES_OVERRIDE="$RECIPE_DIR/gdal/files/qcc-isystem.cmake"
                   # <json.h> -> <json-c/json.h>: patch 0002
                   )
