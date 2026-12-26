# gz-sensors 10.2.0

> Gazebo sensors: sensor models (IMU, lidar, cameras, NavSat, ...) with noise models and transport publishers

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/gazebosim/gz-sensors.git (tag `gz-sensors10_10.2.0`) |
| Build system | CMake |
| QNX patches | 0 |
| Build dependencies | [`gz-cmake`](../gz-cmake/) [`gz-utils`](../gz-utils/) [`gz-math`](../gz-math/) [`gz-common`](../gz-common/) [`gz-msgs`](../gz-msgs/) [`gz-transport`](../gz-transport/) [`gz-rendering`](../gz-rendering/) [`sdformat`](../sdformat/) [`protobuf`](../protobuf/) [`eigen`](../eigen/) |
| Run-time dependencies | [`abseil`](../abseil/) [`fmt`](../fmt/) [`gz-common`](../gz-common/) [`gz-math`](../gz-math/) [`gz-msgs`](../gz-msgs/) [`gz-rendering`](../gz-rendering/) [`gz-transport`](../gz-transport/) [`gz-utils`](../gz-utils/) [`libuuid`](../libuuid/) [`protobuf`](../protobuf/) [`sdformat`](../sdformat/) [`spdlog`](../spdlog/) [`tinyxml2`](../tinyxml2/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_gz_sensors`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `gz-sensors` (programs, shared libraries, run-time data) and `gz-sensors-dev` (headers, pkg-config/CMake files, static libraries; needs `gz-sensors`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`gz-sensors`](https://openqnx.github.io/oss/package/x86_64/gz-sensors.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/gz-sensors.html)) · [`gz-sensors-dev`](https://openqnx.github.io/oss/package/x86_64/gz-sensors-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/gz-sensors-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add gz-sensors` (dependencies come along); one version: `apk add gz-sensors=<version>` | `apk del gz-sensors` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install gz-sensors` (dependencies first) | `oss-get remove gz-sensors` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`gz-sensors-dev` the same way, by its own name (`apk add gz-sensors-dev`, `oss-get install gz-sensors-dev`, by hand with its own file and list `gz-sensors-dev.list`); remove it before `gz-sensors`, which it needs.

```sh
# on the QNX target, as root
apk add gz-sensors gz-sensors-dev
apk add qnx-test-gz-sensors && /usr/local/bin/qnx-port-tests/test_gz_sensors    # its on-target test, from tests-8.0.6-<arch>-g
apk del gz-sensors gz-sensors-dev qnx-test-gz-sensors
```

By hand (B-2), from the release `packages-8.0.6-<arch>-g`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-g/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/gz-sensors.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/gz-sensors.list
rm var/lib/manual/gz-sensors.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild gz-sensors` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (76 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild gz-cmake gz-utils gz-math gz-common gz-msgs gz-transport gz-rendering sdformat protobuf eigen
```

<details><summary>Full build chain (76)</summary>

[`abseil`](../abseil/) [`assimp`](../assimp/) [`brotli`](../brotli/) [`bzip2`](../bzip2/) [`c-ares`](../c-ares/) [`cli11`](../cli11/) [`console_bridge`](../console_bridge/) [`cppzmq`](../cppzmq/) [`curl`](../curl/) [`dav1d`](../dav1d/) [`eigen`](../eigen/) [`expat`](../expat/) [`ffmpeg`](../ffmpeg/) [`fmt`](../fmt/) [`freeimage`](../freeimage/) [`freetype`](../freetype/) [`gdal`](../gdal/) [`gdbm`](../gdbm/) [`geos`](../geos/) [`gettext`](../gettext/) [`giflib`](../giflib/) [`gz-cmake`](../gz-cmake/) [`gz-common`](../gz-common/) [`gz-math`](../gz-math/) [`gz-msgs`](../gz-msgs/) [`gz-plugin`](../gz-plugin/) [`gz-rendering`](../gz-rendering/) [`gz-transport`](../gz-transport/) [`gz-utils`](../gz-utils/) [`json-c`](../json-c/) [`lame`](../lame/) [`libdeflate`](../libdeflate/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libjpeg-turbo`](../libjpeg-turbo/) [`libogg`](../libogg/) [`libpng`](../libpng/) [`libsodium`](../libsodium/) [`libtheora`](../libtheora/) [`libtiff`](../libtiff/) [`libunistring`](../libunistring/) [`libuuid`](../libuuid/) [`libvorbis`](../libvorbis/) [`libvpx`](../libvpx/) [`libwebp`](../libwebp/) [`libxml2`](../libxml2/) [`libzmq`](../libzmq/) [`llvm`](../llvm/) [`mesa`](../mesa/) [`mpg123`](../mpg123/) [`ncurses`](../ncurses/) [`nghttp2`](../nghttp2/) [`nghttp3`](../nghttp3/) [`ngtcp2`](../ngtcp2/) [`ogre-next`](../ogre-next/) [`openh264`](../openh264/) [`openssl`](../openssl/) [`opus`](../opus/) [`proj`](../proj/) [`protobuf`](../protobuf/) [`python3`](../python3/) [`rapidjson`](../rapidjson/) [`readline`](../readline/) [`sdformat`](../sdformat/) [`spdlog`](../spdlog/) [`sqlite`](../sqlite/) [`tinyxml2`](../tinyxml2/) [`urdfdom`](../urdfdom/) [`urdfdom_headers`](../urdfdom_headers/) [`wayland`](../wayland/) [`wayland-protocols`](../wayland-protocols/) [`x264`](../x264/) [`x265`](../x265/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b gz-sensors10_10.2.0 --recurse-submodules --shallow-submodules \
    https://github.com/gazebosim/gz-sensors.git src/gz-sensors
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/gz-sensors -B build/$QNX_ARCH/gz-sensors -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DBUILD_DOCS=OFF
cmake --build build/$QNX_ARCH/gz-sensors -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/gz-sensors
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- gz-sensors: Gazebo's sensor models -- air pressure and speed, altimeter, IMU, force/torque, magnetometer, NavSat, logical camera, CPU lidar, and the rendering sensors (cameras of every kind, GPU lidar, DVL) built on gz-rendering -- with their noise models and gz-transport publishers.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH gz-sensors`.

### 5. What it installs

250 files under `/usr/local`: 63 shared-library entries, 79 headers.

```
/usr/local/lib/libgz-sensors-air_pressure.so
/usr/local/lib/libgz-sensors-air_pressure.so.10
/usr/local/lib/libgz-sensors-air_pressure.so.10.2.0
/usr/local/lib/libgz-sensors-air_speed.so
/usr/local/lib/libgz-sensors-air_speed.so.10
/usr/local/lib/libgz-sensors-air_speed.so.10.2.0
/usr/local/lib/libgz-sensors-altimeter.so
/usr/local/lib/libgz-sensors-altimeter.so.10
/usr/local/lib/libgz-sensors-altimeter.so.10.2.0
/usr/local/lib/libgz-sensors-boundingbox_camera.so
/usr/local/lib/libgz-sensors-boundingbox_camera.so.10
/usr/local/lib/libgz-sensors-boundingbox_camera.so.10.2.0
/usr/local/lib/libgz-sensors-camera.so
/usr/local/lib/libgz-sensors-camera.so.10
/usr/local/lib/libgz-sensors-camera.so.10.2.0
/usr/local/lib/libgz-sensors-cpu_lidar.so
...
```

The complete list is `stage/<arch>/.manifest/gz-sensors` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa gz-sensors
ls dists/8.0/*/ | grep '^gz-sensors-'
```

This writes `gz-sensors-<ver>-r0.tar.gz` (run time) and `gz-sensors-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add gz-sensors
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/gz-sensors-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/gz-sensors-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_gz_sensors`](../../tests/src/) links gz-sensors the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-gz-sensors`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-g`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-gz-sensors
/usr/local/bin/qnx-port-tests/test_gz_sensors
```

```
== gz-sensors ==
  ok   ...
PASS gz-sensors
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_gz_sensors` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_gz_sensors`](../../tests/src/) -- a program linked against gz-sensors the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - SensorFactory: air_pressure
   - air_pressure: update rate / name / topic
   - air_pressure: reference altitude 0
   - air_pressure: message at t = 1 s
   - air_pressure: 101288.9657925308 Pa at 3 m (upstream value)
   - SensorFactory: altimeter
   - altimeter: initial readings 0
   - altimeter: position relative to reference
   - altimeter: published reference / position / velocity
   - SensorFactory: imu
   - imu: Update
   - imu: at rest it measures -gravity (upstream test)
   - imu: angular velocity and stamp of the second update
   - imu: topic
   - imu: default topic /imu (upstream test)

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gz-sensors 10.2.0-r0 | ✅ PASS | 2026-12-15 | [log](../../tests/logs/8.0.6/aarch64le/gz-sensors-10.2.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gz-sensors 10.2.0-r1 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/aarch64le/gz-sensors-10.2.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gz-sensors 10.2.0-r2 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/gz-sensors-10.2.0-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gz-sensors 10.2.0-r3 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/aarch64le/gz-sensors-10.2.0-r3.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gz-sensors 10.2.0-r0 | ✅ PASS | 2026-12-15 | [log](../../tests/logs/8.0.6/x86_64/gz-sensors-10.2.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gz-sensors 10.2.0-r1 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/x86_64/gz-sensors-10.2.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gz-sensors 10.2.0-r2 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/x86_64/gz-sensors-10.2.0-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gz-sensors 10.2.0-r3 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/x86_64/gz-sensors-10.2.0-r3.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **10.2.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add gz-sensors=<version>`), sources in `ported/gz-sensors/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates gz-sensors`; port one with `scripts/port-update gz-sensors`.

<details><summary>recipe.sh</summary>

```bash
# gz-sensors: Gazebo's sensor models -- air pressure and speed, altimeter,
# IMU, force/torque, magnetometer, NavSat, logical camera, CPU lidar, and the
# rendering sensors (cameras of every kind, GPU lidar, DVL) built on
# gz-rendering -- with their noise models and gz-transport publishers.
VERSION=10.2.0; GIT=https://github.com/gazebosim/gz-sensors.git; REF=gz-sensors10_10.2.0
DEPS="gz-cmake gz-utils gz-math gz-common gz-msgs gz-transport gz-rendering sdformat protobuf eigen"
CMAKE_ARGS_EXTRA=( -DBUILD_DOCS=OFF )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
