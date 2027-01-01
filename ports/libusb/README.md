# libusb 1.0.30

> C library for accessing USB devices from user space

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://github.com/libusb/libusb.git (tag `v1.0.30`) |
| Build system | GNU Autotools |
| QNX patches | 1 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_libusb`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `libusb` (programs, shared libraries, run-time data) and `libusb-dev` (headers, pkg-config/CMake files, static libraries; needs `libusb`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`libusb`](https://openqnx.github.io/oss/package/x86_64/libusb.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libusb.html)) · [`libusb-dev`](https://openqnx.github.io/oss/package/x86_64/libusb-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libusb-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add libusb` (dependencies come along); one version: `apk add libusb=<version>` | `apk del libusb` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install libusb` (dependencies first) | `oss-get remove libusb` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`libusb-dev` the same way, by its own name (`apk add libusb-dev`, `oss-get install libusb-dev`, by hand with its own file and list `libusb-dev.list`); remove it before `libusb`, which it needs.

```sh
# on the QNX target, as root
apk add libusb libusb-dev
apk add qnx-test-libusb && /usr/local/bin/qnx-port-tests/test_libusb    # its on-target test, from tests-8.0.6-<arch>-l
apk del libusb libusb-dev qnx-test-libusb
```

By hand (B-2), from the release `packages-8.0.6-<arch>-l`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-l/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/libusb.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/libusb.list
rm var/lib/manual/libusb.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild libusb` performs exactly the same steps (2–5) in one command.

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
git clone --depth 1 -b v1.0.30 --recurse-submodules --shallow-submodules \
    https://github.com/libusb/libusb.git src/libusb
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/libusb < ports/libusb/patches/0001-qnx-usbdi-backend.patch
```

**[`0001-qnx-usbdi-backend.patch`](patches/0001-qnx-usbdi-backend.patch)** — Add a QNX backend on the USB client library (libusbdi).

> libusb has no backend for QNX: configure falls back to the "null" backend,
> libusb_get_device_list() always returns an empty list and no program built on
> libusb can see a USB device. This adds os/qnx_usb.c, which talks to the QNX
> USB stack (io-usb-otg) through its client library.
>
> The backend uses the client library only as its public header <sys/usbdi.h>
> declares it and as these QNX documents describe it:
> [1] "USB Driver Development Kit", chapters "Overview" and "USB Library
>     Reference" (the usbd_*() pages)
> [2] "Developing a USB driver for QNX" (QNX Everywhere documentation)
> [3] "Utilities Reference", io-usb-otg and usb
> Whatever these do not describe is not used; the features that would need it
> are left out and listed at the end.
>
> What it does:
> - libusbdi.so is loaded with dlopen(), and only when the USB manager
>   (/dev/usb/io-usb-otg, the default name in [3], or the path in
>   LIBUSB_QNX_USB_MANAGER) exists. libusb-1.0.so is not linked against the
>   client library, so a program that uses libusb also starts on a system
>   image without a USB stack: there the device list is empty and
>   libusb_init() still succeeds.
> - One connection for the process, shared by all libusb contexts, made with
>   insertion/removal functions and a wildcard device filter ([1]
>   usbd_connect(), [2]: a connection needs these functions to do I/O).
>   usbd_connect() failing with ESRCH is "no USB stack": an empty list.
> - Device list: the loop of [1] usbd_attach(), bus numbers 0-9 and device
>   numbers 1-63, a wildcard instance with "path" and "devno" set. Number 0 is
>   left out: 0 is the default address of the USB specification, which no
>   device keeps once it is enumerated. On a PC with SDP 8.0 usbd_attach()
>   succeeds there for every host controller, but what it gives has vendor and
>   product 0, answers GET_CONFIGURATION with a stall and is not printed by the
>   "usb" utility. The device
>   descriptor comes from usbd_device_descriptor(); bus number and device
>   address are those two numbers. Whether other tools print the same numbers
>   has not been compared.
> - Configuration descriptors are read with usbd_descriptor() the first time
>   they are asked for, then kept. The active configuration is asked from the
>   device (GET_CONFIGURATION).
> - Control transfers are done synchronously inside libusb_submit_transfer():
>   [1] documents usbd_setup_vendor() requests as synchronous only. The
>   transfer's timeout is passed to usbd_io().
> - Bulk and interrupt transfers are asynchronous (usbd_io() with a completion
>   function). libusb keeps their timeouts and takes a transfer back with
>   usbd_abort_pipe(); [1] documents that call as aborting all requests on the
>   pipe, so cancelling one of several transfers queued on one endpoint ends
>   them all. How each request ended is taken from the return value of
>   usbd_urb_status(). Cancelling does not wait: a request that has not ended
>   right after the abort is looked at by a thread that lives only that long.
> - Transfer data is copied to and from usbd_alloc() memory ([1]: the
>   usbd_setup_*() functions need buffers from usbd_alloc()).
> - libusb_set_configuration(), libusb_set_interface_alt_setting() and
>   libusb_clear_halt() map to usbd_select_config(), usbd_select_interface()
>   and usbd_reset_pipe(). Endpoint pipes are opened the way [1]
>   usbd_open_pipe() and usbd_parse_descriptors() give: with the endpoint
>   descriptor that usbd_parse_descriptors() returns below the interface node
>   of usbd_interface_descriptor(). Claiming an interface only records the
>   claim: [1] documents exclusive access per attached device, and
>   <sys/usbdi.h> has no call to claim one interface.
> - A removal reported to the removal function marks the device as gone and
>   detaches it ([1] "Overview"): open handles get LIBUSB_ERROR_NO_DEVICE, and
>   a device that later appears under the same numbers is a new libusb device.
>
> Limits that follow from the documents:
> - A device that another driver has attached (a mass storage or HID driver,
>   say) answers EBUSY to usbd_attach() and is not in the list.
> - Making the list attaches every device that no handle has open for a
>   moment, to read its device descriptor.
> - Only buses 0-9 are looked at.
> - Two devices with the same vendor, product and release number that swap
>   their numbers between two lists are told apart only by the removal
>   function.
> - All handles of one device, in every libusb context of the process, share
>   one attachment and its pipes. Closing a handle that has transfers in
>   flight, libusb_set_configuration() and
>   libusb_set_interface_alt_setting() therefore also end the transfers that
>   other handles have on the same endpoints.
> - Closing the last handle of a device detaches it; a control transfer that
>   another thread still has in flight on it is aborted for that.
> - libusb_exit() of the last context detaches every device before it
>   disconnects. A transfer that the application still has in flight then ends
>   with LIBUSB_TRANSFER_NO_DEVICE, without the data it may have received.
> - A request that is still active one second after its pipe was aborted for
>   closing is given up: its transfer ends with an error and its memory is
>   not returned to the client library.
>
> Not available, reported as LIBUSB_ERROR_NOT_SUPPORTED: isochronous transfers,
> bulk streams, LIBUSB_TRANSFER_ADD_ZERO_PACKET, libusb_reset_device(), hotplug
> callbacks, kernel driver detach/attach. Not filled in, because the documents
> do not describe the call that would give them: the speed of a device
> (libusb_get_device_speed() returns LIBUSB_SPEED_UNKNOWN), port numbers and
> the parent device (libusb_get_port_number() returns 0).

Touches: `configure.ac`, `libusb/Makefile.am`, `libusb/os/qnx_usb.c` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

```bash
# A git checkout has no ./configure yet
( cd src/libusb && if [ -f autogen.sh ]; then NOCONFIGURE=1 ./autogen.sh; else autoreconf -fi; fi )
mkdir -p build/$QNX_ARCH/libusb && cd build/$QNX_ARCH/libusb
CC="qcc -V$QCC_TARGET -D_QNX_SOURCE" CXX="q++ -V${QCC_TARGET}_cxx -D_QNX_SOURCE" \
CPP="$QNX_HOST/usr/bin/$QNX_TRIPLE-gcc -E" \
CPPFLAGS="-D_QNX_SOURCE -I$STAGE/usr/local/include -I$QNX_TARGET/usr/include" \
CFLAGS="$CPPFLAGS" CXXFLAGS="$CPPFLAGS" \
LDFLAGS="-L$STAGE/usr/local/lib -Wl,-rpath-link,$STAGE/usr/local/lib \
         -lsocket -lm -leventfd -lepoll -lsignalfd -ltimerfd -lfsnotify" \
