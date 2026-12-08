# libepoxy 1.5.10

> Library for managing OpenGL, EGL and GLX function pointers

**🟡 Runtime-standalone** — Needs other components **to build** (listed below), but what it installs runs on the target **on its own**.

| | |
|---|---|
| Upstream | https://github.com/anholt/libepoxy.git (tag `1.5.10`) |
| Build system | Meson |
| QNX patches | 1 |
| Build dependencies | [`libx11`](../libx11/) |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_libepoxy`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `libepoxy` (programs, shared libraries, run-time data) and `libepoxy-dev` (headers, pkg-config/CMake files, static libraries; needs `libepoxy`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`libepoxy`](https://openqnx.github.io/oss/package/x86_64/libepoxy.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libepoxy.html)) · [`libepoxy-dev`](https://openqnx.github.io/oss/package/x86_64/libepoxy-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libepoxy-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add libepoxy` (dependencies come along); one version: `apk add libepoxy=<version>` | `apk del libepoxy` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install libepoxy` (dependencies first) | `oss-get remove libepoxy` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`libepoxy-dev` the same way, by its own name (`apk add libepoxy-dev`, `oss-get install libepoxy-dev`, by hand with its own file and list `libepoxy-dev.list`); remove it before `libepoxy`, which it needs.

```sh
# on the QNX target, as root
apk add libepoxy libepoxy-dev
apk add qnx-test-libepoxy && /usr/local/bin/qnx-port-tests/test_libepoxy    # its on-target test, from tests-8.0.6-<arch>-l
apk del libepoxy libepoxy-dev qnx-test-libepoxy
```

By hand (B-2), from the release `packages-8.0.6-<arch>-l`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-l/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/libepoxy.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/libepoxy.list
rm var/lib/manual/libepoxy.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild libepoxy` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (8 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild libx11
```

<details><summary>Full build chain (8)</summary>

[`libx11`](../libx11/) [`libxau`](../libxau/) [`libxcb`](../libxcb/) [`libxdmcp`](../libxdmcp/) [`pthread-stubs`](../pthread-stubs/) [`xcb-proto`](../xcb-proto/) [`xorgproto`](../xorgproto/) [`xtrans`](../xtrans/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b 1.5.10 --recurse-submodules --shallow-submodules \
    https://github.com/anholt/libepoxy.git src/libepoxy
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/libepoxy < ports/libepoxy/patches/0001-qnx-gles-library-names.patch
```

**[`0001-qnx-gles-library-names.patch`](patches/0001-qnx-gles-library-names.patch)** — QNX: dlopen QNX's GLES library names (libGLESv2.so.1)

> libepoxy dlopen()s the GLES 2 library by its Linux soname, libGLESv2.so.2.
> QNX's GLES 2 library (Screen EGL, the SDP's usr/lib) is libGLESv2.so.1, so
> every GTK 4 program that made a GL context on QNX aborted with
> "Couldn't open libGLESv2.so.2: Library cannot be found". Use QNX's names
> on __QNX__; libEGL.so.1 was already right. GLES 1 keeps libGLESv1_CM.so.1
> (the SDP 8 ships none) and desktop GL keeps its names, which simply do not
> load, as on any EGL-only system.

Touches: `src/dispatch_common.c` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

```bash
meson setup build/$QNX_ARCH/libepoxy src/libepoxy \
      --cross-file $QNX_MESON_DIR/meson-$QNX_ARCH.ini \
      --native-file $QNX_MESON_DIR/meson-native.ini \
      --prefix=/usr/local --buildtype=release --default-library=both \
      -Dglx=yes \
      -Degl=yes \
      -Dx11=true \
      -Dtests=false \
      -Ddocs=false
ninja -C build/$QNX_ARCH/libepoxy
DESTDIR=$STAGE ninja -C build/$QNX_ARCH/libepoxy install
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- EGL dispatch for QNX's Screen EGL, plus GLX dispatch.  GLX was off at first ("QNX has no X11"), but GTK3's X11 backend -- needed by Thunar -- includes <epoxy/glx.h> unconditionally.  Building it needs only the X11 headers: epoxy dlopens libGL on first use, and GTK asks through epoxy_has_glx(), which loads with exit_on_fail=false and simply answers false when there is no libGL (dispatch_glx.c).  No GL implementation is built or linked here.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH libepoxy`.

### 5. What it installs

12 files under `/usr/local`: 3 shared-library entries, 7 headers.

```
/usr/local/lib/libepoxy.so
/usr/local/lib/libepoxy.so.0
/usr/local/lib/libepoxy.so.0.0.0
```

The complete list is `stage/<arch>/.manifest/libepoxy` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa libepoxy
ls dists/8.0/*/ | grep '^libepoxy-'
```

This writes `libepoxy-<ver>-r0.tar.gz` (run time) and `libepoxy-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add libepoxy
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/libepoxy-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/libepoxy-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_libepoxy`](../../tests/src/) links libepoxy the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-libepoxy`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-l`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-libepoxy
/usr/local/bin/qnx-port-tests/test_libepoxy
```

```
== libepoxy ==
  ok   ...
PASS libepoxy
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_libepoxy` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_libepoxy`](../../tests/src/) -- a program linked against libepoxy the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - finds a trailing extension
   - finds a middle extension
   - finds a leading extension
   - rejects a prefix of a present name
   - rejects an absent extension
   - rejects against an empty list
   - epoxy asks for QNX's libGLESv2.so.1
   - that library loads on this target

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64 virt (mkqnximage image + SDP runtime libraries) | bundle | – | ✅ PASS | 2026-10-30 | – |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | libepoxy 1.5.10-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/libepoxy-1.5.10-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | libepoxy 1.5.10-r1 | ✅ PASS | 2026-11-03 | [log](../../tests/logs/aarch64le/libepoxy-1.5.10-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libepoxy 1.5.10-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/aarch64le/libepoxy-1.5.10-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libepoxy 1.5.10-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/aarch64le/libepoxy-1.5.10-r1.log) |
| x86_64 | QEMU x86_64 (mkqnximage image + SDP runtime libraries) | bundle | – | ✅ PASS | 2026-10-30 | – |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | libepoxy 1.5.10-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/libepoxy-1.5.10-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | libepoxy 1.5.10-r1 | ✅ PASS | 2026-11-03 | [log](../../tests/logs/x86_64/libepoxy-1.5.10-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libepoxy 1.5.10-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/libepoxy-1.5.10-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libepoxy 1.5.10-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/libepoxy-1.5.10-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.5.10**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add libepoxy=<version>`), sources in `ported/libepoxy/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates libepoxy`; port one with `scripts/port-update libepoxy`.

<details><summary>recipe.sh</summary>

```bash
VERSION=1.5.10; GIT=https://github.com/anholt/libepoxy.git; REF=1.5.10
DEPS="libx11"
BUILDSYS=meson
# EGL dispatch for QNX's Screen EGL, plus GLX dispatch.  GLX was off at first
# ("QNX has no X11"), but GTK3's X11 backend -- needed by Thunar -- includes
# <epoxy/glx.h> unconditionally.  Building it needs only the X11 headers:
# epoxy dlopens libGL on first use, and GTK asks through epoxy_has_glx(), which
# loads with exit_on_fail=false and simply answers false when there is no libGL
# (dispatch_glx.c).  No GL implementation is built or linked here.
MESON_ARGS_EXTRA=( -Dglx=yes -Degl=yes -Dx11=true -Dtests=false -Ddocs=false )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
