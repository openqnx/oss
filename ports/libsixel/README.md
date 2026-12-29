# libsixel 1.10.5

> libsixel: SIXEL terminal graphics encoder/decoder, with img2sixel and sixel2png

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/libsixel/libsixel.git (tag `v1.10.5`) |
| Build system | Meson |
| QNX patches | 1 |
| Build dependencies | [`libjpeg-turbo`](../libjpeg-turbo/) [`libpng`](../libpng/) |
| Run-time dependencies | [`libjpeg-turbo`](../libjpeg-turbo/) [`libpng`](../libpng/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_libsixel`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `libsixel` (programs, shared libraries, run-time data) and `libsixel-dev` (headers, pkg-config/CMake files, static libraries; needs `libsixel`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`libsixel`](https://openqnx.github.io/oss/package/x86_64/libsixel.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libsixel.html)) · [`libsixel-dev`](https://openqnx.github.io/oss/package/x86_64/libsixel-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libsixel-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add libsixel` (dependencies come along); one version: `apk add libsixel=<version>` | `apk del libsixel` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install libsixel` (dependencies first) | `oss-get remove libsixel` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`libsixel-dev` the same way, by its own name (`apk add libsixel-dev`, `oss-get install libsixel-dev`, by hand with its own file and list `libsixel-dev.list`); remove it before `libsixel`, which it needs.

```sh
# on the QNX target, as root
apk add libsixel libsixel-dev
apk add qnx-test-libsixel && /usr/local/bin/qnx-port-tests/test_libsixel    # its on-target test, from tests-8.0.6-<arch>-l
apk del libsixel libsixel-dev qnx-test-libsixel
```

By hand (B-2), from the release `packages-8.0.6-<arch>-l`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-l/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/libsixel.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/libsixel.list
rm var/lib/manual/libsixel.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild libsixel` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (3 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild libjpeg-turbo libpng
```

<details><summary>Full build chain (3)</summary>

[`libjpeg-turbo`](../libjpeg-turbo/) [`libpng`](../libpng/) [`zlib`](../zlib/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b v1.10.5 --recurse-submodules --shallow-submodules \
    https://github.com/libsixel/libsixel.git src/libsixel
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/libsixel < ports/libsixel/patches/0001-qnx-no-setmode.patch
```

**[`0001-qnx-no-setmode.patch`](patches/0001-qnx-no-setmode.patch)** — Do not call setmode() on QNX.

> The stdin/stdout paths of the reader and the writer switch the stream to
> binary mode with setmode() wherever <fcntl.h> defines O_BINARY. QNX
> defines O_BINARY (as 0: there is no text mode) but has no setmode(), so
> the library does not link ("undefined reference to `setmode'"). Nothing
> needs switching on QNX.

Touches: `src/chunk.c`, `src/decoder.c`, `src/writer.c` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

```bash
meson setup build/$QNX_ARCH/libsixel src/libsixel \
      --cross-file $QNX_MESON_DIR/meson-$QNX_ARCH.ini \
      --native-file $QNX_MESON_DIR/meson-native.ini \
      --prefix=/usr/local --buildtype=release --default-library=both \
      -Dc_std=gnu99 \
      -Dimg2sixel=enabled \
      -Dsixel2png=enabled \
      -Djpeg=enabled \
      -Dpng=enabled \
      -Dgd=disabled \
      -Dgdk-pixbuf2=disabled \
      -Dlibcurl=disabled \
      -Dpython=disabled \
      -Dtests=disabled
ninja -C build/$QNX_ARCH/libsixel
DESTDIR=$STAGE ninja -C build/$QNX_ARCH/libsixel install
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- libsixel: encoder and decoder for SIXEL, the DEC terminal graphics format that many terminal emulators draw (foot, xterm -ti vt340, mlterm, WezTerm) -- libsixel, img2sixel (image file -> SIXEL on the terminal) and sixel2png. mpv's "sixel" video output plays video in such a terminal. 1.10.5 (2025) is the newest release of the maintained fork.
- libjpeg-turbo, libpng: img2sixel reads JPEG and PNG with the libraries (its built-in stb_image loader covers the rest: GIF, BMP, TGA, PNM, PSD); sixel2png writes PNG with libpng.
- gd, gdk-pixbuf2 and libcurl loaders off (the two above cover the usual formats; URLs can be piped in), no Python module, no tests. c_std=gnu99: upstream asks for strict c99, which hides the POSIX declarations (fileno, select's struct timeval, termios) in QNX's headers.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH libsixel`.

### 5. What it installs

13 files under `/usr/local`: 3 shared-library entries, 3 programs, 1 headers.

```
/usr/local/lib/libsixel.so
/usr/local/lib/libsixel.so.1
/usr/local/lib/libsixel.so.1.0.0
/usr/local/bin/img2sixel
/usr/local/bin/libsixel-config
/usr/local/bin/sixel2png
```

The complete list is `stage/<arch>/.manifest/libsixel` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa libsixel
ls dists/8.0/*/ | grep '^libsixel-'
```

This writes `libsixel-<ver>-r0.tar.gz` (run time) and `libsixel-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add libsixel
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/libsixel-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/libsixel-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_libsixel`](../../tests/src/) links libsixel the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-libsixel`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-l`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-libsixel
/usr/local/bin/qnx-port-tests/test_libsixel
```

```
== libsixel ==
  ok   ...
PASS libsixel
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_libsixel` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_libsixel`](../../tests/src/) -- a program linked against libsixel the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - header version 1.10.5
   - stream starts with ESC P (DCS) and ends with ESC \\ (ST)
   - runs of six '~' columns and a new-line between the two bands
   - every decoded pixel has the colour of its quadrant
   - temporary directory

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libsixel 1.10.5-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/libsixel-1.10.5-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libsixel 1.10.5-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/libsixel-1.10.5-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.10.5**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add libsixel=<version>`), sources in `ported/libsixel/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates libsixel`; port one with `scripts/port-update libsixel`.

<details><summary>recipe.sh</summary>

```bash
# libsixel: encoder and decoder for SIXEL, the DEC terminal graphics format
# that many terminal emulators draw (foot, xterm -ti vt340, mlterm, WezTerm)
# -- libsixel, img2sixel (image file -> SIXEL on the terminal) and sixel2png.
# mpv's "sixel" video output plays video in such a terminal.
# 1.10.5 (2025) is the newest release of the maintained fork.
VERSION=1.10.5; GIT=https://github.com/libsixel/libsixel.git; REF=v1.10.5
# libjpeg-turbo, libpng: img2sixel reads JPEG and PNG with the libraries
# (its built-in stb_image loader covers the rest: GIF, BMP, TGA, PNM, PSD);
# sixel2png writes PNG with libpng.
DEPS="libjpeg-turbo libpng"
BUILDSYS=meson
# gd, gdk-pixbuf2 and libcurl loaders off (the two above cover the usual
# formats; URLs can be piped in), no Python module, no tests.
# c_std=gnu99: upstream asks for strict c99, which hides the POSIX
# declarations (fileno, select's struct timeval, termios) in QNX's headers.
MESON_ARGS_EXTRA=( -Dc_std=gnu99 -Dimg2sixel=enabled -Dsixel2png=enabled -Djpeg=enabled -Dpng=enabled
                   -Dgd=disabled -Dgdk-pixbuf2=disabled -Dlibcurl=disabled -Dpython=disabled -Dtests=disabled )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
