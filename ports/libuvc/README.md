# libuvc 0.0.10

> libuvc: library for USB video class (UVC) cameras

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/libuvc/libuvc/archive/refs/tags/v0.0.10.tar.gz |
| SHA-256 | `a6ca56ce8688be5d593951476faf2e11a4e07d260ebd59596e7fd561ed8d7345` |
| Build system | CMake |
| QNX patches | 0 |
| Build dependencies | [`libusb`](../libusb/) [`libjpeg-turbo`](../libjpeg-turbo/) |
| Run-time dependencies | [`libjpeg-turbo`](../libjpeg-turbo/) [`libusb`](../libusb/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_libuvc`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `libuvc` (programs, shared libraries, run-time data) and `libuvc-dev` (headers, pkg-config/CMake files, static libraries; needs `libuvc`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`libuvc`](https://openqnx.github.io/oss/package/x86_64/libuvc.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libuvc.html)) · [`libuvc-dev`](https://openqnx.github.io/oss/package/x86_64/libuvc-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libuvc-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add libuvc` (dependencies come along); one version: `apk add libuvc=<version>` | `apk del libuvc` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install libuvc` (dependencies first) | `oss-get remove libuvc` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`libuvc-dev` the same way, by its own name (`apk add libuvc-dev`, `oss-get install libuvc-dev`, by hand with its own file and list `libuvc-dev.list`); remove it before `libuvc`, which it needs.

```sh
# on the QNX target, as root
apk add libuvc libuvc-dev
apk add qnx-test-libuvc && /usr/local/bin/qnx-port-tests/test_libuvc    # its on-target test, from tests-8.0.6-<arch>-l
apk del libuvc libuvc-dev qnx-test-libuvc
```

By hand (B-2), from the release `packages-8.0.6-<arch>-l`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-l/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/libuvc.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/libuvc.list
rm var/lib/manual/libuvc.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild libuvc` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (2 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild libusb libjpeg-turbo
```

### 2. Get the upstream source

```bash
URL=https://github.com/libuvc/libuvc/archive/refs/tags/v0.0.10.tar.gz
mkdir -p dist src/libuvc
curl -fL -o dist/$(basename $URL) $URL
echo "a6ca56ce8688be5d593951476faf2e11a4e07d260ebd59596e7fd561ed8d7345  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/libuvc --strip-components=1
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/libuvc; B=build/$QNX_ARCH/libuvc; mkdir -p $B
```

```bash
do_install() {
  DESTDIR="$STAGE" cmake --install "$B"
  install -Dm644 "$S/LICENSE.txt" "$STAGE$PREFIX/share/licenses/libuvc/LICENSE.txt"
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- libuvc: cameras of the USB Video Class (UVC) in user space through libusb: lists them, sets their controls (exposure, white balance, zoom ...) and streams frames, with conversion of YUYV, NV12 and MJPEG to RGB or BGR.
- libusb's QNX backend has no isochronous transfers, which most cameras stream with: for those only the device list and the controls work. Cameras that stream over a bulk endpoint are the ones to use.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH libuvc`.

### 5. What it installs

13 files under `/usr/local`: 3 shared-library entries, 2 headers.

```
/usr/local/lib/libuvc.so
/usr/local/lib/libuvc.so.0
/usr/local/lib/libuvc.so.0.0.10
```

The complete list is `stage/<arch>/.manifest/libuvc` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa libuvc
ls dists/8.0/*/ | grep '^libuvc-'
```

This writes `libuvc-<ver>-r0.tar.gz` (run time) and `libuvc-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add libuvc
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/libuvc-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/libuvc-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_libuvc`](../../tests/src/) links libuvc the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-libuvc`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-l`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-libuvc
/usr/local/bin/qnx-port-tests/test_libuvc
```

```
== libuvc ==
  ok   ...
PASS libuvc
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_libuvc` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_libuvc`](../../tests/src/) -- a program linked against libuvc the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - uvc_init
   - uvc_get_device_list
   - a camera ffff:fffe is not found
   - YUYV to RGB: grey 100 and 200
   - YUYV red: RGB and BGR in their orders
   - YUYV to its luminance
   - MJPEG to RGB: 30, 120, 210

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libuvc 0.0.10-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/aarch64le/libuvc-0.0.10-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libuvc 0.0.10-r0 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/libuvc-0.0.10-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libuvc 0.0.10-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/libuvc-0.0.10-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libuvc 0.0.10-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/libuvc-0.0.10-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **0.0.10**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add libuvc=<version>`), sources in `ported/libuvc/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates libuvc`; port one with `scripts/port-update libuvc`.

<details><summary>recipe.sh</summary>

```bash
# libuvc: cameras of the USB Video Class (UVC) in user space through libusb:
# lists them, sets their controls (exposure, white balance, zoom ...) and
# streams frames, with conversion of YUYV, NV12 and MJPEG to RGB or BGR.
VERSION=0.0.10
TARBALL=https://github.com/libuvc/libuvc/archive/refs/tags/v0.0.10.tar.gz
SHA256=a6ca56ce8688be5d593951476faf2e11a4e07d260ebd59596e7fd561ed8d7345
# libusb's QNX backend has no isochronous transfers, which most cameras stream
# with: for those only the device list and the controls work. Cameras that
# stream over a bulk endpoint are the ones to use.
DEPS="libusb libjpeg-turbo"
BUILDSYS=cmake
CMAKE_ARGS_EXTRA=( -DCMAKE_BUILD_TARGET=Shared -DBUILD_EXAMPLE=OFF
  # Threads are in QNX's C library; there is no -pthread option.
  -DTHREADS_HAVE_PTHREAD_ARG=OFF )
do_install() {
  DESTDIR="$STAGE" cmake --install "$B"
  install -Dm644 "$S/LICENSE.txt" "$STAGE$PREFIX/share/licenses/libuvc/LICENSE.txt"
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
