# gdal 3.13.4

> Geospatial Data Abstraction Library: raster and vector formats, coordinate transformation, gdal/ogr2ogr tools

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/OSGeo/gdal/releases/download/v3.13.4/gdal-3.13.4.tar.xz |
| SHA-256 | `25a42ef83b89f24686aea4f6ef83c245c507100a3733543512dad468209d819b` |
| Build system | CMake |
| QNX patches | 3 |
| Build dependencies | [`proj`](../proj/) [`geos`](../geos/) [`libtiff`](../libtiff/) [`libjpeg-turbo`](../libjpeg-turbo/) [`libpng`](../libpng/) [`zlib`](../zlib/) [`libdeflate`](../libdeflate/) [`zstd`](../zstd/) [`xz`](../xz/) [`json-c`](../json-c/) [`expat`](../expat/) [`sqlite`](../sqlite/) [`curl`](../curl/) |
| Run-time dependencies | [`curl`](../curl/) [`expat`](../expat/) [`geos`](../geos/) [`json-c`](../json-c/) [`libdeflate`](../libdeflate/) [`libjpeg-turbo`](../libjpeg-turbo/) [`libpng`](../libpng/) [`libtiff`](../libtiff/) [`proj`](../proj/) [`sqlite`](../sqlite/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_gdal`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `gdal` (programs, shared libraries, run-time data) and `gdal-dev` (headers, pkg-config/CMake files, static libraries; needs `gdal`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`gdal`](https://openqnx.github.io/oss/package/x86_64/gdal.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/gdal.html)) · [`gdal-dev`](https://openqnx.github.io/oss/package/x86_64/gdal-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/gdal-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add gdal` (dependencies come along); one version: `apk add gdal=<version>` | `apk del gdal` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install gdal` (dependencies first) | `oss-get remove gdal` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`gdal-dev` the same way, by its own name (`apk add gdal-dev`, `oss-get install gdal-dev`, by hand with its own file and list `gdal-dev.list`); remove it before `gdal`, which it needs.

```sh
# on the QNX target, as root
apk add gdal gdal-dev
apk add qnx-test-gdal && /usr/local/bin/qnx-port-tests/test_gdal    # its on-target test, from tests-8.0.6-<arch>-g
apk del gdal gdal-dev qnx-test-gdal
```

By hand (B-2), from the release `packages-8.0.6-<arch>-g`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-g/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/gdal.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/gdal.list
rm var/lib/manual/gdal.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild gdal` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (25 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild proj geos libtiff libjpeg-turbo libpng zlib libdeflate zstd xz json-c expat sqlite curl
```

<details><summary>Full build chain (25)</summary>

[`brotli`](../brotli/) [`c-ares`](../c-ares/) [`curl`](../curl/) [`expat`](../expat/) [`geos`](../geos/) [`gettext`](../gettext/) [`giflib`](../giflib/) [`json-c`](../json-c/) [`libdeflate`](../libdeflate/) [`libiconv`](../libiconv/) [`libjpeg-turbo`](../libjpeg-turbo/) [`libpng`](../libpng/) [`libtiff`](../libtiff/) [`libunistring`](../libunistring/) [`libwebp`](../libwebp/) [`ncurses`](../ncurses/) [`nghttp2`](../nghttp2/) [`nghttp3`](../nghttp3/) [`ngtcp2`](../ngtcp2/) [`openssl`](../openssl/) [`proj`](../proj/) [`sqlite`](../sqlite/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
URL=https://github.com/OSGeo/gdal/releases/download/v3.13.4/gdal-3.13.4.tar.xz
mkdir -p dist src/gdal
curl -fL -o dist/$(basename $URL) $URL
echo "25a42ef83b89f24686aea4f6ef83c245c507100a3733543512dad468209d819b  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/gdal --strip-components=1
```

### 3. Apply the QNX patches

3 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/gdal < ports/gdal/patches/0001-qnx-no-dirent-d-type.patch
patch -p1 -d src/gdal < ports/gdal/patches/0002-json-c-include-path.patch
patch -p1 -d src/gdal < ports/gdal/patches/0003-qnx-sys-link-h.patch
```

**[`0001-qnx-no-dirent-d-type.patch`](patches/0001-qnx-no-dirent-d-type.patch)** — Do not read dirent.d_type on QNX: stat the entry, as on Solaris and Haiku.

> VSIDIRUnixStdio::NextDirEntry() (the directory walker behind VSIOpenDir,
> VSIGetNextDirEntry and recursive VSIReadDirRecursive) takes the file type
> from struct dirent's d_type when the platform has it, and stats the file
> only when d_type is DT_UNKNOWN. QNX's struct dirent has no d_type member
> (the type comes from readdir's dirent_extra, D_FLAG_STAT, if asked for),
> so the file did not compile. Treat QNX like Solaris and Haiku, which have
> no d_type either: an entry is stat()ed when its mode, size and time are
> asked for, and its type is left unknown (bModeKnown false) when only
> names were, as there.
>
> ---

Touches: `port/cpl_vsil_unix_stdio_64.cpp` · Upstream status: Pending

**[`0002-json-c-include-path.patch`](patches/0002-json-c-include-path.patch)** — gdal: include json-c as <json-c/json.h>.

> With the external json-c, eleven files include <json.h> or "json.h", which the build
> finds through json-c's include/json-c directory. In a prefix that also
> holds another library's include/json.h (the libjson component), GCC takes
> that one: GEOS and other dependencies put include/ itself among the
> SYSTEM directories ahead of include/json-c, and an -I for a directory that
> is already an -isystem is ignored. "json-c/json.h" is unambiguous.
> (GDAL's internal libjson copy, not used here, keeps <json.h>.)

Touches: `ogr/ogrgeojsonwriter.cpp`, `ogr/ogrsf_frmts/geojson/ogrgeojsonlayer.cpp`, `ogr/ogrsf_frmts/geojson/ogrgeojsonutils.cpp`, `ogr/ogrsf_frmts/geojson/ogrjsoncollectionstreamingparser.cpp`, `ogr/ogrsf_frmts/geojson/ogrjsoncollectionstreamingparser.h`, `ogr/ogrsf_frmts/geojson/ogrtopojsonreader.cpp` … · Upstream status: QNX-specific (prefix layout)

**[`0003-qnx-sys-link-h.patch`](patches/0003-qnx-sys-link-h.patch)** — gdal: QNX declares dl_iterate_phdr() in <sys/link.h>.

> apps/gdalgetgdalpath.cpp finds libgdal.so with dl_iterate_phdr() when
> CMake detects it (HAVE_DL_ITERATE_PHDR), and includes <link.h> for it.
> QNX has the function and struct dl_phdr_info, declared in <sys/link.h>;
> there is no <link.h>, and the callback takes a const struct dl_phdr_info *.

Touches: `apps/gdalgetgdalpath.cpp` · Upstream status: Pending

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/gdal -B build/$QNX_ARCH/gdal -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DBUILD_SHARED_LIBS=ON \
      -DBUILD_APPS=ON \
      -DBUILD_TESTING=OFF \
      -DBUILD_PYTHON_BINDINGS=OFF \
      -DBUILD_JAVA_BINDINGS=OFF \
      -DBUILD_CSHARP_BINDINGS=OFF \
      -DGDAL_USE_EXTERNAL_LIBS=OFF \
      -DGDAL_USE_INTERNAL_LIBS=WHEN_NO_EXTERNAL \
      -DGDAL_USE_GEOS=ON \
      -DGDAL_USE_TIFF=ON \
      -DGDAL_USE_JPEG=ON \
      -DGDAL_USE_PNG=ON \
      -DGDAL_USE_ZLIB=ON \
      -DGDAL_USE_DEFLATE=ON \
      -DGDAL_USE_ZSTD=ON \
      -DGDAL_USE_LIBLZMA=ON \
      -DGDAL_USE_JSONC=ON \
      -DGDAL_USE_EXPAT=ON \
      -DGDAL_USE_SQLITE3=ON \
      -DGDAL_USE_CURL=ON \
      -DGDAL_USE_GEOTIFF_INTERNAL=ON \
      -DGDAL_USE_ICONV=OFF \
      -DJSONC_INCLUDE_DIR="$STAGE$PREFIX/include/json-c" \
      -DCMAKE_USER_MAKE_RULES_OVERRIDE="$RECIPE_DIR/gdal/files/qcc-isystem.cmake"
cmake --build build/$QNX_ARCH/gdal -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/gdal
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- GDAL: the Geospatial Data Abstraction Library -- raster (GeoTIFF/COG, PNG, JPEG, VRT, MEM, ...) and vector (GeoPackage, Shapefile, GeoJSON, CSV, FlatGeobuf, MBTiles, KML, GPX, ...) drivers behind one API, coordinate transformation with PROJ, warping, the algorithms (contour, rasterize, polygonize, viewshed, ...), /vsi virtual file systems (/vsimem, /vsizip, /vsigzip, /vsicurl) and the tools (gdal, gdalinfo, gdal_translate, gdalwarp, ogrinfo, ogr2ogr, ...). A small configuration, from the components already here only: the default "every library CMake can find" is switched off (GDAL_USE_EXTERNAL_LIBS=OFF) and these are named one by one: PROJ (required), GEOS (geometry operations), libtiff, libjpeg-turbo, libpng, zlib, libdeflate, zstd, liblzma, json-c, Expat (KML, GPX, OSM, ...), SQLite (GeoPackage, the SQLite driver, MBTiles) and curl (/vsicurl, WMS, ...). libgeotiff, qhull, LERC and the other small libraries are GDAL's internal copies. The drivers that need anything else (HDF, NetCDF, PDF, WebP, JPEG 2000, PostgreSQL, ...) are not built; they can be added with their components later. No Python, Java or C# bindings (BUILD_PYTHON_BINDINGS would find the build machine's Python and SWIG): a python3-gdal port would build them against the target's Python separately. patches/0001: QNX's struct dirent has no d_type. No iconv: CPLRecode() keeps to its built-in UTF-8 / ISO-8859-1 / CP437 / CP1252 conversions. The library is libgdal.so.39 (GDAL_SOVERSION of 3.13).

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH gdal`.

### 5. What it installs

503 files under `/usr/local`: 3 shared-library entries, 30 programs, 102 headers.

```
/usr/local/lib/libgdal.so
/usr/local/lib/libgdal.so.39
/usr/local/lib/libgdal.so.39.3.13.4
/usr/local/bin/gdal
/usr/local/bin/gdal-config
/usr/local/bin/gdal_contour
/usr/local/bin/gdal_create
/usr/local/bin/gdal_footprint
/usr/local/bin/gdal_grid
/usr/local/bin/gdal_rasterize
/usr/local/bin/gdal_translate
/usr/local/bin/gdal_viewshed
/usr/local/bin/gdaladdo
/usr/local/bin/gdalbuildvrt
/usr/local/bin/gdaldem
/usr/local/bin/gdalenhance
...
```

The complete list is `stage/<arch>/.manifest/gdal` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa gdal
ls dists/8.0/*/ | grep '^gdal-'
```

This writes `gdal-<ver>-r0.tar.gz` (run time) and `gdal-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add gdal
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/gdal-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/gdal-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_gdal`](../../tests/src/) links gdal the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-gdal`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-g`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-gdal
/usr/local/bin/qnx-port-tests/test_gdal
```

```
== gdal ==
  ok   ...
PASS gdal
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_gdal` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_gdal`](../../tests/src/) -- a program linked against gdal the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - GDAL 3.13.4
   - drivers GTiff, COG, PNG, JPEG, MEM, VRT, GPKG, GeoJSON, Shapefile, CSV, FlatGeobuf, KML, GPX, SQLite, MBTiles
   - built with GEOS 3.15
   - write 4x3 pixels to a MEM dataset
   - statistics: min 0, max 110, mean 55
   - population standard deviation of 0,10,...,110 is sqrt(1191.67) = 34.5205
   - CreateCopy to a DEFLATE GeoTIFF in /vsimem
   - the GeoTIFF reads back pixel for pixel
   - geotransform kept
   - spatial reference kept: EPSG:4326
   - IMAGE_STRUCTURE COMPRESSION=DEFLATE
   - PNG written with its signature
   - PNG reads back pixel for pixel
   - EPSG:4326 -> EPSG:3857 transformation (proj.db found)
   - (0,0)->(0,0), (180,0)->(20037508.3428,0), (0,45)->(0,5621521.4862)
   - WKT polygon parsed, area 4
   - GEOS: intersection area 1, union area 7
   - intersects but does not contain
   - temporary directory
   - VSIReadDirRecursive lists the GeoPackage and the subdirectory
   - VSIOpenDir entries carry their type (stat()ed on QNX)

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gdal 3.13.3-r0 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/gdal-3.13.3-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gdal 3.13.4-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/aarch64le/gdal-3.13.4-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gdal 3.13.3-r0 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/gdal-3.13.3-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gdal 3.13.4-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/x86_64/gdal-3.13.4-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **3.13.4**. Kept from earlier: `3.13.3` ([recipe and patches](versions/3.13.3/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add gdal=<version>`), sources in `ported/gdal/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates gdal`; port one with `scripts/port-update gdal`.

<details><summary>recipe.sh</summary>

```bash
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
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
