# gz-common 7.4.0

> Gazebo common library: console, filesystem, events, meshes and mesh loaders, images, heightmaps, audio/video, profiler

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/gazebosim/gz-common.git (tag `gz-common7_7.4.0`) |
| Build system | CMake |
| QNX patches | 1 |
| Build dependencies | [`gz-cmake`](../gz-cmake/) [`gz-utils`](../gz-utils/) [`gz-math`](../gz-math/) [`tinyxml2`](../tinyxml2/) [`libuuid`](../libuuid/) [`gdal`](../gdal/) [`ffmpeg`](../ffmpeg/) [`assimp`](../assimp/) [`spdlog`](../spdlog/) |
| Run-time dependencies | [`assimp`](../assimp/) [`ffmpeg`](../ffmpeg/) [`fmt`](../fmt/) [`gdal`](../gdal/) [`gz-math`](../gz-math/) [`gz-utils`](../gz-utils/) [`libuuid`](../libuuid/) [`spdlog`](../spdlog/) [`tinyxml2`](../tinyxml2/) [`zlib`](../zlib/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_gz_common`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `gz-common` (programs, shared libraries, run-time data) and `gz-common-dev` (headers, pkg-config/CMake files, static libraries; needs `gz-common`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`gz-common`](https://openqnx.github.io/oss/package/x86_64/gz-common.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/gz-common.html)) · [`gz-common-dev`](https://openqnx.github.io/oss/package/x86_64/gz-common-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/gz-common-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add gz-common` (dependencies come along); one version: `apk add gz-common=<version>` | `apk del gz-common` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install gz-common` (dependencies first) | `oss-get remove gz-common` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`gz-common-dev` the same way, by its own name (`apk add gz-common-dev`, `oss-get install gz-common-dev`, by hand with its own file and list `gz-common-dev.list`); remove it before `gz-common`, which it needs.

```sh
# on the QNX target, as root
apk add gz-common gz-common-dev
apk add qnx-test-gz-common && /usr/local/bin/qnx-port-tests/test_gz_common    # its on-target test, from tests-8.0.6-<arch>-g
apk del gz-common gz-common-dev qnx-test-gz-common
```

By hand (B-2), from the release `packages-8.0.6-<arch>-g`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-g/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/gz-common.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/gz-common.list
rm var/lib/manual/gz-common.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild gz-common` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (49 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild gz-cmake gz-utils gz-math tinyxml2 libuuid gdal ffmpeg assimp spdlog
```

<details><summary>Full build chain (49)</summary>

[`assimp`](../assimp/) [`brotli`](../brotli/) [`bzip2`](../bzip2/) [`c-ares`](../c-ares/) [`cli11`](../cli11/) [`curl`](../curl/) [`dav1d`](../dav1d/) [`eigen`](../eigen/) [`expat`](../expat/) [`ffmpeg`](../ffmpeg/) [`fmt`](../fmt/) [`gdal`](../gdal/) [`geos`](../geos/) [`gettext`](../gettext/) [`giflib`](../giflib/) [`gz-cmake`](../gz-cmake/) [`gz-math`](../gz-math/) [`gz-utils`](../gz-utils/) [`json-c`](../json-c/) [`lame`](../lame/) [`libdeflate`](../libdeflate/) [`libiconv`](../libiconv/) [`libjpeg-turbo`](../libjpeg-turbo/) [`libogg`](../libogg/) [`libpng`](../libpng/) [`libtheora`](../libtheora/) [`libtiff`](../libtiff/) [`libunistring`](../libunistring/) [`libuuid`](../libuuid/) [`libvorbis`](../libvorbis/) [`libvpx`](../libvpx/) [`libwebp`](../libwebp/) [`mpg123`](../mpg123/) [`ncurses`](../ncurses/) [`nghttp2`](../nghttp2/) [`nghttp3`](../nghttp3/) [`ngtcp2`](../ngtcp2/) [`openh264`](../openh264/) [`openssl`](../openssl/) [`opus`](../opus/) [`proj`](../proj/) [`spdlog`](../spdlog/) [`sqlite`](../sqlite/) [`tinyxml2`](../tinyxml2/) [`x264`](../x264/) [`x265`](../x265/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b gz-common7_7.4.0 --recurse-submodules --shallow-submodules \
    https://github.com/gazebosim/gz-common.git src/gz-common
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/gz-common < ports/gz-common/patches/0001-qnx-remotery-platform.patch
```

**[`0001-qnx-remotery-platform.patch`](patches/0001-qnx-remotery-platform.patch)** — Remotery: build on QNX as a POSIX platform.

> Remotery (the profiler gz-common bundles in profiler/src/Remotery) knows
> Windows, Linux, macOS and a few others, but not QNX: on QNX it took no
> platform branch at all, so the POSIX headers it needs (pthread, sockets,
> select, clock_gettime) were never included and the file did not compile.
> QNX is a POSIX system: define RMT_PLATFORM_QNX together with
> RMT_PLATFORM_POSIX, and include <time.h> and <sys/select.h>, which the
> Linux branch gets indirectly. QNX's <stddef.h> and <string.h> already declare
> rsize_t (C11 Annex K, as size_t): Remotery's own "typedef unsigned int
> rsize_t" for platforms without it would conflict, so skip it on QNX.
>
> Taken from QNX's port (github.com/qnx-ports/gz-common, branch
> qnx-gz-common7_7.4.0, commit e4c1e1e "QNX: Add support."), unchanged.

Touches: `profiler/src/Remotery/lib/Remotery.c`, `profiler/src/Remotery/lib/Remotery.h` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/gz-common -B build/$QNX_ARCH/gz-common -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DBUILD_DOCS=OFF
cmake --build build/$QNX_ARCH/gz-common -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/gz-common
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- gz-common: Gazebo's common library -- console/logging, filesystem, string and URI helpers, worker pools, the event system (events), meshes, images, animations and the mesh loaders (graphics: COLLADA, OBJ, STL, glTF/FBX through assimp), heightmaps and DEMs (geospatial, through GDAL), audio and video encoding/decoding (av, through FFmpeg), io helpers, the profiler (Remotery) and test helpers (testing).

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH gz-common`.

### 5. What it installs

194 files under `/usr/local`: 24 shared-library entries, 94 headers.

```
/usr/local/lib/libgz-common-av.so
/usr/local/lib/libgz-common-av.so.7
/usr/local/lib/libgz-common-av.so.7.4.0
/usr/local/lib/libgz-common-events.so
/usr/local/lib/libgz-common-events.so.7
/usr/local/lib/libgz-common-events.so.7.4.0
/usr/local/lib/libgz-common-geospatial.so
/usr/local/lib/libgz-common-geospatial.so.7
/usr/local/lib/libgz-common-geospatial.so.7.4.0
/usr/local/lib/libgz-common-graphics.so
/usr/local/lib/libgz-common-graphics.so.7
/usr/local/lib/libgz-common-graphics.so.7.4.0
/usr/local/lib/libgz-common-io.so
/usr/local/lib/libgz-common-io.so.7
/usr/local/lib/libgz-common-io.so.7.4.0
/usr/local/lib/libgz-common-profiler.so
...
```

The complete list is `stage/<arch>/.manifest/gz-common` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa gz-common
ls dists/8.0/*/ | grep '^gz-common-'
```

This writes `gz-common-<ver>-r0.tar.gz` (run time) and `gz-common-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add gz-common
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/gz-common-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/gz-common-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_gz_common`](../../tests/src/) links gz-common the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-gz-common`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-g`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-gz-common
/usr/local/bin/qnx-port-tests/test_gz_common
```

```
== gz-common ==
  ok   ...
