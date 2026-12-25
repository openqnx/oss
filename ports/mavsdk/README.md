# mavsdk 4.7.0

> C++ library for MAVLink systems: drones, cameras, ground stations (MAVSDK)

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/mavlink/MAVSDK.git (tag `v4.7.0`) |
| Build system | CMake |
| QNX patches | 4 |
| Build dependencies | [`asio`](../asio/) [`mavlink`](../mavlink/) [`tinyxml2`](../tinyxml2/) [`nlohmann_json`](../nlohmann_json/) [`fmt`](../fmt/) [`curl`](../curl/) [`xz`](../xz/) [`picosha2`](../picosha2/) [`libmavlike`](../libmavlike/) [`libevents`](../libevents/) |
| Run-time dependencies | [`curl`](../curl/) [`fmt`](../fmt/) [`tinyxml2`](../tinyxml2/) [`xz`](../xz/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_mavsdk`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `mavsdk` (programs, shared libraries, run-time data) and `mavsdk-dev` (headers, pkg-config/CMake files, static libraries; needs `mavsdk`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`mavsdk`](https://openqnx.github.io/oss/package/x86_64/mavsdk.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/mavsdk.html)) · [`mavsdk-dev`](https://openqnx.github.io/oss/package/x86_64/mavsdk-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/mavsdk-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add mavsdk` (dependencies come along); one version: `apk add mavsdk=<version>` | `apk del mavsdk` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install mavsdk` (dependencies first) | `oss-get remove mavsdk` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`mavsdk-dev` the same way, by its own name (`apk add mavsdk-dev`, `oss-get install mavsdk-dev`, by hand with its own file and list `mavsdk-dev.list`); remove it before `mavsdk`, which it needs.

```sh
# on the QNX target, as root
apk add mavsdk mavsdk-dev
apk add qnx-test-mavsdk && /usr/local/bin/qnx-port-tests/test_mavsdk    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del mavsdk mavsdk-dev qnx-test-mavsdk
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/mavsdk.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/mavsdk.list
rm var/lib/manual/mavsdk.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild mavsdk` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (22 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild asio mavlink tinyxml2 nlohmann_json fmt curl xz picosha2 libmavlike libevents
```

<details><summary>Full build chain (22)</summary>

[`asio`](../asio/) [`brotli`](../brotli/) [`c-ares`](../c-ares/) [`curl`](../curl/) [`fmt`](../fmt/) [`gettext`](../gettext/) [`libevents`](../libevents/) [`libiconv`](../libiconv/) [`libmavlike`](../libmavlike/) [`libunistring`](../libunistring/) [`mavlink`](../mavlink/) [`ncurses`](../ncurses/) [`nghttp2`](../nghttp2/) [`nghttp3`](../nghttp3/) [`ngtcp2`](../ngtcp2/) [`nlohmann_json`](../nlohmann_json/) [`openssl`](../openssl/) [`picosha2`](../picosha2/) [`tinyxml2`](../tinyxml2/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b v4.7.0 --recurse-submodules --shallow-submodules \
    https://github.com/mavlink/MAVSDK.git src/mavsdk
```

The project lives in the `cpp/` subdirectory of the repository.

### 3. Apply the QNX patches

4 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/mavsdk < ports/mavsdk/patches/0001-qnx-serial-termios.patch
patch -p1 -d src/mavsdk < ports/mavsdk/patches/0002-qnx-no-stdcxxfs.patch
patch -p1 -d src/mavsdk < ports/mavsdk/patches/0003-find-installed-mavlink-headers.patch
patch -p1 -d src/mavsdk < ports/mavsdk/patches/0004-camera-server-newer-mavlink-fields.patch
```

**[`0001-qnx-serial-termios.patch`](patches/0001-qnx-serial-termios.patch)** — Set up the serial port with what QNX's <termios.h> provides.

> MAVSDK defines LINUX on every Unix that is not macOS, QNX included, and
> its Linux serial code does not compile there:
>
> - bzero() is neither declared in QNX 8.0's <string.h>/<strings.h> nor in
>   libc; memset() does the same everywhere.
> - CRTSCTS does not exist. QNX has one c_cflag bit per direction, IHFLOW
>   and OHFLOW; both together are RTS/CTS flow control (standalone Asio's
>   serial_port_base maps flow_control::hardware the same way).
> - define_from_baudrate() names B230400 ... B4000000, and QNX's B
>   constants end at B115200. A QNX speed_t is the rate in bit/s (B115200
>   is 115200), so the requested rate goes to cfsetispeed()/cfsetospeed()
>   as it is, like on macOS, and rates above 115200 stay available.

Touches: `cpp/src/mavsdk/core/serial_connection.cpp`, `cpp/src/mavsdk/core/serial_connection.hpp` · Upstream status: QNX-specific

**[`0002-qnx-no-stdcxxfs.patch`](patches/0002-qnx-no-stdcxxfs.patch)** — Do not link libstdc++fs on QNX.

> The check that decides whether std::filesystem needs the separate
> libstdc++fs archive only knows "GNU >= 9". CMake identifies QNX's
> compiler driver as "QCC", so the check falls through and puts -lstdc++fs
> on the link line. QNX SDP 8.0 has no such library (std::filesystem is
> part of its C++ runtime), so that link cannot succeed.

Touches: `cpp/src/mavsdk/CMakeLists.txt` · Upstream status: QNX-specific

**[`0003-find-installed-mavlink-headers.patch`](patches/0003-find-installed-mavlink-headers.patch)** — Find a MAVLink C library that was installed without CMake files.

> With SUPERBUILD=OFF, find_package(MAVLink) only accepts the
> MAVLinkConfig.cmake that the mavlink repository's own CMake build
> installs. The mavlink component here is the generated c_library_v2
> header tree in <prefix>/include/mavlink, without CMake files. This find
> module tries the config file first and otherwise locates the headers and
> defines the same MAVLink::mavlink target, in the manner of the Findasio
> module next to it. The XML definitions are then given with
> -DMAVLINK_XML_PATH (see the recipe).

Touches: `cpp/cmake/Modules/common/FindMAVLink.cmake` · Upstream status: Inappropriate [packaging of the mavlink component]

**[`0004-camera-server-newer-mavlink-fields.patch`](patches/0004-camera-server-newer-mavlink-fields.patch)** — camera_server: pass the fields newer MAVLink definitions added

> The mavlink port carries a newer c_library_v2 than the one MAVSDK 4.4.0
> pins. Three messages grew one extension field at the end
> (CAMERA_FOV_STATUS.stream_id, VIDEO_STREAM_INFORMATION.vfov,
> VIDEO_STREAM_STATUS.vfov), so the generated pack functions take one more
> argument. Pass 0 ("unknown" / "not specific to a stream") for each.

Touches: `cpp/src/mavsdk/plugins/camera_server/camera_server_impl.cpp` · Upstream status: Inappropriate (needed only with newer MAVLink headers)

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/mavsdk/cpp; B=build/$QNX_ARCH/mavsdk; mkdir -p $B
```

```bash
do_configure() {
  local xml="$SRC_DIR/mavlink/message_definitions"
  [ -f "$xml/ardupilotmega.xml" ] || {
    echo "!! mavsdk reads the MAVLink XML definitions from the source tree of mavlink, which is not there: scripts/qnxbuild -a $QNX_ARCH -f mavlink"
    return 1; }
  cmake -S "$S" -B "$B" -G Ninja -DCMAKE_TOOLCHAIN_FILE="$TOOLCHAIN_DIR/qnx-$QNX_ARCH.cmake" \
    -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$PREFIX" -DCMAKE_POLICY_VERSION_MINIMUM=3.5 \
    -DBUILD_TESTING=OFF -DMAVLINK_XML_PATH="$xml" "${CMAKE_ARGS_EXTRA[@]}"
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- mavsdk: MAVSDK, the C++ library for talking to MAVLink systems -- drones, cameras, gimbals, ground stations. An application creates a mavsdk::Mavsdk, adds a connection (udpin://, udpout://, tcpin://, tcpout://, serial://), and uses plugins (Telemetry, Action, Mission, Param, Camera, Ftp, ...) on the systems it discovers; the *Server plugins implement the vehicle side.
- Everything upstream's SUPERBUILD would download and link statically comes from the components here instead. The versions it would have fetched: asio 1-30-2, tinyxml2 11.0.0, nlohmann_json 3.12.0, fmt 12.1.0, curl 8.16.0 (with OpenSSL 3.6.0), xz 5.4.5, mavlink at 87da370c, and libevents, picosha2 and libmavlike at the commits their recipes pin.
- The C++ library is in cpp/; the repository also holds the language bindings.
- SUPERBUILD=OFF: no downloads, no bundled static OpenSSL/curl/lzma -- find_package() takes each dependency from the staging tree. BUILD_MAVSDK_SERVER=OFF: the gRPC server for the language bindings needs gRPC and protobuf generated code; this is the C++ library only. MAVSDK_VERSION: otherwise taken from `git describe`, which a source archive does not have. CCACHE=OFF: do not wrap the compiler when the build machine has ccache.
- MAVSDK compiles the XML message definitions (minimal, standard, common, ardupilotmega) into the library, for libmavlike to parse at run time. They have to be the definitions the installed MAVLink headers were generated from; the mavlink component installs the headers only, so the XML is read from its source tree (message_definitions/ of the same commit).

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH mavsdk`.

### 5. What it installs

548 files under `/usr/local`: 3 shared-library entries, 540 headers.

```
/usr/local/lib/libmavsdk.so
/usr/local/lib/libmavsdk.so.4
/usr/local/lib/libmavsdk.so.4.7.0
```

The complete list is `stage/<arch>/.manifest/mavsdk` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa mavsdk
ls dists/8.0/*/ | grep '^mavsdk-'
```

This writes `mavsdk-<ver>-r0.tar.gz` (run time) and `mavsdk-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add mavsdk
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/mavsdk-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/mavsdk-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_mavsdk`](../../tests/src/) links mavsdk the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-mavsdk`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-mavsdk
/usr/local/bin/qnx-port-tests/test_mavsdk
```

```
== mavsdk ==
  ok   ...
PASS mavsdk
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_mavsdk` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_mavsdk`](../../tests/src/) -- a program linked against mavsdk the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - library version
   - no systems before a connection
   - unknown connection URL is refused
   - missing serial device is reported
   - ground station listens on udp 127.0.0.1:17641
   - autopilot sends to it
   - autopilot provides an int parameter
   - autopilot provides a float parameter
   - ground station discovers the autopilot from its heartbeats
   - system is connected and has an autopilot
   - system id of the autopilot (the default, 1)
   - one system known
   - read the int parameter over MAVLink
   - read the float parameter
   - a parameter that does not exist is reported
   - write the int parameter
   - the autopilot side has the new value
   - and reads back over MAVLink

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mavsdk 4.4.0-r0 | ✅ PASS | 2026-12-10 | [log](../../tests/logs/8.0.6/aarch64le/mavsdk-4.4.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mavsdk 4.4.0-r1 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/mavsdk-4.4.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mavsdk 4.6.0-r0 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/mavsdk-4.6.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mavsdk 4.7.0-r0 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/aarch64le/mavsdk-4.7.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mavsdk 4.4.0-r0 | ✅ PASS | 2026-12-10 | [log](../../tests/logs/8.0.6/x86_64/mavsdk-4.4.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mavsdk 4.4.0-r1 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/mavsdk-4.4.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mavsdk 4.6.0-r0 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/x86_64/mavsdk-4.6.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mavsdk 4.7.0-r0 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/x86_64/mavsdk-4.7.0-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **4.7.0**. Kept from earlier: `4.4.0` ([recipe and patches](versions/4.4.0/)), `4.6.0` ([recipe and patches](versions/4.6.0/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add mavsdk=<version>`), sources in `ported/mavsdk/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates mavsdk`; port one with `scripts/port-update mavsdk`.

<details><summary>recipe.sh</summary>

```bash
# mavsdk: MAVSDK, the C++ library for talking to MAVLink systems -- drones,
# cameras, gimbals, ground stations. An application creates a mavsdk::Mavsdk,
# adds a connection (udpin://, udpout://, tcpin://, tcpout://, serial://),
# and uses plugins (Telemetry, Action, Mission, Param, Camera, Ftp, ...) on the
# systems it discovers; the *Server plugins implement the vehicle side.
VERSION=4.7.0; GIT=https://github.com/mavlink/MAVSDK.git; REF=v4.7.0
# Everything upstream's SUPERBUILD would download and link statically comes
# from the components here instead. The versions it would have fetched:
# asio 1-30-2, tinyxml2 11.0.0, nlohmann_json 3.12.0, fmt 12.1.0, curl 8.16.0
# (with OpenSSL 3.6.0), xz 5.4.5, mavlink at 87da370c, and libevents, picosha2
# and libmavlike at the commits their recipes pin.
DEPS="asio mavlink tinyxml2 nlohmann_json fmt curl xz picosha2 libmavlike libevents"
BUILDSYS=cmake
# The C++ library is in cpp/; the repository also holds the language bindings.
SUBDIR=cpp
# SUPERBUILD=OFF: no downloads, no bundled static OpenSSL/curl/lzma --
#   find_package() takes each dependency from the staging tree.
# BUILD_MAVSDK_SERVER=OFF: the gRPC server for the language bindings needs
#   gRPC and protobuf generated code; this is the C++ library only.
# MAVSDK_VERSION: otherwise taken from `git describe`, which a source archive
#   does not have.
# CCACHE=OFF: do not wrap the compiler when the build machine has ccache.
CMAKE_ARGS_EXTRA=( -DSUPERBUILD=OFF -DBUILD_MAVSDK_SERVER=OFF -DBUILD_SHARED_LIBS=ON
                   -DMAVSDK_VERSION=v$VERSION -DCCACHE=OFF )
# MAVSDK compiles the XML message definitions (minimal, standard, common,
# ardupilotmega) into the library, for libmavlike to parse at run time. They
# have to be the definitions the installed MAVLink headers were generated
# from; the mavlink component installs the headers only, so the XML is read
# from its source tree (message_definitions/ of the same commit).
do_configure() {
  local xml="$SRC_DIR/mavlink/message_definitions"
  [ -f "$xml/ardupilotmega.xml" ] || {
    echo "!! mavsdk reads the MAVLink XML definitions from the source tree of mavlink, which is not there: scripts/qnxbuild -a $QNX_ARCH -f mavlink"
    return 1; }
  cmake -S "$S" -B "$B" -G Ninja -DCMAKE_TOOLCHAIN_FILE="$TOOLCHAIN_DIR/qnx-$QNX_ARCH.cmake" \
    -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$PREFIX" -DCMAKE_POLICY_VERSION_MINIMUM=3.5 \
    -DBUILD_TESTING=OFF -DMAVLINK_XML_PATH="$xml" "${CMAKE_ARGS_EXTRA[@]}"
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
