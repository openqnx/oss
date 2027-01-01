# frei0r-plugins 3.10.0

> Minimalistic plugin API and collection of video sources and filters

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/dyne/frei0r.git (tag `v3.10.0`) |
| Build system | CMake |
| QNX patches | 0 |
| Build dependencies | [`cairo`](../cairo/) [`opencv`](../opencv/) [`freetype`](../freetype/) |
| Run-time dependencies | [`cairo`](../cairo/) [`opencv`](../opencv/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_frei0r_plugins`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `frei0r-plugins` (programs, shared libraries, run-time data) and `frei0r-plugins-dev` (headers, pkg-config/CMake files, static libraries; needs `frei0r-plugins`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`frei0r-plugins`](https://openqnx.github.io/oss/package/x86_64/frei0r-plugins.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/frei0r-plugins.html)) · [`frei0r-plugins-dev`](https://openqnx.github.io/oss/package/x86_64/frei0r-plugins-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/frei0r-plugins-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add frei0r-plugins` (dependencies come along); one version: `apk add frei0r-plugins=<version>` | `apk del frei0r-plugins` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install frei0r-plugins` (dependencies first) | `oss-get remove frei0r-plugins` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`frei0r-plugins-dev` the same way, by its own name (`apk add frei0r-plugins-dev`, `oss-get install frei0r-plugins-dev`, by hand with its own file and list `frei0r-plugins-dev.list`); remove it before `frei0r-plugins`, which it needs.

```sh
# on the QNX target, as root
apk add frei0r-plugins frei0r-plugins-dev
apk add qnx-test-frei0r-plugins && /usr/local/bin/qnx-port-tests/test_frei0r_plugins    # its on-target test, from tests-8.0.6-<arch>
apk del frei0r-plugins frei0r-plugins-dev qnx-test-frei0r-plugins
```

By hand (B-2), from the release `packages-8.0.6-<arch>`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/frei0r-plugins.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/frei0r-plugins.list
rm var/lib/manual/frei0r-plugins.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild frei0r-plugins` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (29 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild cairo opencv freetype
```

<details><summary>Full build chain (29)</summary>

[`brotli`](../brotli/) [`bzip2`](../bzip2/) [`cairo`](../cairo/) [`eigen`](../eigen/) [`expat`](../expat/) [`fontconfig`](../fontconfig/) [`freetype`](../freetype/) [`gettext`](../gettext/) [`glib`](../glib/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libpng`](../libpng/) [`libunistring`](../libunistring/) [`libx11`](../libx11/) [`libxau`](../libxau/) [`libxcb`](../libxcb/) [`libxdmcp`](../libxdmcp/) [`libxext`](../libxext/) [`libxrender`](../libxrender/) [`lzo`](../lzo/) [`ncurses`](../ncurses/) [`opencv`](../opencv/) [`pcre2`](../pcre2/) [`pixman`](../pixman/) [`pthread-stubs`](../pthread-stubs/) [`xcb-proto`](../xcb-proto/) [`xorgproto`](../xorgproto/) [`xtrans`](../xtrans/) [`zlib`](../zlib/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b v3.10.0 --recurse-submodules --shallow-submodules \
    https://github.com/dyne/frei0r.git src/frei0r-plugins
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/frei0r-plugins -B build/$QNX_ARCH/frei0r-plugins -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DWITHOUT_GAVL=ON \
      -DBUILD_TESTING=OFF
cmake --build build/$QNX_ARCH/frei0r-plugins -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/frei0r-plugins
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- frei0r-plugins: the frei0r video effect plugins (filters, generators, mixers; about 150 .so files in lib/frei0r-1) that ffmpeg, MLT, Kdenlive and GStreamer load through the one-header frei0r API.
- With the cairo plugins (cairogradient, cairoimagegrid, cairoaffineblend ...) and the OpenCV ones (facedetect, facebl0r); without the gavl ones (scale0tilt, vectorscope: gavl is not ported).

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH frei0r-plugins`.

### 5. What it installs

178 files under `/usr/local`, 8 headers.

The complete list is `stage/<arch>/.manifest/frei0r-plugins` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa frei0r-plugins
ls dists/8.0/*/ | grep '^frei0r-plugins-'
```

This writes `frei0r-plugins-<ver>-r0.tar.gz` (run time) and `frei0r-plugins-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add frei0r-plugins
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/frei0r-plugins-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/frei0r-plugins-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_frei0r_plugins`](../../tests/src/) links frei0r-plugins the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-frei0r-plugins`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-frei0r-plugins
/usr/local/bin/qnx-port-tests/test_frei0r_plugins
```

```
== frei0r-plugins ==
  ok   ...
PASS frei0r-plugins
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_frei0r_plugins` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_frei0r_plugins`](../../tests/src/) -- a program linked against frei0r-plugins the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - over 100 plugins installed
   - invert0r: a filter, frei0r API 1
   - invert0r: every pixel 255-x per channel
   - invert0r loads
   - onecol0r: a source
   - onecol0r: the whole frame is the colour (1, 0.5, 0)
   - onecol0r loads
   - addition: a two-input mixer
   - addition: channel sums, saturating at 255
   - addition loads

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | frei0r-plugins 2.4.0-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/aarch64le/frei0r-plugins-2.4.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | frei0r-plugins 2.4.0-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/aarch64le/frei0r-plugins-2.4.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | frei0r-plugins 3.7.1-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/aarch64le/frei0r-plugins-3.7.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | frei0r-plugins 3.7.1-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/aarch64le/frei0r-plugins-3.7.1-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | frei0r-plugins 3.7.1-r2 | ✅ PASS | 2026-12-08 | [log](../../tests/logs/8.0.6/aarch64le/frei0r-plugins-3.7.1-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | frei0r-plugins 3.8.1-r0 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/frei0r-plugins-3.8.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | frei0r-plugins 3.9.1-r0 | ✅ PASS | 2026-12-20 | [log](../../tests/logs/8.0.6/aarch64le/frei0r-plugins-3.9.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | frei0r-plugins 3.9.1-r1 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/aarch64le/frei0r-plugins-3.9.1-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | frei0r-plugins 3.10.0-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/frei0r-plugins-3.10.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | frei0r-plugins 3.10.0-r1 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/frei0r-plugins-3.10.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | frei0r-plugins 2.4.0-r0 | ✅ PASS | 2026-11-04 | [log](../../tests/logs/x86_64/frei0r-plugins-2.4.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | frei0r-plugins 2.4.0-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/x86_64/frei0r-plugins-2.4.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | frei0r-plugins 3.7.1-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/frei0r-plugins-3.7.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | frei0r-plugins 3.7.1-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/frei0r-plugins-3.7.1-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | frei0r-plugins 3.7.1-r2 | ✅ PASS | 2026-12-08 | [log](../../tests/logs/8.0.6/x86_64/frei0r-plugins-3.7.1-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | frei0r-plugins 3.8.1-r0 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/frei0r-plugins-3.8.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | frei0r-plugins 3.9.1-r0 | ✅ PASS | 2026-12-20 | [log](../../tests/logs/8.0.6/x86_64/frei0r-plugins-3.9.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | frei0r-plugins 3.9.1-r1 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/x86_64/frei0r-plugins-3.9.1-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | frei0r-plugins 3.10.0-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/frei0r-plugins-3.10.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | frei0r-plugins 3.10.0-r1 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/frei0r-plugins-3.10.0-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **3.10.0**. Kept from earlier: `2.4.0` ([recipe and patches](versions/2.4.0/)), `3.7.1` ([recipe and patches](versions/3.7.1/)), `3.8.1` ([recipe and patches](versions/3.8.1/)), `3.9.1` ([recipe and patches](versions/3.9.1/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add frei0r-plugins=<version>`), sources in `ported/frei0r-plugins/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates frei0r-plugins`; port one with `scripts/port-update frei0r-plugins`.

<details><summary>recipe.sh</summary>

```bash
# frei0r-plugins: the frei0r video effect plugins (filters, generators, mixers;
# about 150 .so files in lib/frei0r-1) that ffmpeg, MLT, Kdenlive and
# GStreamer load through the one-header frei0r API.
VERSION=3.10.0; GIT=https://github.com/dyne/frei0r.git; REF=v3.10.0
DEPS="cairo opencv freetype"
BUILDSYS=cmake
# With the cairo plugins (cairogradient, cairoimagegrid, cairoaffineblend ...)
# and the OpenCV ones (facedetect, facebl0r); without the gavl ones (scale0tilt,
# vectorscope: gavl is not ported).
CMAKE_ARGS_EXTRA=( -DWITHOUT_GAVL=ON -DBUILD_TESTING=OFF )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