PASS gz-common
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_gz_common` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_gz_common`](../../tests/src/) -- a program linked against gz-common the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - Split (keeps empty fields)
   - split (drops empty fields)
   - Join
   - StartsWith / EndsWith
   - PluralCast
   - trimmed / ltrimmed / rtrimmed
   - lowercase
   - replaceAll
   - Base64::Encode
   - Base64::Decode
   - sha1 (RFC 3174 'abc')
   - hash64
   - Uuid (version 4, unique)
   - uuid()
   - common::setenv / env
   - common::unsetenv
   - TempDirectory (created, valid)
   - TempDirectory::DoCleanup
   - joinPaths
   - basename / parentPath
   - isRelativePath
   - separator
   - createDirectories
   - exists / isFile
   - copyFile
   - ... and 49 more

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gz-common 7.4.0-r0 | ✅ PASS | 2026-12-15 | [log](../../tests/logs/8.0.6/aarch64le/gz-common-7.4.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gz-common 7.4.0-r1 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/gz-common-7.4.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gz-common 7.4.0-r0 | ✅ PASS | 2026-12-15 | [log](../../tests/logs/8.0.6/x86_64/gz-common-7.4.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gz-common 7.4.0-r1 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/gz-common-7.4.0-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **7.4.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add gz-common=<version>`), sources in `ported/gz-common/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates gz-common`; port one with `scripts/port-update gz-common`.

<details><summary>recipe.sh</summary>

```bash
# gz-common: Gazebo's common library -- console/logging, filesystem, string
# and URI helpers, worker pools, the event system (events), meshes, images,
# animations and the mesh loaders (graphics: COLLADA, OBJ, STL, glTF/FBX
# through assimp), heightmaps and DEMs (geospatial, through GDAL), audio and
# video encoding/decoding (av, through FFmpeg), io helpers, the profiler
# (Remotery) and test helpers (testing).
VERSION=7.4.0; GIT=https://github.com/gazebosim/gz-common.git; REF=gz-common7_7.4.0
DEPS="gz-cmake gz-utils gz-math tinyxml2 libuuid gdal ffmpeg assimp spdlog"
CMAKE_ARGS_EXTRA=( -DBUILD_DOCS=OFF )
# The profiler component's Remotery is built (as upstream); it is only active
# in programs built with ENABLE_PROFILER (gz-sim, gz-physics option).
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
