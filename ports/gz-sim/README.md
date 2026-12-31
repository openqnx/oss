# gz-sim 10.7.0

> Gazebo Sim: the robot simulator (ECS server, physics/sensor/control systems, GUI plugins, websocket server)

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/gazebosim/gz-sim.git (tag `gz-sim10_10.7.0`) |
| Build system | CMake |
| QNX patches | 4 |
| Build dependencies | [`gz-cmake`](../gz-cmake/) [`gz-utils`](../gz-utils/) [`gz-math`](../gz-math/) [`gz-common`](../gz-common/) [`gz-plugin`](../gz-plugin/) [`gz-msgs`](../gz-msgs/) [`gz-transport`](../gz-transport/) [`sdformat`](../sdformat/) [`gz-fuel-tools`](../gz-fuel-tools/) [`gz-physics`](../gz-physics/) [`gz-rendering`](../gz-rendering/) [`gz-sensors`](../gz-sensors/) [`gz-gui`](../gz-gui/) [`protobuf`](../protobuf/) [`tinyxml2`](../tinyxml2/) [`qt6`](../qt6/) [`libwebsockets`](../libwebsockets/) |
| Run-time dependencies | [`abseil`](../abseil/) [`ffmpeg`](../ffmpeg/) [`fmt`](../fmt/) [`gz-common`](../gz-common/) [`gz-fuel-tools`](../gz-fuel-tools/) [`gz-gui`](../gz-gui/) [`gz-math`](../gz-math/) [`gz-msgs`](../gz-msgs/) [`gz-physics`](../gz-physics/) [`gz-plugin`](../gz-plugin/) [`gz-rendering`](../gz-rendering/) [`gz-sensors`](../gz-sensors/) [`gz-transport`](../gz-transport/) [`gz-utils`](../gz-utils/) [`libuuid`](../libuuid/) [`libwebsockets`](../libwebsockets/) [`openssl`](../openssl/) [`protobuf`](../protobuf/) [`qt6`](../qt6/) [`sdformat`](../sdformat/) [`spdlog`](../spdlog/) [`tinyxml2`](../tinyxml2/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_gz_sim`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `gz-sim` (programs, shared libraries, run-time data) and `gz-sim-dev` (headers, pkg-config/CMake files, static libraries; needs `gz-sim`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`gz-sim`](https://openqnx.github.io/oss/package/x86_64/gz-sim.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/gz-sim.html)) · [`gz-sim-dev`](https://openqnx.github.io/oss/package/x86_64/gz-sim-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/gz-sim-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add gz-sim` (dependencies come along); one version: `apk add gz-sim=<version>` | `apk del gz-sim` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install gz-sim` (dependencies first) | `oss-get remove gz-sim` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`gz-sim-dev` the same way, by its own name (`apk add gz-sim-dev`, `oss-get install gz-sim-dev`, by hand with its own file and list `gz-sim-dev.list`); remove it before `gz-sim`, which it needs.

```sh
# on the QNX target, as root
apk add gz-sim gz-sim-dev
apk add qnx-test-gz-sim && /usr/local/bin/qnx-port-tests/test_gz_sim    # its on-target test, from tests-8.0.6-<arch>-g
apk del gz-sim gz-sim-dev qnx-test-gz-sim
```

By hand (B-2), from the release `packages-8.0.6-<arch>-g`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-g/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/gz-sim.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/gz-sim.list
rm var/lib/manual/gz-sim.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild gz-sim` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (142 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild gz-cmake gz-utils gz-math gz-common gz-plugin gz-msgs gz-transport sdformat gz-fuel-tools gz-physics gz-rendering gz-sensors gz-gui protobuf tinyxml2 qt6 libwebsockets
```

<details><summary>Full build chain (142)</summary>

[`abseil`](../abseil/) [`aom`](../aom/) [`assimp`](../assimp/) [`brotli`](../brotli/) [`bullet3`](../bullet3/) [`bzip2`](../bzip2/) [`c-ares`](../c-ares/) [`cairo`](../cairo/) [`cli11`](../cli11/) [`console_bridge`](../console_bridge/) [`cppzmq`](../cppzmq/) [`curl`](../curl/) [`dartsim`](../dartsim/) [`dav1d`](../dav1d/) [`double-conversion`](../double-conversion/) [`e2fsprogs`](../e2fsprogs/) [`eigen`](../eigen/) [`expat`](../expat/) [`fcl`](../fcl/) [`fdk-aac`](../fdk-aac/) [`ffmpeg`](../ffmpeg/) [`file`](../file/) [`flac`](../flac/) [`fluidsynth`](../fluidsynth/) [`fmt`](../fmt/) [`fontconfig`](../fontconfig/) [`freeimage`](../freeimage/) [`freetype`](../freetype/) [`fribidi`](../fribidi/) [`gdal`](../gdal/) [`gdbm`](../gdbm/) [`geos`](../geos/) [`gettext`](../gettext/) [`giflib`](../giflib/) [`glib`](../glib/) [`graphite2`](../graphite2/) [`gst-plugins-bad`](../gst-plugins-bad/) [`gst-plugins-base`](../gst-plugins-base/) [`gstreamer`](../gstreamer/) [`gz-cmake`](../gz-cmake/) [`gz-common`](../gz-common/) [`gz-fuel-tools`](../gz-fuel-tools/) [`gz-gui`](../gz-gui/) [`gz-math`](../gz-math/) [`gz-msgs`](../gz-msgs/) [`gz-physics`](../gz-physics/) [`gz-plugin`](../gz-plugin/) [`gz-rendering`](../gz-rendering/) [`gz-sensors`](../gz-sensors/) [`gz-transport`](../gz-transport/) [`gz-utils`](../gz-utils/) [`harfbuzz`](../harfbuzz/) [`icu`](../icu/) [`json-c`](../json-c/) [`jsoncpp`](../jsoncpp/) [`krb5`](../krb5/) [`lame`](../lame/) [`libarchive`](../libarchive/) [`libccd`](../libccd/) [`libdeflate`](../libdeflate/) [`libdrm-headers`](../libdrm-headers/) [`libdvdnav`](../libdvdnav/) [`libdvdread`](../libdvdread/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libjpeg-turbo`](../libjpeg-turbo/) [`libnice`](../libnice/) [`libogg`](../libogg/) [`libopenmpt`](../libopenmpt/) [`libpng`](../libpng/) [`libsndfile`](../libsndfile/) [`libsodium`](../libsodium/) [`libsrtp`](../libsrtp/) [`libtheora`](../libtheora/) [`libtiff`](../libtiff/) [`libunistring`](../libunistring/) [`libuuid`](../libuuid/) [`libvorbis`](../libvorbis/) [`libvpx`](../libvpx/) [`libwebp`](../libwebp/) [`libwebsockets`](../libwebsockets/) [`libx11`](../libx11/) [`libxau`](../libxau/) [`libxcb`](../libxcb/) [`libxdmcp`](../libxdmcp/) [`libxext`](../libxext/) [`libxft`](../libxft/) [`libxkbcommon`](../libxkbcommon/) [`libxml2`](../libxml2/) [`libxrender`](../libxrender/) [`libxslt`](../libxslt/) [`libyaml`](../libyaml/) [`libzip`](../libzip/) [`libzmq`](../libzmq/) [`llvm`](../llvm/) [`lz4`](../lz4/) [`lzo`](../lzo/) [`mariadb-connector-c`](../mariadb-connector-c/) [`mesa`](../mesa/) [`mpg123`](../mpg123/) [`ncurses`](../ncurses/) [`nghttp2`](../nghttp2/) [`nghttp3`](../nghttp3/) [`ngtcp2`](../ngtcp2/) [`octomap`](../octomap/) [`ode`](../ode/) [`ogre-next`](../ogre-next/) [`openh264`](../openh264/) [`openssl`](../openssl/) [`opus`](../opus/) [`orc`](../orc/) [`pango`](../pango/) [`pcre2`](../pcre2/) [`pixman`](../pixman/) [`portaudio`](../portaudio/) [`postgresql`](../postgresql/) [`proj`](../proj/) [`protobuf`](../protobuf/) [`pthread-stubs`](../pthread-stubs/) [`python3`](../python3/) [`qt6`](../qt6/) [`rapidjson`](../rapidjson/) [`readline`](../readline/) [`sdformat`](../sdformat/) [`spdlog`](../spdlog/) [`sqlite`](../sqlite/) [`srt`](../srt/) [`svt-av1`](../svt-av1/) [`tinyxml2`](../tinyxml2/) [`urdfdom`](../urdfdom/) [`urdfdom_headers`](../urdfdom_headers/) [`usrsctp`](../usrsctp/) [`wayland`](../wayland/) [`wayland-protocols`](../wayland-protocols/) [`x264`](../x264/) [`x265`](../x265/) [`xcb-proto`](../xcb-proto/) [`xorgproto`](../xorgproto/) [`xtrans`](../xtrans/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b gz-sim10_10.7.0 --recurse-submodules --shallow-submodules \
    https://github.com/gazebosim/gz-sim.git src/gz-sim
```

### 3. Apply the QNX patches

4 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/gz-sim < ports/gz-sim/patches/0001-qnx-no-stdcxxfs.patch
patch -p1 -d src/gz-sim < ports/gz-sim/patches/0002-msgs-host-generators.patch
patch -p1 -d src/gz-sim < ports/gz-sim/patches/0003-qnx-gui-no-xcb.patch
patch -p1 -d src/gz-sim < ports/gz-sim/patches/0004-qnx-backward-gnu-source.patch
```

**[`0001-qnx-no-stdcxxfs.patch`](patches/0001-qnx-no-stdcxxfs.patch)** — Do not link libstdc++fs on QNX (libc++ has std::filesystem built in).

> gz-sim links libstdc++fs on every Unix but macOS, the separate library
> older GNU libstdc++ releases kept std::filesystem in. QNX's C++ library is
> LLVM libc++, which has std::filesystem in libc++ itself and has no
> libstdc++fs, so -lstdc++fs cannot be resolved there. Skip it on QNX, as
> the qnx-ports fork of gz-sim does.

Touches: `src/CMakeLists.txt` · Upstream status: QNX-specific

**[`0002-msgs-host-generators.patch`](patches/0002-msgs-host-generators.patch)** — Pass gz-msgs' protoc and Python settings to the private message generator.

> gz-sim generates its private messages by calling gz-msgs'
> gz_msgs_generate_messages_impl() directly, without PROTOC_EXEC and
> PYTHON_INTERPRETER, so the generator always takes the defaults: the
> protobuf::protoc target and Python3::Interpreter. When cross-compiling,
> protobuf::protoc is the target system's protoc (from the staged protobuf
> package), which cannot run on the build machine. gz-msgs provides
> gz-msgs_PROTOC_EXECUTABLE and gz-msgs_PYTHON_INTERPRETER for exactly this
> case (gz-msgs' CMakeLists.txt: "the same variables can be passed when
> configuring the downstream projects"), and its own gz_msgs_generate_messages()
> passes them on; do the same here. Without a cross build the variables hold
> the same defaults, so nothing changes.

Touches: `src/CMakeLists.txt` · Upstream status: Pending (cross-compiling fix, not QNX-specific)

**[`0003-qnx-gui-no-xcb.patch`](patches/0003-qnx-gui-no-xcb.patch)** — GUI: do not force the X11 (xcb) Qt platform on QNX.

> On Linux, gz-sim's GUI switches Qt to the X11 (xcb) platform plugin when it
> sees a Wayland session (XDG_SESSION_TYPE=wayland or WAYLAND_DISPLAY set),
> because its OGRE rendering expects GLX. QNX has no X server and no xcb
> plugin: with WAYLAND_DISPLAY set (Weston, Qt's wayland plugin) the GUI would
> ask for a platform that does not exist and stop. Keep whatever platform Qt
> chose (or QT_QPA_PLATFORM says) on QNX, as the qnx-ports fork does.

Touches: `src/gui/Gui.cc` · Upstream status: QNX-specific

**[`0004-qnx-backward-gnu-source.patch`](patches/0004-qnx-backward-gnu-source.patch)** — On QNX, build the vendored backward-cpp with _GNU_SOURCE (QNX's unwind.h).

> gz-sim builds its vendored backward-cpp (the backward and backward_object
> targets; gz-sim's tests link backward_object) with BACKWARD_HAS_UNWIND=1,
> the compiler's unwind API, which BackwardConfig.cmake chooses by default.
> backward.hpp then includes <unwind.h> and calls _Unwind_Backtrace. QNX's
> <unwind.h> declares _Unwind_Backtrace (and its callback type) only when
> _GNU_SOURCE is defined, which nothing defines here, so both targets stop
> with "'_Unwind_Backtrace' was not declared in this scope". Define
> _GNU_SOURCE for those two targets on QNX. The rest of gz-sim is unchanged.

Touches: `CMakeLists.txt` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/gz-sim; B=build/$QNX_ARCH/gz-sim; mkdir -p $B
```

```bash
do_install() {
  DESTDIR="$STAGE" cmake --install "$B"
  local e="$STAGE$PREFIX/lib/gz-sim-10/plugins" f
  for f in "$e"/libgz-sim-*.so*; do
    [ -e "$STAGE$PREFIX/lib/$(basename "$f")" ] || continue
    rm -f "$f"; ln -s "../../$(basename "$(readlink -f "$STAGE$PREFIX/lib/$(basename "$f")")")" "$f"
  done
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- gz-sim: the Gazebo simulator -- the entity-component-system server with its systems (physics, sensors, user commands, scene broadcaster, controllers, thrusters, buoyancy, ...), the GUI client plugins, levels, distributed simulation and logging, the websocket server (libwebsockets) and the gz-sim command-line entry point (libexec gz-sim-main).
- gz-sim generates its private messages (gz.sim.private_msgs) with gz-msgs' generator, so protoc, gz-msgs' protoc plugin and python3 must run on the build machine: the gz-msgs recipe's host builds (in $BUILD_DIR/host/gz-msgs, made when gz-msgs is built) and the build machine's python3, passed to the generator by patch 0002. No Python bindings (pybind11).
- STACK_DETAILS_AUTO_DETECT=OFF: the vendored backward-cpp (crash stack traces of the gz-sim programs) otherwise links whatever debug-info reader it finds in the staging tree -- binutils' static libbfd.a (GPL-3.0, into Apache-2.0 programs; it also wants libiberty, which is not installed). Without a reader nothing decodes debug info: a trace shows addresses. Upstream installs every system plugin twice, in lib/ (to link against) and in lib/gz-sim-10/plugins/ (where the server looks for systems): two identical copies of one soname. Keep the lib/ copy and make the plugins/ entries symbolic links to it, so one file exists (as for gz-physics). Every link names the library file itself (libgz-sim-<name>-system.so.10.7.0), never lib/'s unversioned name: that one is the link-time name, which the -dev package carries, and the server opens the unversioned name in plugins/ -- with only the runtime package installed the link would lead nowhere ("Failed to load system plugin ...: Could not find shared library").

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH gz-sim`.

### 5. What it installs

1374 files under `/usr/local`: 237 shared-library entries, 324 headers.

```
/usr/local/lib/libgz-sim-ackermann-steering-system.so
/usr/local/lib/libgz-sim-ackermann-steering-system.so.10
/usr/local/lib/libgz-sim-ackermann-steering-system.so.10.7.0
/usr/local/lib/libgz-sim-acoustic-comms-system.so
/usr/local/lib/libgz-sim-acoustic-comms-system.so.10
/usr/local/lib/libgz-sim-acoustic-comms-system.so.10.7.0
/usr/local/lib/libgz-sim-advanced-lift-drag-system.so
/usr/local/lib/libgz-sim-advanced-lift-drag-system.so.10
/usr/local/lib/libgz-sim-advanced-lift-drag-system.so.10.7.0
/usr/local/lib/libgz-sim-air-pressure-system.so
/usr/local/lib/libgz-sim-air-pressure-system.so.10
/usr/local/lib/libgz-sim-air-pressure-system.so.10.7.0
/usr/local/lib/libgz-sim-air-speed-system.so
/usr/local/lib/libgz-sim-air-speed-system.so.10
/usr/local/lib/libgz-sim-air-speed-system.so.10.7.0
/usr/local/lib/libgz-sim-altimeter-system.so
...
```

The complete list is `stage/<arch>/.manifest/gz-sim` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa gz-sim
ls dists/8.0/*/ | grep '^gz-sim-'
```

This writes `gz-sim-<ver>-r0.tar.gz` (run time) and `gz-sim-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add gz-sim
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/gz-sim-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/gz-sim-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_gz_sim`](../../tests/src/) links gz-sim the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-gz-sim`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-g`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-gz-sim
/usr/local/bin/qnx-port-tests/test_gz_sim
```

```
== gz-sim ==
  ok   ...
PASS gz-sim
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_gz_sim` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_gz_sim`](../../tests/src/) -- a program linked against gz-sim the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`.

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gz-sim 10.7.0-r0 | ❌ FAIL | 2026-12-15 | [log](../../tests/logs/8.0.6/aarch64le/gz-sim-10.7.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gz-sim 10.7.0-r1 | ✅ PASS | 2026-12-15 | [log](../../tests/logs/8.0.6/aarch64le/gz-sim-10.7.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gz-sim 10.7.0-r2 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/aarch64le/gz-sim-10.7.0-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gz-sim 10.7.0-r3 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/gz-sim-10.7.0-r3.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gz-sim 10.7.0-r4 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/aarch64le/gz-sim-10.7.0-r4.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gz-sim 10.7.0-r5 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/aarch64le/gz-sim-10.7.0-r5.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gz-sim 10.7.0-r0 | ❌ FAIL | 2026-12-15 | [log](../../tests/logs/8.0.6/x86_64/gz-sim-10.7.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gz-sim 10.7.0-r1 | ✅ PASS | 2026-12-15 | [log](../../tests/logs/8.0.6/x86_64/gz-sim-10.7.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gz-sim 10.7.0-r2 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/x86_64/gz-sim-10.7.0-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gz-sim 10.7.0-r3 | ✅ PASS | 2026-12-23 | [log](../../tests/logs/8.0.6/x86_64/gz-sim-10.7.0-r3.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gz-sim 10.7.0-r4 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/x86_64/gz-sim-10.7.0-r4.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gz-sim 10.7.0-r5 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/x86_64/gz-sim-10.7.0-r5.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **10.7.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add gz-sim=<version>`), sources in `ported/gz-sim/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates gz-sim`; port one with `scripts/port-update gz-sim`.

<details><summary>recipe.sh</summary>

```bash
# gz-sim: the Gazebo simulator -- the entity-component-system server with its
# systems (physics, sensors, user commands, scene broadcaster, controllers,
# thrusters, buoyancy, ...), the GUI client plugins, levels, distributed
# simulation and logging, the websocket server (libwebsockets) and the
# gz-sim command-line entry point (libexec gz-sim-main).
VERSION=10.7.0; GIT=https://github.com/gazebosim/gz-sim.git; REF=gz-sim10_10.7.0
DEPS="gz-cmake gz-utils gz-math gz-common gz-plugin gz-msgs gz-transport sdformat gz-fuel-tools gz-physics gz-rendering gz-sensors gz-gui protobuf tinyxml2 qt6 libwebsockets"
# gz-sim generates its private messages (gz.sim.private_msgs) with gz-msgs'
# generator, so protoc, gz-msgs' protoc plugin and python3 must run on the
# build machine: the gz-msgs recipe's host builds (in $BUILD_DIR/host/gz-msgs,
# made when gz-msgs is built) and the build machine's python3, passed to the
# generator by patch 0002. No Python bindings (pybind11).
CMAKE_ARGS_EXTRA=( -DBUILD_DOCS=OFF -DSKIP_PYBIND11=ON -DPython3_EXECUTABLE=/usr/bin/python3
                   -Dgz-msgs_PROTO_GENERATOR_PLUGIN="$BUILD_DIR/host/gz-msgs/gz-msgs_protoc_plugin"
                   -Dgz-msgs_PROTOC_EXECUTABLE="$BUILD_DIR/host/gz-msgs/protoc"
                   -Dgz-msgs_PYTHON_INTERPRETER=/usr/bin/python3
                   -DSTACK_DETAILS_AUTO_DETECT=OFF )
# STACK_DETAILS_AUTO_DETECT=OFF: the vendored backward-cpp (crash stack
# traces of the gz-sim programs) otherwise links whatever debug-info reader
# it finds in the staging tree -- binutils' static libbfd.a (GPL-3.0, into
# Apache-2.0 programs; it also wants libiberty, which is not installed).
# Without a reader nothing decodes debug info: a trace shows addresses.
# Upstream installs every system plugin twice, in lib/ (to link against) and
# in lib/gz-sim-10/plugins/ (where the server looks for systems): two
# identical copies of one soname. Keep the lib/ copy and make the plugins/
# entries symbolic links to it, so one file exists (as for gz-physics).
# Every link names the library file itself (libgz-sim-<name>-system.so.10.7.0),
# never lib/'s unversioned name: that one is the link-time name, which the
# -dev package carries, and the server opens the unversioned name in
# plugins/ -- with only the runtime package installed the link would lead
# nowhere ("Failed to load system plugin ...: Could not find shared library").
do_install() {
  DESTDIR="$STAGE" cmake --install "$B"
  local e="$STAGE$PREFIX/lib/gz-sim-10/plugins" f
  for f in "$e"/libgz-sim-*.so*; do
    [ -e "$STAGE$PREFIX/lib/$(basename "$f")" ] || continue
    rm -f "$f"; ln -s "../../$(basename "$(readlink -f "$STAGE$PREFIX/lib/$(basename "$f")")")" "$f"
  done
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
