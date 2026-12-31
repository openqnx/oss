# librealsense 2.59.2

> Library and tools for RealSense depth cameras

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/realsenseai/librealsense.git (tag `v2.59.2`) |
| Build system | CMake |
| QNX patches | 1 |
| Build dependencies | [`libusb`](../libusb/) [`nlohmann_json`](../nlohmann_json/) [`sqlite`](../sqlite/) [`libdeflate`](../libdeflate/) [`yaml-cpp`](../yaml-cpp/) |
| Run-time dependencies | [`libdeflate`](../libdeflate/) [`libusb`](../libusb/) [`sqlite`](../sqlite/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_librealsense`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `librealsense` (programs, shared libraries, run-time data) and `librealsense-dev` (headers, pkg-config/CMake files, static libraries; needs `librealsense`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`librealsense`](https://openqnx.github.io/oss/package/x86_64/librealsense.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/librealsense.html)) · [`librealsense-dev`](https://openqnx.github.io/oss/package/x86_64/librealsense-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/librealsense-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add librealsense` (dependencies come along); one version: `apk add librealsense=<version>` | `apk del librealsense` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install librealsense` (dependencies first) | `oss-get remove librealsense` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`librealsense-dev` the same way, by its own name (`apk add librealsense-dev`, `oss-get install librealsense-dev`, by hand with its own file and list `librealsense-dev.list`); remove it before `librealsense`, which it needs.

```sh
# on the QNX target, as root
apk add librealsense librealsense-dev
apk add qnx-test-librealsense && /usr/local/bin/qnx-port-tests/test_librealsense    # its on-target test, from tests-8.0.6-<arch>-l
apk del librealsense librealsense-dev qnx-test-librealsense
```

By hand (B-2), from the release `packages-8.0.6-<arch>-l`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-l/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/librealsense.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/librealsense.list
rm var/lib/manual/librealsense.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild librealsense` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (6 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild libusb nlohmann_json sqlite libdeflate yaml-cpp
```

<details><summary>Full build chain (6)</summary>

[`libdeflate`](../libdeflate/) [`libusb`](../libusb/) [`nlohmann_json`](../nlohmann_json/) [`sqlite`](../sqlite/) [`yaml-cpp`](../yaml-cpp/) [`zlib`](../zlib/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b v2.59.2 --recurse-submodules --shallow-submodules \
    https://github.com/realsenseai/librealsense.git src/librealsense
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/librealsense < ports/librealsense/patches/0001-qnx.patch
```

**[`0001-qnx.patch`](patches/0001-qnx.patch)** — QNX support

> Build:
> - take SQLite, yaml-cpp and libusb from the target, and Fast-CDR from the source
>   tree, instead of downloading them while configuring; no connection test
>   against the vendor's server either. The libraries are linked by name because
>   the targets are exported into the installed CMake package.
> - use the libusb backend (RSUSB): QNX has no V4L2, udev or uvcvideo.
> - the processor comes from CMake; qcc has no -dumpmachine.
> - realsense2.pc had no name and a Debian library directory.
> Code:
> - network_adapter_watcher needs netlink and eventfd: no notifications, as on
>   macOS and Android (used for cameras behind DDS, which is off).
> - executable name from /proc/self/exefile; special folders as on Linux; the
>   operating system's name.
> - QNX has no SA_RESTART.
> - libusb handle: LIBUSB_ERROR_NOT_SUPPORTED from
>   libusb_set_auto_detach_kernel_driver() is not an error. libusb's QNX backend
>   cannot detach drivers; without this no camera could be opened.
> - the installed libdeflate instead of a copy downloaded while configuring,
>   whose functions librealsense2.so exported.
> Ideas taken from the qnx-ports fork (github.com/qnx-ports/librealsense, branch
> qnx-v2.58.1, commit 9a70f02): system SQLite, no adapter watcher, no SA_RESTART.

Touches: `CMake/connectivity_check.cmake`, `CMake/external_fastcdr.cmake`, `CMake/external_sqlite3.cmake`, `CMake/external_yaml_cpp.cmake`, `CMake/install_config.cmake`, `CMake/libusb_config.cmake` … · Upstream status: Pending

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/librealsense -B build/$QNX_ARCH/librealsense -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DBUILD_SHARED_LIBS=ON \
      -DFORCE_RSUSB_BACKEND=ON \
      -DBUILD_TOOLS=ON \
      -DBUILD_EXAMPLES=OFF \
      -DBUILD_GRAPHICAL_EXAMPLES=OFF \
      -DBUILD_GLSL_EXTENSIONS=OFF \
      -DBUILD_UNIT_TESTS=OFF \
      -DBUILD_WITH_DDS=OFF \
      -DBUILD_ROSBAG2=ON \
      -DBUILD_RS2_ALL=OFF \
      -DENABLE_STATS=OFF \
      -DCHECK_FOR_UPDATES=OFF \
      -DENABLE_AI_ASSISTANT=OFF \
      -DUSE_EXTERNAL_NLOHMANN_JSON=ON \
      -DUSE_EXTERNAL_LZ4=OFF \
      -DENABLE_CCACHE=OFF
cmake --build build/$QNX_ARCH/librealsense -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/librealsense
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- librealsense: depth, colour and infrared streams from RealSense cameras over USB, recordings (.bag and .db3) and the post-processing filters; the rs-* command line tools. Cameras go through libusb (RSUSB backend); depth cameras send their streams over bulk endpoints, which libusb's QNX backend has. Not there: isochronous transfers, a reset of the USB device, and hotplug from libusb -- the library polls the device list for new cameras. Off: the viewer and OpenGL examples, Python bindings, DDS (network cameras). Off, network use at run time: ENABLE_STATS (upstream's default collects usage statistics and lets the viewer upload them), CHECK_FOR_UPDATES (asks the vendor's server for new versions), ENABLE_AI_ASSISTANT.
- yaml-cpp: a header is asked for; nothing links it.
- Fast-CDR 1.x for .db3 recordings, compiled in with its symbols hidden: the tree's fastcdr is version 2, which has another interface.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH librealsense`.

### 5. What it installs

60 files under `/usr/local`: 3 shared-library entries, 7 programs, 42 headers.

```
/usr/local/lib/librealsense2.so
/usr/local/lib/librealsense2.so.2.59
/usr/local/lib/librealsense2.so.2.59.2
/usr/local/bin/rs-convert
/usr/local/bin/rs-embed
/usr/local/bin/rs-enumerate-devices
/usr/local/bin/rs-fw-logger
/usr/local/bin/rs-fw-update
/usr/local/bin/rs-record
/usr/local/bin/rs-terminal
```

The complete list is `stage/<arch>/.manifest/librealsense` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa librealsense
ls dists/8.0/*/ | grep '^librealsense-'
```

This writes `librealsense-<ver>-r0.tar.gz` (run time) and `librealsense-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add librealsense
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/librealsense-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/librealsense-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_librealsense`](../../tests/src/) links librealsense the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-librealsense`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-l`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-librealsense
/usr/local/bin/qnx-port-tests/test_librealsense
```

```
== librealsense ==
  ok   ...
PASS librealsense
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_librealsense` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_librealsense`](../../tests/src/) -- a program linked against librealsense the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - frame delivered from the software sensor
   - distance at x 20: 1.200 m
   - decimation: half the size
   - colorizer: RGB image
   - YUY2 white (235, 128, 128) becomes RGB white
   - colour frame
   - no unexpected error

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | librealsense 2.59.2-r1 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/librealsense-2.59.2-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | librealsense 2.59.2-r1 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/librealsense-2.59.2-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **2.59.2**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add librealsense=<version>`), sources in `ported/librealsense/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates librealsense`; port one with `scripts/port-update librealsense`.

<details><summary>recipe.sh</summary>

```bash
# librealsense: depth, colour and infrared streams from RealSense cameras over
# USB, recordings (.bag and .db3) and the post-processing filters; the rs-*
# command line tools. Cameras go through libusb (RSUSB backend); depth cameras
# send their streams over bulk endpoints, which libusb's QNX backend has.
# Not there: isochronous transfers, a reset of the USB device, and hotplug from
# libusb -- the library polls the device list for new cameras.
# Off: the viewer and OpenGL examples, Python bindings, DDS (network cameras).
# Off, network use at run time: ENABLE_STATS (upstream's default collects usage
# statistics and lets the viewer upload them), CHECK_FOR_UPDATES (asks the
# vendor's server for new versions), ENABLE_AI_ASSISTANT.
VERSION=2.59.2; GIT=https://github.com/realsenseai/librealsense.git; REF=v2.59.2
DEPS="libusb nlohmann_json sqlite libdeflate yaml-cpp"
# yaml-cpp: a header is asked for; nothing links it.
RUNTIME_DEPS="libusb sqlite libdeflate"
BUILDSYS=cmake
# Fast-CDR 1.x for .db3 recordings, compiled in with its symbols hidden: the
# tree's fastcdr is version 2, which has another interface.
FASTCDR_GIT=https://github.com/eProsima/Fast-CDR.git; FASTCDR_REF=v1.0.25
do_patch() {
  git clone -q --depth 1 --branch "$FASTCDR_REF" "$FASTCDR_GIT" "$SRCROOT/third-party/fastcdr"
}
CMAKE_ARGS_EXTRA=( -DBUILD_SHARED_LIBS=ON -DFORCE_RSUSB_BACKEND=ON -DBUILD_TOOLS=ON
                   -DBUILD_EXAMPLES=OFF -DBUILD_GRAPHICAL_EXAMPLES=OFF -DBUILD_GLSL_EXTENSIONS=OFF
                   -DBUILD_UNIT_TESTS=OFF -DBUILD_WITH_DDS=OFF -DBUILD_ROSBAG2=ON -DBUILD_RS2_ALL=OFF
                   -DENABLE_STATS=OFF -DCHECK_FOR_UPDATES=OFF -DENABLE_AI_ASSISTANT=OFF
                   -DUSE_EXTERNAL_NLOHMANN_JSON=ON -DUSE_EXTERNAL_LZ4=OFF -DENABLE_CCACHE=OFF )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