$OLDPWD/src/libusb/configure --host=$QNX_TRIPLE --prefix=/usr/local \
    --enable-shared \
    --disable-static \
    --disable-udev \
    --disable-tests \
    --disable-examples
make -j$(nproc)
make DESTDIR=$STAGE install
cd -
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- libusb: the C library programs use to find USB devices and talk to them from user space (device list, descriptors, control, bulk and interrupt transfers).
- Upstream has no QNX backend: configure picks its "null" one, with which the device list is always empty. Patch 0001 adds a backend on the QNX USB client library (libusbdi, the io-usb-otg stack). It uses that library only as the public header <sys/usbdi.h> declares it and as the QNX documents describe it ("USB Driver Development Kit", "Developing a USB driver for QNX", "Utilities Reference"). The client library (libusbdi.so) is loaded at run time and only when the USB manager is there: libusb-1.0.so is not linked against it and keeps loading on systems without a USB stack. Left out because those documents do not describe what they would need (LIBUSB_ERROR_NOT_SUPPORTED): isochronous transfers, bulk streams, zero-length-packet termination, device reset, hotplug callbacks, kernel driver detach/attach. The speed of a device, its port numbers and its parent are not reported. A device that another driver has attached is not listed, and neither are the root hubs (device number 0).

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH libusb`.

### 5. What it installs

4 files under `/usr/local`: 2 shared-library entries, 1 headers.

```
/usr/local/lib/libusb-1.0.so
/usr/local/lib/libusb-1.0.so.6
```

The complete list is `stage/<arch>/.manifest/libusb` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa libusb
ls dists/8.0/*/ | grep '^libusb-'
```

