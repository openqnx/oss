# hailo8-pcie-driver 4.14.0-git-20261210

> QNX's PCIe driver for the Hailo-8 AI accelerator (/dev/hailo for HailoRT 4.14); recipe only, no package is published

**⚪ Not classified** — Not built in this tree.

| | |
|---|---|
| Upstream | https://github.com/qnx/hailo8-qnx-pcie-driver.git |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |

## Install and remove on a target

No package of this component is published, only this recipe: build it with your own QNX SDP as below and copy the program to the target.

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild hailo8-pcie-driver` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

No other component has to be built first.

### 2. Get the upstream source

```bash
git clone --depth 1 --recurse-submodules --shallow-submodules \
    https://github.com/qnx/hailo8-qnx-pcie-driver.git src/hailo8-pcie-driver
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/hailo8-pcie-driver; B=build/$QNX_ARCH/hailo8-pcie-driver; mkdir -p $B
```

```bash
do_configure() { :; }
```

```bash
do_build() {
  local CC="$QNX_HOST/usr/bin/qcc -V$QCC_TARGET" f o objs=""
  for f in $HAILO_SRCS; do
    o="$B/$(basename "${f%.c}").o"
    $CC -O2 -fno-strict-aliasing $QNX_PREFIX_MAP_FLAGS -I"$S/src" -c "$S/src/$f" -o "$o" || return 1
    objs="$objs $o"
  done
  $CC -o "$B/hailo8-qnx-pcie-driver" $objs -lpci -lsmmu -lslog2 || return 1
}
```

```bash
do_install() {
  install -Dm755 "$B/hailo8-qnx-pcie-driver" "$STAGE$PREFIX/bin/hailo8-qnx-pcie-driver"
  install -Dm644 "$S/LICENSE" "$STAGE$PREFIX/share/licenses/hailo8-pcie-driver/LICENSE"
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- hailo8-pcie-driver: QNX's PCIe driver for the Hailo-8 AI accelerator (github.com/qnx/hailo8-qnx-pcie-driver), the other half of the hailort component: one program, hailo8-qnx-pcie-driver, that - finds the Hailo-8 on the PCI bus (vendor 1e60, device 2864) through the QNX PCI server and attaches to it, - loads the device firmware from /lib/firmware/hailo/hailo8_fw.bin, - registers /dev/hailo, the device HailoRT (libhailort, hailortcli) opens and talks to with devctl(). It takes no options and stays in the foreground: start it as root with "hailo8-qnx-pcie-driver &". It logs to slog2 (slog2info); with HAILO_QNX_DRIVER_LOG_STDERR set in its environment, to stderr as well. Without a Hailo-8 it says "could not find Hailo device" there and ends with status 1. Recipe only -- no package of this component is published. The driver is GPL-2.0 and the program links QNX's PCI library (libpci, part of the QNX SDP and not open source), so it is offered the way QNX offers it: as source to build with your own SDP. Build it with scripts/qnxbuild and copy the program to the target, or make a package for your own use with scripts/qnxpkg. What it needs on the target, none of it part of this component: - the PCI server with the hardware module of the board. Upstream names the Raspberry Pi 5: its BSP and the PCI hardware module package com.qnx.qnx800.target.pci.hw.bcm2712 3.2.0 (pci_hw-bcm2712-rpi5.so), which has to be in the boot image; - the firmware, hailo8_fw.bin for HailoRT 4.14, from Hailo, at /lib/firmware/hailo/hailo8_fw.bin (the path is fixed in the source; hailo8_board_cfg.bin and hailo8_fw_cfg.bin beside it are optional); - hailort 4.14.0. HailoRT opens the device only when the driver reports exactly its own version (major, minor and revision), and this driver reports 4.14.0 (src/common/hailo_hrt_version.h). Upstream has no release and no tag: the source is pinned to a commit, and the version is the HailoRT version the driver reports plus the commit date.
- No DEPS: libpci, libsmmu and libslog2 are the SDP's own.
- Upstream builds with QNX recursive makefiles (src/common.mk), which put the objects into a variant directory inside the source (src/build/nto-aarch64-le) and have that one variant only. The same sources, flag and libraries as src/common.mk are compiled here directly, out of the source tree, with the optimization level of QNX's make rules (-O2). Upstream has that one variant, aarch64le, and documents the Raspberry Pi 5 only. The sources have nothing specific to that board or to Arm (the device is reached through libpci alone), so x86_64 is built as well; nobody has run it there with a device.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH hailo8-pcie-driver`.

### 5. What it installs

Build it once to see the list (`stage/<arch>/.manifest/hailo8-pcie-driver`).

### 6. Copy it to the target

```bash
tar -C stage/$QNX_ARCH -cf - -T stage/$QNX_ARCH/.manifest/hailo8-pcie-driver |
  ssh root@<target> 'mkdir -p /data/oss && tar -C /data/oss -xf -'
```

`scripts/qnxpkg` leaves this component out; `QNXPKG_RECIPE_ONLY=1 ./scripts/qnxpkg ... hailo8-pcie-driver` makes a package for your own use.

## Versions

This recipe builds **4.14.0-git-20261210**. Newer upstream releases: `scripts/check-updates hailo8-pcie-driver`; port one with `scripts/port-update hailo8-pcie-driver`.

<details><summary>recipe.sh</summary>

```bash
# hailo8-pcie-driver: QNX's PCIe driver for the Hailo-8 AI accelerator
# (github.com/qnx/hailo8-qnx-pcie-driver), the other half of the hailort
# component: one program, hailo8-qnx-pcie-driver, that
#   - finds the Hailo-8 on the PCI bus (vendor 1e60, device 2864) through the
#     QNX PCI server and attaches to it,
#   - loads the device firmware from /lib/firmware/hailo/hailo8_fw.bin,
#   - registers /dev/hailo, the device HailoRT (libhailort, hailortcli) opens
#     and talks to with devctl().
# It takes no options and stays in the foreground: start it as root with
# "hailo8-qnx-pcie-driver &". It logs to slog2 (slog2info); with
# HAILO_QNX_DRIVER_LOG_STDERR set in its environment, to stderr as well.
# Without a Hailo-8 it says "could not find Hailo device" there and ends
# with status 1.
#
# Recipe only -- no package of this component is published.
# The driver is GPL-2.0 and the program links QNX's PCI library (libpci, part
# of the QNX SDP and not open source), so it is offered the way QNX offers
# it: as source to build with your own SDP. Build it with scripts/qnxbuild
# and copy the program to the target, or make a package for your own use
# with scripts/qnxpkg.
#
# What it needs on the target, none of it part of this component:
#   - the PCI server with the hardware module of the board. Upstream names
#     the Raspberry Pi 5: its BSP and the PCI hardware module package
#     com.qnx.qnx800.target.pci.hw.bcm2712 3.2.0 (pci_hw-bcm2712-rpi5.so),
#     which has to be in the boot image;
#   - the firmware, hailo8_fw.bin for HailoRT 4.14, from Hailo, at
#     /lib/firmware/hailo/hailo8_fw.bin (the path is fixed in the source;
#     hailo8_board_cfg.bin and hailo8_fw_cfg.bin beside it are optional);
#   - hailort 4.14.0. HailoRT opens the device only when the driver reports
#     exactly its own version (major, minor and revision), and this driver
#     reports 4.14.0 (src/common/hailo_hrt_version.h).
#
# Upstream has no release and no tag: the source is pinned to a commit, and
# the version is the HailoRT version the driver reports plus the commit date.
VERSION=4.14.0-git-20261210; GIT=https://github.com/qnx/hailo8-qnx-pcie-driver.git; COMMIT=bab8c63a8cc1da58b23b4f166825ce56812d4692
RECIPE_ONLY=1
# No DEPS: libpci, libsmmu and libslog2 are the SDP's own.
DEPS=""
BUILDSYS=custom
# Upstream builds with QNX recursive makefiles (src/common.mk), which put the
# objects into a variant directory inside the source (src/build/nto-aarch64-le)
# and have that one variant only. The same sources, flag and libraries as
# src/common.mk are compiled here directly, out of the source tree, with the
# optimization level of QNX's make rules (-O2).
# Upstream has that one variant, aarch64le, and documents the Raspberry Pi 5
# only. The sources have nothing specific to that board or to Arm (the device
# is reached through libpci alone), so x86_64 is built as well; nobody has
# run it there with a device.
HAILO_SRCS="main.c pcie/ep_infra.c pcie/ep_pcie.c pcie/ep_vdma.c pcie/ep_vdma_control.c
            fw/nnc.c fw/nnc_fw_ops.c fw/nnc_fw_valid.c qnx/qnx_monitor.c qnx/qnx_utils.c"

do_configure() { :; }

do_build() {
  local CC="$QNX_HOST/usr/bin/qcc -V$QCC_TARGET" f o objs=""
  for f in $HAILO_SRCS; do
    o="$B/$(basename "${f%.c}").o"
    $CC -O2 -fno-strict-aliasing $QNX_PREFIX_MAP_FLAGS -I"$S/src" -c "$S/src/$f" -o "$o" || return 1
    objs="$objs $o"
  done
  $CC -o "$B/hailo8-qnx-pcie-driver" $objs -lpci -lsmmu -lslog2 || return 1
}

do_install() {
  install -Dm755 "$B/hailo8-qnx-pcie-driver" "$STAGE$PREFIX/bin/hailo8-qnx-pcie-driver"
  install -Dm644 "$S/LICENSE" "$STAGE$PREFIX/share/licenses/hailo8-pcie-driver/LICENSE"
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
