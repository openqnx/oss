# wayvnc 0.10.2

> VNC server for wlroots-based Wayland compositors (labwc, sway)

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/any1/wayvnc.git (tag `v0.10.2`) |
| Build system | Meson |
| QNX patches | 2 |
| Build dependencies | [`neatvnc`](../neatvnc/) [`aml`](../aml/) [`wayland`](../wayland/) [`pixman`](../pixman/) [`libxkbcommon`](../libxkbcommon/) [`jansson`](../jansson/) [`libdrm-headers`](../libdrm-headers/) [`linux-headers-input-codes`](../linux-headers-input-codes/) |
| Run-time dependencies | [`aml`](../aml/) [`jansson`](../jansson/) [`libxkbcommon`](../libxkbcommon/) [`neatvnc`](../neatvnc/) [`pixman`](../pixman/) [`wayland`](../wayland/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_wayvnc`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `wayvnc`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`wayvnc`](https://openqnx.github.io/oss/package/x86_64/wayvnc.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/wayvnc.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add wayvnc` (dependencies come along); one version: `apk add wayvnc=<version>` | `apk del wayvnc` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install wayvnc` (dependencies first) | `oss-get remove wayvnc` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-wayvnc && /usr/local/bin/qnx-port-tests/test_wayvnc    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del wayvnc qnx-test-wayvnc
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/wayvnc.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/wayvnc.list
rm var/lib/manual/wayvnc.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild wayvnc` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (32 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild neatvnc aml wayland pixman libxkbcommon jansson libdrm-headers linux-headers-input-codes
```

<details><summary>Full build chain (32)</summary>

[`aml`](../aml/) [`brotli`](../brotli/) [`bzip2`](../bzip2/) [`expat`](../expat/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`gmp`](../gmp/) [`gnutls`](../gnutls/) [`jansson`](../jansson/) [`libdrm-headers`](../libdrm-headers/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libidn2`](../libidn2/) [`libjpeg-turbo`](../libjpeg-turbo/) [`libpng`](../libpng/) [`libtasn1`](../libtasn1/) [`libunistring`](../libunistring/) [`libxkbcommon`](../libxkbcommon/) [`libxml2`](../libxml2/) [`linux-headers-input-codes`](../linux-headers-input-codes/) [`ncurses`](../ncurses/) [`neatvnc`](../neatvnc/) [`nettle`](../nettle/) [`openssl`](../openssl/) [`pixman`](../pixman/) [`python3`](../python3/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`wayland`](../wayland/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b v0.10.2 --recurse-submodules --shallow-submodules \
    https://github.com/any1/wayvnc.git src/wayvnc
```

### 3. Apply the QNX patches

2 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/wayvnc < ports/wayvnc/patches/0001-qnx-drm-fourcc-header-only.patch
patch -p1 -d src/wayvnc < ports/wayvnc/patches/0002-qnx-min-max-macros.patch
```

**[`0001-qnx-drm-fourcc-header-only.patch`](patches/0001-qnx-drm-fourcc-header-only.patch)** — build: use only the DRM format header on QNX

> Without GPU-side screencopy the only thing used from libdrm is
> <libdrm/drm_fourcc.h>, the pixel format codes. On QNX the header comes from
> the libdrm-headers component and no libdrm library is looked up or linked.

Touches: `meson.build`, `qnx/libdrm/drm_fourcc.h` · Upstream status: QNX-specific

**[`0002-qnx-min-max-macros.patch`](patches/0002-qnx-min-max-macros.patch)** — QNX: MIN() and MAX()

> QNX's <sys/param.h> does not define MIN() and MAX(), which the sources
> expect from it; the link failed with an undefined reference to MIN.
> qnx/qnx-compat.h defines them and is included ahead of every source file on
> QNX only.

Touches: `meson.build`, `qnx/qnx-compat.h` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

```bash
meson setup build/$QNX_ARCH/wayvnc src/wayvnc \
      --cross-file $QNX_MESON_DIR/meson-$QNX_ARCH.ini \
      --native-file $QNX_MESON_DIR/meson-native.ini \
      --prefix=/usr/local --buildtype=release --default-library=both \
      -Dscreencopy-dmabuf=disabled \
      -Dpam=disabled \
      -Dman-pages=disabled \
      -Dtests=false
ninja -C build/$QNX_ARCH/wayvnc
DESTDIR=$STAGE ninja -C build/$QNX_ARCH/wayvnc install
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- wayvnc: a VNC server for wlroots-based Wayland compositors (labwc, sway): it captures an output with the screencopy protocol and injects keyboard and pointer input with the virtual-keyboard and virtual-pointer protocols, so a running session can be watched and controlled from any VNC client. wayvncctl controls a running server (outputs, clients, exit).
- - screencopy-dmabuf off: GPU-side capture needs GBM; frames are copied through shared memory; - pam off: user name and password come from the configuration file; - no man pages (scdoc is not a build tool here).

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH wayvnc`.

### 5. What it installs

2 files under `/usr/local`, 2 programs.

```
/usr/local/bin/wayvnc
/usr/local/bin/wayvncctl
```

The complete list is `stage/<arch>/.manifest/wayvnc` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa wayvnc
ls dists/8.0/*/ | grep '^wayvnc-'
```

This writes `wayvnc-<ver>-r0.tar.gz` (run time) and `wayvnc-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add wayvnc
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/wayvnc-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/wayvnc-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_wayvnc`](../../tests/src/) links wayvnc the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-wayvnc`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-wayvnc
/usr/local/bin/qnx-port-tests/test_wayvnc
```

```
== wayvnc ==
  ok   ...
PASS wayvnc
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_wayvnc` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_wayvnc`](../../tests/src/) -- a program linked against wayvnc the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - mkdtemp
   - --version names wayvnc, neatvnc and aml
   - --help lists the options
   - without a compositor: fails
   - labwc up (headless)
   - wayvnc up (control socket present)
   - wayvncctl version answers over the control socket
   - wayvncctl output-list names HEADLESS-1
   - VNC client connected and finished the handshake
   - a desktop size was announced
   - it is the size output-list reports
   - desktop name from --name
   - one complete frame of the output received
   - wayvncctl client-list shows the client from 127.0.0.1
   - pointer and key events: server and compositor still running
   - wayvnc-exit: the server ended with status 0

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | wayvnc 0.10.2-r0 | ✅ PASS | 2026-12-08 | [log](../../tests/logs/8.0.6/aarch64le/wayvnc-0.10.2-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | wayvnc 0.10.2-r0 | ✅ PASS | 2026-12-08 | [log](../../tests/logs/8.0.6/x86_64/wayvnc-0.10.2-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **0.10.2**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add wayvnc=<version>`), sources in `ported/wayvnc/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates wayvnc`; port one with `scripts/port-update wayvnc`.

<details><summary>recipe.sh</summary>

```bash
# wayvnc: a VNC server for wlroots-based Wayland compositors (labwc, sway):
# it captures an output with the screencopy protocol and injects keyboard and
# pointer input with the virtual-keyboard and virtual-pointer protocols, so a
# running session can be watched and controlled from any VNC client. wayvncctl
# controls a running server (outputs, clients, exit).
VERSION=0.10.2; GIT=https://github.com/any1/wayvnc.git; REF=v0.10.2
DEPS="neatvnc aml wayland pixman libxkbcommon jansson libdrm-headers linux-headers-input-codes"
BUILDSYS=meson
# - screencopy-dmabuf off: GPU-side capture needs GBM; frames are copied
#   through shared memory;
# - pam off: user name and password come from the configuration file;
# - no man pages (scdoc is not a build tool here).
MESON_ARGS_EXTRA=( -Dscreencopy-dmabuf=disabled -Dpam=disabled
                   -Dman-pages=disabled -Dtests=false )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