This writes `libusb-<ver>-r0.tar.gz` (run time) and `libusb-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add libusb
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/libusb-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/libusb-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_libusb`](../../tests/src/) links libusb the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-libusb`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-l`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-libusb
/usr/local/bin/qnx-port-tests/test_libusb
```

```
== libusb ==
  ok   ...
PASS libusb
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_libusb` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_libusb`](../../tests/src/) -- a program linked against libusb the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - version 1.0.30
   - libusb_error_name
   - capability query
   - no hotplug capability claimed
   - libusb_init
   - no USB manager: the list is empty
   - ACCESS only for a user other than root
   - libusb_get_device_list
   - every device: descriptors, numbers, control transfers
   - second list has the same devices
   - second context
   - second context: same number of devices
   - context after libusb_exit
   - same number of devices again
   - context without a USB manager
   - empty list without a USB manager

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64 virt (mkqnximage image + SDP runtime libraries) | bundle | – | ✅ PASS | 2026-10-30 | – |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | libusb 1.0.27-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/libusb-1.0.27-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libusb 1.0.27-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/aarch64le/libusb-1.0.27-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libusb 1.0.30-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/aarch64le/libusb-1.0.30-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libusb 1.0.30-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/aarch64le/libusb-1.0.30-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libusb 1.0.30-r2 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/libusb-1.0.30-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libusb 1.0.30-r3 | ✅ PASS | 2026-12-30 | [log](../../tests/logs/8.0.6/aarch64le/libusb-1.0.30-r3.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libusb 1.0.30-r4 | ✅ PASS | 2026-12-30 | [log](../../tests/logs/8.0.6/aarch64le/libusb-1.0.30-r4.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libusb 1.0.30-r5 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/libusb-1.0.30-r5.log) |
| x86_64 | QEMU x86_64 (mkqnximage image + SDP runtime libraries) | bundle | – | ✅ PASS | 2026-10-30 | – |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | libusb 1.0.27-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/libusb-1.0.27-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libusb 1.0.27-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/x86_64/libusb-1.0.27-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libusb 1.0.30-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/libusb-1.0.30-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libusb 1.0.30-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/libusb-1.0.30-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libusb 1.0.30-r2 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/libusb-1.0.30-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libusb 1.0.30-r3 | ✅ PASS | 2026-12-30 | [log](../../tests/logs/8.0.6/x86_64/libusb-1.0.30-r3.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libusb 1.0.30-r4 | ✅ PASS | 2026-12-30 | [log](../../tests/logs/8.0.6/x86_64/libusb-1.0.30-r4.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libusb 1.0.30-r5 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/libusb-1.0.30-r5.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.0.30**. Kept from earlier: `1.0.27` ([recipe and patches](versions/1.0.27/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add libusb=<version>`), sources in `ported/libusb/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates libusb`; port one with `scripts/port-update libusb`.

<details><summary>recipe.sh</summary>

```bash
# libusb: the C library programs use to find USB devices and talk to them
# from user space (device list, descriptors, control, bulk and interrupt
# transfers).
VERSION=1.0.30; GIT=https://github.com/libusb/libusb.git; REF=v1.0.30
BUILDSYS=autotools
# Upstream has no QNX backend: configure picks its "null" one, with which the
# device list is always empty. Patch 0001 adds a backend on the QNX USB client
# library (libusbdi, the io-usb-otg stack). It uses that library only as the
# public header <sys/usbdi.h> declares it and as the QNX documents describe it
# ("USB Driver Development Kit", "Developing a USB driver for QNX",
# "Utilities Reference"). The client library (libusbdi.so) is loaded at run
# time and only when the USB manager is there: libusb-1.0.so is not linked
# against it and keeps loading on systems without a USB stack.
# Left out because those documents do not describe what they would need
# (LIBUSB_ERROR_NOT_SUPPORTED): isochronous transfers, bulk streams,
# zero-length-packet termination, device reset, hotplug callbacks, kernel
# driver detach/attach. The speed of a device, its port numbers and its parent
# are not reported. A device that another driver has attached is not listed,
# and neither are the root hubs (device number 0).
CONF_ARGS_EXTRA=( --enable-shared --disable-static --disable-udev --disable-tests
                  --disable-examples )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
