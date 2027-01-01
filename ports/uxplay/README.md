# uxplay 1.73.7

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/FDH2/UxPlay.git (tag `v1.73.7`) |
| Build system | CMake |
| QNX patches | 1 |
| Build dependencies | [`openssl`](../openssl/) [`libplist`](../libplist/) [`gstreamer`](../gstreamer/) [`gst-plugins-base`](../gst-plugins-base/) [`avahi`](../avahi/) [`dbus`](../dbus/) [`libx11`](../libx11/) [`libxext`](../libxext/) [`libsm`](../libsm/) [`libice`](../libice/) |
| Run-time dependencies | [`avahi`](../avahi/) [`dbus`](../dbus/) [`gettext`](../gettext/) [`glib`](../glib/) [`gst-plugins-base`](../gst-plugins-base/) [`gstreamer`](../gstreamer/) [`libice`](../libice/) [`libplist`](../libplist/) [`libsm`](../libsm/) [`libx11`](../libx11/) [`libxext`](../libxext/) [`openssl`](../openssl/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_uxplay`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `uxplay` (programs, shared libraries, run-time data) and `uxplay-dev` (headers, pkg-config/CMake files, static libraries; needs `uxplay`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`uxplay`](https://openqnx.github.io/oss/package/x86_64/uxplay.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/uxplay.html)) · [`uxplay-dev`](https://openqnx.github.io/oss/package/x86_64/uxplay-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/uxplay-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add uxplay` (dependencies come along); one version: `apk add uxplay=<version>` | `apk del uxplay` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install uxplay` (dependencies first) | `oss-get remove uxplay` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`uxplay-dev` the same way, by its own name (`apk add uxplay-dev`, `oss-get install uxplay-dev`, by hand with its own file and list `uxplay-dev.list`); remove it before `uxplay`, which it needs.

```sh
# on the QNX target, as root
apk add uxplay uxplay-dev
apk add qnx-test-uxplay && /usr/local/bin/qnx-port-tests/test_uxplay    # its on-target test, from tests-8.0.6-<arch>-s-z
apk del uxplay uxplay-dev qnx-test-uxplay
```

By hand (B-2), from the release `packages-8.0.6-<arch>-s-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-s-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/uxplay.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/uxplay.list
rm var/lib/manual/uxplay.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild uxplay` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (41 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild openssl libplist gstreamer gst-plugins-base avahi dbus libx11 libxext libsm libice
```

<details><summary>Full build chain (41)</summary>

[`avahi`](../avahi/) [`bzip2`](../bzip2/) [`dbus`](../dbus/) [`expat`](../expat/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`glib`](../glib/) [`gobject-introspection`](../gobject-introspection/) [`gst-plugins-base`](../gst-plugins-base/) [`gstreamer`](../gstreamer/) [`libdaemon`](../libdaemon/) [`libffi`](../libffi/) [`libice`](../libice/) [`libiconv`](../libiconv/) [`libogg`](../libogg/) [`libplist`](../libplist/) [`libsm`](../libsm/) [`libtheora`](../libtheora/) [`libunistring`](../libunistring/) [`libvorbis`](../libvorbis/) [`libx11`](../libx11/) [`libxau`](../libxau/) [`libxcb`](../libxcb/) [`libxdmcp`](../libxdmcp/) [`libxext`](../libxext/) [`libxml2`](../libxml2/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`opus`](../opus/) [`orc`](../orc/) [`pcre2`](../pcre2/) [`pthread-stubs`](../pthread-stubs/) [`python3`](../python3/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`xcb-proto`](../xcb-proto/) [`xorgproto`](../xorgproto/) [`xtrans`](../xtrans/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b v1.73.7 --recurse-submodules --shallow-submodules \
    https://github.com/FDH2/UxPlay.git src/uxplay
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/uxplay < ports/uxplay/patches/0001-qnx-byte-order.patch
```

**[`0001-qnx-byte-order.patch`](patches/0001-qnx-byte-order.patch)** — QNX has no <endian.h>; the 64-bit byte swaps come from <gulliver.h> (ENDIAN_BE64), part of libc's headers.

Touches: `lib/byteutils.c` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/uxplay -B build/$QNX_ARCH/uxplay -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DBUILD_TESTING=OFF \
      -DNO_MARCH_NATIVE=ON
cmake --build build/$QNX_ARCH/uxplay -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/uxplay
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- uxplay: AirPlay mirroring and audio server (receives the screen of an Apple device). Ported by request; see ports/uxplay/README.md. NO_MARCH_NATIVE: -march=native would tune for the build machine's CPU, not the target's.
- OpenSSL (the AirPlay pairing and stream crypto), libplist (AirPlay's messages), GStreamer with gst-plugins-base (video/audio decoding and output), Avahi's libdns_sd compatibility library (Bonjour announcement) and D-Bus (Avahi's client side). X11 (libX11 with Xext, SM and ICE): the window and its full-screen toggle when the video is shown in X.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH uxplay`.

### 5. What it installs

13 files under `/usr/local`, 5 programs.

```
/usr/local/bin/uxplay
/usr/local/bin/uxplay-beacon.py
/usr/local/bin/uxplay_beacon_module_BleuIO.py
/usr/local/bin/uxplay_beacon_module_BlueZ.py
/usr/local/bin/uxplay_beacon_module_HCI.py
```

The complete list is `stage/<arch>/.manifest/uxplay` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa uxplay
ls dists/8.0/*/ | grep '^uxplay-'
```

This writes `uxplay-<ver>-r0.tar.gz` (run time) and `uxplay-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add uxplay
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/uxplay-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/uxplay-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_uxplay`](../../tests/src/) links uxplay the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-uxplay`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-s-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-uxplay
/usr/local/bin/qnx-port-tests/test_uxplay
```

```
== uxplay ==
  ok   ...
PASS uxplay
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_uxplay` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_uxplay`](../../tests/src/) -- a program linked against uxplay the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - -v: …
   - -h lists the options
   - -vs without a value is refused

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | uxplay 1.73.7-r0 | ✅ PASS | 2026-12-08 | [log](../../tests/logs/8.0.6/aarch64le/uxplay-1.73.7-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | uxplay 1.73.7-r1 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/uxplay-1.73.7-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | uxplay 1.73.7-r2 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/uxplay-1.73.7-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | uxplay 1.73.7-r3 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/aarch64le/uxplay-1.73.7-r3.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | uxplay 1.73.7-r4 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/uxplay-1.73.7-r4.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | uxplay 1.73.7-r0 | ✅ PASS | 2026-12-08 | [log](../../tests/logs/8.0.6/x86_64/uxplay-1.73.7-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | uxplay 1.73.7-r1 | ✅ PASS | 2026-12-23 | [log](../../tests/logs/8.0.6/x86_64/uxplay-1.73.7-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | uxplay 1.73.7-r2 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/x86_64/uxplay-1.73.7-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | uxplay 1.73.7-r3 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/x86_64/uxplay-1.73.7-r3.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | uxplay 1.73.7-r4 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/uxplay-1.73.7-r4.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.73.7**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add uxplay=<version>`), sources in `ported/uxplay/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates uxplay`; port one with `scripts/port-update uxplay`.

<details><summary>recipe.sh</summary>

```bash
# uxplay: AirPlay mirroring and audio server (receives the screen of an Apple device). Ported by request; see ports/uxplay/README.md.
# NO_MARCH_NATIVE: -march=native would tune for the build machine's CPU, not the target's.
VERSION=1.73.7; GIT=https://github.com/FDH2/UxPlay.git; REF=v1.73.7
# OpenSSL (the AirPlay pairing and stream crypto), libplist (AirPlay's
# messages), GStreamer with gst-plugins-base (video/audio decoding and
# output), Avahi's libdns_sd compatibility library (Bonjour announcement)
# and D-Bus (Avahi's client side). X11 (libX11 with Xext, SM and ICE): the
# window and its full-screen toggle when the video is shown in X.
DEPS="openssl libplist gstreamer gst-plugins-base avahi dbus libx11 libxext libsm libice"
BUILDSYS=cmake
CMAKE_ARGS_EXTRA=( -DBUILD_TESTING=OFF -DNO_MARCH_NATIVE=ON )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
