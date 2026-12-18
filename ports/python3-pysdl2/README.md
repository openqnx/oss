# python3-pysdl2 0.9.17

> Python bindings for SDL2 (ctypes), with the sdl2.ext convenience layer

**🟡 Runtime-standalone** — Needs other components **to build** (listed below), but what it installs runs on the target **on its own**.

| | |
|---|---|
| Upstream | https://files.pythonhosted.org/packages/d7/ff/8704d84ad4d25f0a7bf7912504f64575e432e8d57dfba2fe35f5b2db7e04/pysdl2-0.9.17.tar.gz |
| SHA-256 | `48c6ef01a4eb123db5f7e46e1a1b565675755b07e615f3fe20a623c94735b52b` |
| Build system | custom (see recipe) |
| QNX patches | 1 |
| Build dependencies | [`python3`](../python3/) [`sdl2`](../sdl2/) |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_python3_pysdl2`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `python3-pysdl2`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`python3-pysdl2`](https://openqnx.github.io/oss/package/x86_64/python3-pysdl2.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/python3-pysdl2.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add python3-pysdl2` (dependencies come along); one version: `apk add python3-pysdl2=<version>` | `apk del python3-pysdl2` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install python3-pysdl2` (dependencies first) | `oss-get remove python3-pysdl2` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-python3-pysdl2 && /usr/local/bin/qnx-port-tests/test_python3_pysdl2    # its on-target test, from tests-8.0.6-<arch>-p
apk del python3-pysdl2 qnx-test-python3-pysdl2
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/python3-pysdl2.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/python3-pysdl2.list
rm var/lib/manual/python3-pysdl2.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild python3-pysdl2` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (16 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild python3 sdl2
```

<details><summary>Full build chain (16)</summary>

[`bzip2`](../bzip2/) [`expat`](../expat/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libunistring`](../libunistring/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`python3`](../python3/) [`readline`](../readline/) [`sdl2`](../sdl2/) [`sqlite`](../sqlite/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
URL=https://files.pythonhosted.org/packages/d7/ff/8704d84ad4d25f0a7bf7912504f64575e432e8d57dfba2fe35f5b2db7e04/pysdl2-0.9.17.tar.gz
mkdir -p dist src/python3-pysdl2
curl -fL -o dist/$(basename $URL) $URL
echo "48c6ef01a4eb123db5f7e46e1a1b565675755b07e615f3fe20a623c94735b52b  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/python3-pysdl2 --strip-components=1
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/python3-pysdl2 < ports/python3-pysdl2/patches/0001-qnx-load-sdl2-by-soname.patch
```

**[`0001-qnx-load-sdl2-by-soname.patch`](patches/0001-qnx-load-sdl2-by-soname.patch)** — Find the SDL2 libraries through the runtime loader on QNX.

> PySDL2 locates libSDL2 (and SDL2_image, _mixer, _ttf, _gfx) with
> ctypes.util.find_library(), which asks ldconfig, gcc or ld. A QNX target
> has none of them, so "import sdl2" stopped with "could not find any
> library for SDL2 (PYSDL2_DLL_PATH: unset)" although the library is
> installed. QNX's runtime loader finds a library by its file name on its
> search path: when find_library() returned nothing, the names
> lib<name>.so.0 and lib<name>.so are tried for each name PySDL2 knows the
> library by (libSDL2-2.0.so.0 is SDL2's soname), and those that load are
> used. PYSDL2_DLL_PATH still takes precedence.

Touches: `sdl2/dll.py` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/python3-pysdl2; B=build/$QNX_ARCH/python3-pysdl2; mkdir -p $B
```

```bash
do_build() { qnx_py_wheel_pure; }
```

```bash
do_install() { qnx_py_install; }
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- PySDL2: Python bindings for SDL2 written with ctypes (the sdl2 package: the SDL2 API as it is in C, also SDL2_image, SDL2_mixer, SDL2_ttf and SDL2_gfx when those libraries are installed) and sdl2.ext, a more Pythonic layer on top (windows, renderers, sprites, colours, pixel access). Pure Python: nothing is compiled, the SDL2 library is opened at import time. Built from the source distribution (scripts/lib/pywheel.sh), which takes the patch. Patch 0001: the libraries are opened by their file names when ctypes.util.find_library() finds nothing, which it never does on QNX (no ldconfig, no compiler on the target).
- Python modules are imported, not linked; libSDL2 is dlopen()ed.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH python3-pysdl2`.

### 5. What it installs

193 files under `/usr/local`.

The complete list is `stage/<arch>/.manifest/python3-pysdl2` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa python3-pysdl2
ls dists/8.0/*/ | grep '^python3-pysdl2-'
```

This writes `python3-pysdl2-<ver>-r0.tar.gz` (run time) and `python3-pysdl2-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add python3-pysdl2
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/python3-pysdl2-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/python3-pysdl2-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_python3_pysdl2`](../../tests/src/) links python3-pysdl2 the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-python3-pysdl2`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-p`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-python3-pysdl2
/usr/local/bin/qnx-port-tests/test_python3_pysdl2
```

```
== python3-pysdl2 ==
  ok   ...
PASS python3-pysdl2
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_python3_pysdl2` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_python3_pysdl2`](../../tests/src/) -- a program linked against python3-pysdl2 the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - PySDL2 0.9.17
   - libSDL2 loaded without PYSDL2_DLL_PATH; SDL_GetVersion: ….….…
   - SDL_Init(VIDEO | TIMER)
   - the video driver is …
   - a 16x8 ARGB8888 surface: pitch 64, 4 bytes per pixel
   - SDL_MapRGBA: 0x%08X and 0x%08X
   - SDL_FillRect: all, then the rectangle (2,1) 3x2
   - pixels outside the rectangle keep the first colour
   - pixels inside it have the second
   - 6 of the 128 pixels changed (…)
   - SDL_GetRGBA: AA BB CC, alpha 80
   - converted to RGB24 (3 bytes per pixel)
   - its bytes: AA BB CC at (2,1), 12 34 56 at (0,0)
   - SDL_LoadBMP: 16x8
   - all 128 pixels of the loaded picture are the saved ones
   - SDL_CreateWindow (hidden, 64x48)
   - its size and title read back
   - its surface is filled and updated
   - a user event with code 4242 comes back from SDL_PollEvent
   - SDL_Delay(60): SDL_GetTicks advanced by … ms
   - sdl2.ext.Color(255, 128, 0): alpha 255
   - sdl2.ext.fill and PixelView: view[y][x] reads the pixels

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-pysdl2 0.9.17-r0 | ✅ PASS | 2026-12-11 | [log](../../tests/logs/8.0.6/aarch64le/python3-pysdl2-0.9.17-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-pysdl2 0.9.17-r0 | ✅ PASS | 2026-12-10 | [log](../../tests/logs/8.0.6/x86_64/python3-pysdl2-0.9.17-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **0.9.17**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add python3-pysdl2=<version>`), sources in `ported/python3-pysdl2/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates python3-pysdl2`; port one with `scripts/port-update python3-pysdl2`.

<details><summary>recipe.sh</summary>

```bash
# PySDL2: Python bindings for SDL2 written with ctypes (the sdl2 package:
# the SDL2 API as it is in C, also SDL2_image, SDL2_mixer, SDL2_ttf and
# SDL2_gfx when those libraries are installed) and sdl2.ext, a more Pythonic
# layer on top (windows, renderers, sprites, colours, pixel access).
# Pure Python: nothing is compiled, the SDL2 library is opened at import
# time. Built from the source distribution (scripts/lib/pywheel.sh), which
# takes the patch. Patch 0001: the libraries are opened by their file names
# when ctypes.util.find_library() finds nothing, which it never does on QNX
# (no ldconfig, no compiler on the target).
VERSION=0.9.17
TARBALL=https://files.pythonhosted.org/packages/d7/ff/8704d84ad4d25f0a7bf7912504f64575e432e8d57dfba2fe35f5b2db7e04/pysdl2-0.9.17.tar.gz
SHA256=48c6ef01a4eb123db5f7e46e1a1b565675755b07e615f3fe20a623c94735b52b
DEPS="python3 sdl2"
# Python modules are imported, not linked; libSDL2 is dlopen()ed.
RUNTIME_DEPS="python3 sdl2"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_sdist; }
do_build() { qnx_py_wheel_pure; }
do_install() { qnx_py_install; }
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
