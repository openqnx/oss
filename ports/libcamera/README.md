# libcamera 0.8.0+rpt20261104

> Raspberry Pi camera image processing algorithms from libcamera

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/raspberrypi/libcamera.git (tag `v0.8.0+rpt20261104`) |
| Build system | custom (see recipe) |
| QNX patches | 3 |
| Build dependencies | [`libyaml`](../libyaml/) |
| Run-time dependencies | [`libyaml`](../libyaml/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_libcamera`](../../tests/src/) |

## Install and remove on a target

Not published as a package yet: build it as below, then `scripts/qnxpkg` makes `libcamera` and `libcamera-dev`, which install and remove like every other package ([INSTALL.md](../../INSTALL.md), [docs/packages.md](../../docs/packages.md)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild libcamera` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (1 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild libyaml
```

### 2. Get the upstream source

```bash
git clone --depth 1 -b v0.8.0+rpt20261104 --recurse-submodules --shallow-submodules \
    https://github.com/raspberrypi/libcamera.git src/libcamera
```

### 3. Apply the QNX patches

3 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/libcamera < ports/libcamera/patches/0001-qnx-from-qnx-ports.patch
patch -p1 -d src/libcamera < ports/libcamera/patches/0002-qnx-public-header-c-typedef.patch
patch -p1 -d src/libcamera < ports/libcamera/patches/0003-qnx-full-image-luminance.patch
```

**[`0001-qnx-from-qnx-ports.patch`](patches/0001-qnx-from-qnx-ports.patch)** — Port RPi image processing algorithms to QNX

> Imported from qnx-ports/libcamera (v0.5.1+rpt20250722...qnx-v0.5.1_rpt20250722);
> original authorship kept. The four commits there ("Port RPi image processing
> algorithms to QNX", "Port RPi auto whitebalance algorithm to QNX", "Fix
> statistics ptr being used after delete", "Remove qnx folder") are one patch
> here, rebased onto v0.8.0+rpt20261104.
>
> Why: libcamera's own IPA modules need its V4L2/media controller device layer,
> which QNX does not have. src/ipa/rpi/qnx/ is an entry point with a small C API
> that runs the algorithms on statistics the caller supplies, logs to slog2
> instead of libcamera's logger, and uses allocators that report failure without
> the throwing operator new.
>
> Changes made by the rebase:
> - YamlObject became ValueNode and getList<T>() became get<std::vector<T>>():
>   value_node.h defines ValueVector, the vector type get() returns, so that it
>   has the QNX allocator there.
> - The Bayesian AWB moved out of awb.cpp into awb_bayes.cpp: its vectors and the
>   statistics pointer handling moved with it.
> - libcamera::Span is gone: the entry point uses std::span (C++20).
> - log.h includes its QNX headers before opening namespace libcamera, not inside.

Touches: `include/libcamera/base/log.h`, `include/libcamera/internal/value_node.h`, `include/linux/bcm2835-isp.h`, `src/ipa/libipa/pwl.cpp`, `src/ipa/libipa/pwl.h`, `src/ipa/rpi/cam_helper/cam_helper.cpp` … · Upstream status: QNX-specific (carried in the qnx-ports fork)

**[`0002-qnx-public-header-c-typedef.patch`](patches/0002-qnx-public-header-c-typedef.patch)** — Make rpi_camera_ipa.h usable from C.

> The header declares an extern "C" API but names the handle type as plain
> RpiIpaHandle_t after only "struct RpiIpaHandle_t;", which is valid C++ but
> an unknown type name in C. Typedef it.

Touches: `src/ipa/rpi/qnx/public/include/rpi_camera_ipa.h` · Upstream status: QNX-specific (the qnx-ports public header)

**[`0003-qnx-full-image-luminance.patch`](patches/0003-qnx-full-image-luminance.patch)** — Give the lux algorithm the full image luminance it now expects.

> Between v0.5.1 and v0.8.0 the lux algorithm stopped reading the Y histogram:
> it divides the sum by the pixel count of the first floating AGC region, which
> libcamera's own IPA modules (vc4.cpp, pisp.cpp) fill with the luminance of the
> full image. The QNX entry point did not, so with any tuning file that has
> "rpi.lux" the lux estimate was 0/0: exposure ran to its maximum and, on the
> Pi 5, the Bayesian AWB returned wrong gains. Fill the region on the Pi 4 the
> way vc4.cpp does. On the Pi 5 the camera driver, not this library, programs
> the front end's floating regions, so use the histogram mean, the value the lux
> algorithm itself used before.
>
> Also copy all the Pi 5 floating regions: the loop was bounded by numRegions(),
> which is 0 there (upstream fixed the same loop in pisp.cpp).

Touches: `src/ipa/rpi/qnx/rpi_camera_ipa.cpp` · Upstream status: QNX-specific (the qnx-ports entry point)

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/libcamera; B=build/$QNX_ARCH/libcamera; mkdir -p $B
```

```bash
do_configure() {
  cmake -S "$RECIPE_DIR/libcamera/files" -B "$B" -G Ninja -DCMAKE_TOOLCHAIN_FILE="$TOOLCHAIN_DIR/qnx-$QNX_ARCH.cmake" \
    -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$PREFIX" -DCMAKE_POLICY_VERSION_MINIMUM=3.5 \
    -DCMAKE_POSITION_INDEPENDENT_CODE=ON -DPROJECT_ROOT="$S"
}
```

```bash
do_build() { cmake --build "$B" -j"$(nproc)"; }
```

```bash
do_install() { DESTDIR="$STAGE" cmake --install "$B"; }
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- libcamera's Raspberry Pi image processing algorithms (auto white balance, auto exposure) for the Camera Module 3 on QNX -- the part qnx-ports ports, built as librpi_camera_ipa with qnx-ports' own CMakeLists (files/), not libcamera's Meson build (whose device layer is V4L2/Linux). patches/: the QNX changes from qnx-ports/libcamera. Raspberry Pi 4/5 only: aarch64le. Installs lib/librpi_camera_ipa.so and its C API header include/rpi_camera_ipa.h. Run time: libyaml (the tuning-file parser) and the SDP's libslog2, both recorded as NEEDED; rpiIpaStart() fails unless slogger2 is running.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH libcamera`.

### 5. What it installs

4 files under `/usr/local`: 3 shared-library entries, 1 headers.

```
/usr/local/lib/librpi_camera_ipa.so
/usr/local/lib/librpi_camera_ipa.so.0.8.0
/usr/local/lib/librpi_camera_ipa.so.1
```

The complete list is `stage/<arch>/.manifest/libcamera` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa libcamera
ls dists/8.0/*/ | grep '^libcamera-'
```

This writes `libcamera-<ver>-r0.tar.gz` (run time) and `libcamera-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add libcamera
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/libcamera-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/libcamera-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_libcamera`](../../tests/src/) links libcamera the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-libcamera`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-l`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-libcamera
/usr/local/bin/qnx-port-tests/test_libcamera
```

```
== libcamera ==
  ok   ...
PASS libcamera
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_libcamera` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_libcamera`](../../tests/src/) -- a program linked against libcamera the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - tuning file written
   - missing tuning file rejected
   - unknown sensor rejected
   - IPA started: Pi 4, imx708, 1920x1080
   - rpiIpaProcessData succeeds
   - grey-world AWB: red gain ~2.0
   - grey-world AWB: blue gain ~1.5
   - green gain ~1.0
   - AGC: exposure lines > 0, gain code within imx708's 112..960
   - NULL statistics rejected
   - IPA runs with rpi.lux in the tuning
   - AGC target follows the lux estimate

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | libcamera 0.5.1_p20250722-r0 | ✅ PASS | 2026-10-31 | [log](../../tests/logs/aarch64le/libcamera-0.5.1_p20250722-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | libcamera 0.5.1_p20250722-r1 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/libcamera-0.5.1_p20250722-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libcamera 0.5.1_p20250722-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/aarch64le/libcamera-0.5.1_p20250722-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libcamera 0.5.1_p20250722-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/aarch64le/libcamera-0.5.1_p20250722-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libcamera 0.8.0_p20261104-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/libcamera-0.8.0_p20261104-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libcamera 0.8.0_p20261104-r1 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/libcamera-0.8.0_p20261104-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **0.8.0+rpt20261104**. Kept from earlier: `0.5.1+rpt20250722` ([recipe and patches](versions/0.5.1+rpt20250722/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add libcamera=<version>`), sources in `ported/libcamera/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates libcamera`; port one with `scripts/port-update libcamera`.

<details><summary>recipe.sh</summary>

```bash
VERSION=0.8.0+rpt20261104; GIT=https://github.com/raspberrypi/libcamera.git; REF=v0.8.0+rpt20261104
# libcamera's Raspberry Pi image processing algorithms (auto white balance,
# auto exposure) for the Camera Module 3 on QNX -- the part qnx-ports ports,
# built as librpi_camera_ipa with qnx-ports' own CMakeLists (files/), not
# libcamera's Meson build (whose device layer is V4L2/Linux). patches/: the
# QNX changes from qnx-ports/libcamera. Raspberry Pi 4/5 only: aarch64le.
# Installs lib/librpi_camera_ipa.so and its C API header include/rpi_camera_ipa.h.
# Run time: libyaml (the tuning-file parser) and the SDP's libslog2, both
# recorded as NEEDED; rpiIpaStart() fails unless slogger2 is running.
ARCHES_SUPPORTED="aarch64le"
DEPS="libyaml"
BUILDSYS=custom
do_configure() {
  cmake -S "$RECIPE_DIR/libcamera/files" -B "$B" -G Ninja -DCMAKE_TOOLCHAIN_FILE="$TOOLCHAIN_DIR/qnx-$QNX_ARCH.cmake" \
    -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$PREFIX" -DCMAKE_POLICY_VERSION_MINIMUM=3.5 \
    -DCMAKE_POSITION_INDEPENDENT_CODE=ON -DPROJECT_ROOT="$S"
}
do_build() { cmake --build "$B" -j"$(nproc)"; }
do_install() { DESTDIR="$STAGE" cmake --install "$B"; }
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
