# ogre-next 2.3.3

> OGRE-Next 2.3: 3D rendering engine (HLMS PBS/Unlit, compositor, overlays) with the headless EGL OpenGL 3+ render system

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/OGRECave/ogre-next.git (tag `v2.3.3`) |
| Build system | CMake |
| QNX patches | 8 |
| Build dependencies | [`mesa`](../mesa/) [`freetype`](../freetype/) [`zlib`](../zlib/) [`rapidjson`](../rapidjson/) [`freeimage`](../freeimage/) |
| Run-time dependencies | [`freeimage`](../freeimage/) [`freetype`](../freetype/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_ogre_next`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `ogre-next` (programs, shared libraries, run-time data) and `ogre-next-dev` (headers, pkg-config/CMake files, static libraries; needs `ogre-next`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`ogre-next`](https://openqnx.github.io/oss/package/x86_64/ogre-next.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/ogre-next.html)) · [`ogre-next-dev`](https://openqnx.github.io/oss/package/x86_64/ogre-next-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/ogre-next-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add ogre-next` (dependencies come along); one version: `apk add ogre-next=<version>` | `apk del ogre-next` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install ogre-next` (dependencies first) | `oss-get remove ogre-next` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`ogre-next-dev` the same way, by its own name (`apk add ogre-next-dev`, `oss-get install ogre-next-dev`, by hand with its own file and list `ogre-next-dev.list`); remove it before `ogre-next`, which it needs.

```sh
# on the QNX target, as root
apk add ogre-next ogre-next-dev
apk add qnx-test-ogre-next && /usr/local/bin/qnx-port-tests/test_ogre_next    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del ogre-next ogre-next-dev qnx-test-ogre-next
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/ogre-next.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/ogre-next.list
rm var/lib/manual/ogre-next.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild ogre-next` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (25 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild mesa freetype zlib rapidjson freeimage
```

<details><summary>Full build chain (25)</summary>

[`brotli`](../brotli/) [`bzip2`](../bzip2/) [`expat`](../expat/) [`freeimage`](../freeimage/) [`freetype`](../freetype/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libpng`](../libpng/) [`libunistring`](../libunistring/) [`libxml2`](../libxml2/) [`llvm`](../llvm/) [`mesa`](../mesa/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`python3`](../python3/) [`rapidjson`](../rapidjson/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`wayland`](../wayland/) [`wayland-protocols`](../wayland-protocols/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b v2.3.3 --recurse-submodules --shallow-submodules \
    https://github.com/OGRECave/ogre-next.git src/ogre-next
```

### 3. Apply the QNX patches

8 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/ogre-next < ports/ogre-next/patches/0001-no-x11-search.patch
patch -p1 -d src/ogre-next < ports/ogre-next/patches/0002-timer-includes.patch
patch -p1 -d src/ogre-next < ports/ogre-next/patches/0003-no-x11-window-events.patch
patch -p1 -d src/ogre-next < ports/ogre-next/patches/0004-neon-booleanmask-include.patch
patch -p1 -d src/ogre-next < ports/ogre-next/patches/0005-std-random.patch
patch -p1 -d src/ogre-next < ports/ogre-next/patches/0006-neon-gcc-casts.patch
patch -p1 -d src/ogre-next < ports/ogre-next/patches/0007-qcc-plugin-names.patch
patch -p1 -d src/ogre-next < ports/ogre-next/patches/0008-no-x11-install-glx-headers.patch
```

**[`0001-no-x11-search.patch`](patches/0001-no-x11-search.patch)** — Do not look for X11 when OGRE_CONFIG_UNIX_NO_X11 is on.

> OGRE_CONFIG_UNIX_NO_X11 ("avoid X11 dependencies") builds the OpenGL 3+
> render system with EGL only and takes every GL entry point from
> eglGetProcAddress, but CMake/Dependencies.cmake still looks for X11, Xt and
> Xaw on every Unix and marks all three REQUIRED, so the configure step stops
> with "The following REQUIRED packages could NOT be located" wherever the X11
> client libraries are not installed. QNX has no X server or X11 libraries of
> its own, and this headless build must not need them. Nothing is built
> against X11 when OGRE_CONFIG_UNIX_NO_X11 is on (it switches off the GLX
> windowing and the XCB Vulkan window), so skip the X11 search in that case.
> The option is given on the command line, so it is set when Dependencies.cmake
> runs. (Upstream master still has the unconditional search.)

Touches: `CMake/Dependencies.cmake` · Upstream status: Pending (not QNX-specific: any Unix without the X11 libraries)

**[`0002-timer-includes.patch`](patches/0002-timer-includes.patch)** — Include <sys/time.h> and <time.h> in the GLX timer header.

> OgrePlatform.h has no QNX case, so QNX builds as OGRE_PLATFORM_LINUX and
> OgreMain uses the GLX timer, whose header declares "struct timeval start;"
> and a clock_t member but includes only OgrePrerequisites.h. On Linux,
> glibc's headers bring in struct timeval through other includes; QNX's do
> not, so "struct timeval" names a new, incomplete Ogre::timeval and OgreMain
> does not compile ("field 'start' has incomplete type 'Ogre::timeval'").
> Include <sys/time.h> (struct timeval) and <time.h> (clock_t) where they are
> used. Harmless everywhere.

Touches: `OgreMain/include/GLX/OgreTimerImp.h` · Upstream status: Pending (missing includes, not QNX-specific)

**[`0003-no-x11-window-events.patch`](patches/0003-no-x11-window-events.patch)** — With OGRE_CONFIG_UNIX_NO_X11, build the window event utilities without X11/XCB.

> OgreWindowEventUtilities.cpp includes <xcb/xcb.h> and <X11/Xlib.h> and
> defines its X11/XCB event handlers (GLXProc, XcbProc) and the XCB window
> map on every Linux/FreeBSD build, although the only code that uses them,
> the X11 message pump, is already left out when OGRE_CONFIG_UNIX_NO_X11 is
> set. A build with OGRE_CONFIG_UNIX_NO_X11 therefore still needs the X11 and
> XCB headers. QNX (which OGRE builds as Linux) has neither. Leave those
> blocks out too when OGRE_CONFIG_UNIX_NO_X11 is defined (OgreBuildSettings.h);
> no function from X11 or XCB is called in them, so nothing else changes.

Touches: `OgreMain/src/OgreWindowEventUtilities.cpp` · Upstream status: Pending (not QNX-specific: any Unix without X11 headers)

**[`0004-neon-booleanmask-include.patch`](patches/0004-neon-booleanmask-include.patch)** — Include the array math library from the NEON BooleanMask header (as upstream now does).

> The NEON BooleanMask4 (OgreBooleanMask.inl) calls vmovemaskq_u32, which is
> defined in OgreMathlibNEON.h, but the NEON OgreBooleanMask.h does not
> include it; files that include OgreBooleanMask.h before the math library
> (the Vct voxelizer in HlmsPbs) stop with "'vmovemaskq_u32' was not declared
> in this scope" on aarch64. Upstream master's OgreBooleanMaskNEON.h includes
> Math/Array/OgreMathlib.h; do the same here.

Touches: `OgreMain/include/Math/Array/NEON/Single/OgreBooleanMask.h` · Upstream status: Backport (upstream master includes Math/Array/OgreMathlib.h there)

**[`0005-std-random.patch`](patches/0005-std-random.patch)** — Use C++11 <random> (std::mt19937) instead of <tr1/random>, as upstream now does.

> The Instant Radiosity code (HlmsPbs component) includes <tr1/random> and
> uses std::tr1::mt19937 on every platform it does not list (MSVC, Android,
> Apple, FreeBSD) -- that is, on Linux and on QNX, which OGRE builds as Linux.
> <tr1/random> is a libstdc++ extension; QNX's C++ library (LLVM libc++) has
> no tr1 headers, so HlmsPbs does not compile ("tr1/random: No such file or
> directory"). std::mt19937 from <random> is the same generator (C++11), and
> upstream ogre-next now uses it unconditionally. Do the same here.

Touches: `Components/Hlms/Pbs/src/InstantRadiosity/OgreInstantRadiosity.cpp` · Upstream status: Backport (upstream master uses <random> unconditionally)

**[`0006-neon-gcc-casts.patch`](patches/0006-neon-gcc-casts.patch)** — Explicit NEON vector casts where OGRE relied on clang's lax conversions (GCC aarch64).

> OGRE's NEON code passes vectors of one lane type where another is expected
> and relies on the compiler to bit-cast them: MathlibNEON::Sqrt gives
> float32x4_t to vtstq_u32 (uint32x4_t), and two masks are built as
> CastIntToReal( Mathlib::SetAll( ... ) ) -- an int32x4_t (ArrayInt) stored in
> a uint32x4_t (ArrayMaskR) -- in OgreDefaultSceneQueries.cpp and
> OgreMovableObject.cpp. Clang accepts such lax vector conversions; GCC, the
> QNX compiler for aarch64le, does not ("cannot convert 'float32x4_t' to
> 'uint32x4_t'", "cannot convert 'Ogre::ArrayInt' to 'Ogre::ArrayMaskR'"),
> and its -flax-vector-conversions does not cover the float/integer case
> either. Upstream master still has all three. Make the casts explicit:
> vreinterpretq_u32_f32 for the Sqrt test, and a CastIntToMaskR(x) macro next
> to CastIntToReal in OgreArrayConfig.h -- vreinterpretq_u32_s32 on NEON, the
> same _mm_castsi128_ps as CastIntToReal on SSE2, (x) for the C path -- used
> at the two mask sites. Every lane keeps its bits, so the results are the
> same; x86 builds compile to exactly what they did before.

Touches: `OgreMain/include/Math/Array/NEON/Single/OgreMathlibNEON.h`, `OgreMain/include/Math/Array/OgreArrayConfig.h`, `OgreMain/src/OgreDefaultSceneQueries.cpp`, `OgreMain/src/OgreMovableObject.cpp` · Upstream status: Pending (GCC on aarch64, not QNX-specific)

**[`0007-qcc-plugin-names.patch`](patches/0007-qcc-plugin-names.patch)** — Name the OGRE plugins without the lib prefix with QNX's compiler (QCC), as with GCC.

> OGRE builds its plugins (RenderSystem_GL3Plus, RenderSystem_NULL,
> Plugin_ParticleFX) without the "lib" prefix on Unix, and every program
> loads them by that name (Root::loadPlugin("RenderSystem_GL3Plus"), as
> gz-rendering's ogre2 engine does, adding only ".so"). The prefix is dropped
> only when CMake identifies the compiler as GNU or Clang; CMake identifies
> QNX's compiler driver (qcc/q++, which runs GCC) as "QCC", so the plugins
> were installed as libRenderSystem_GL3Plus.so etc. and could not be loaded
> by name. Treat QCC like GCC there.

Touches: `CMake/Utils/OgreConfigTargets.cmake` · Upstream status: QNX-specific

**[`0008-no-x11-install-glx-headers.patch`](patches/0008-no-x11-install-glx-headers.patch)** — With OGRE_CONFIG_UNIX_NO_X11, install GLX/OgreTimerImp.h and OgreErrorDialogImp.h.

> With OGRE_CONFIG_UNIX_NO_X11, OgreMain's CMakeLists lists the platform
> headers to install as include/GLX/OgreTimer.h and OgreErrorDialog.h, which
> do not exist (the files are OgreTimerImp.h and OgreErrorDialogImp.h), plus
> a source file, and installs them to include/OGRE-Next/ instead of
> include/OGRE-Next/GLX/. So the installed OgreTimer.h includes
> "GLX/OgreTimerImp.h" that was never installed, and every program built
> against the installed OGRE (gz-rendering's ogre2 engine) stops with
> "GLX/OgreTimerImp.h: No such file or directory". OgreMain itself builds
> from the source tree and does not notice. Install the two Imp headers to
> include/OGRE-Next/GLX as the X11 build does. (Upstream master has the same
> lines.)

Touches: `OgreMain/CMakeLists.txt` · Upstream status: Pending (not QNX-specific: any OGRE_CONFIG_UNIX_NO_X11 install)

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/ogre-next -B build/$QNX_ARCH/ogre-next -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DOGRE_USE_NEW_PROJECT_NAME=ON \
      -DOGRE_STATIC=OFF \
      -DOGRE_BUILD_SAMPLES2=OFF \
      -DOGRE_BUILD_TESTS=OFF \
      -DOGRE_BUILD_TOOLS=ON \
      -DOGRE_BUILD_RENDERSYSTEM_GL3PLUS=ON \
      -DOGRE_BUILD_RENDERSYSTEM_VULKAN=OFF \
      -DOGRE_BUILD_RENDERSYSTEM_GLES2=OFF \
      -DOGRE_CONFIG_UNIX_NO_X11=ON \
      -DOGRE_GLSUPPORT_USE_GLX=OFF \
      -DOGRE_GLSUPPORT_USE_EGL_HEADLESS=ON \
      -DOGRE_BUILD_COMPONENT_PLANAR_REFLECTIONS=ON \
      -DOGRE_BUILD_COMPONENT_OVERLAY=ON \
      -DOGRE_BUILD_COMPONENT_HLMS_PBS=ON \
      -DOGRE_BUILD_COMPONENT_HLMS_UNLIT=ON \
      -DOGRE_CONFIG_ENABLE_FREEIMAGE=ON \
      -DOGRE_CONFIG_ENABLE_JSON=ON \
      -DOGRE_INSTALL_SAMPLES=OFF \
      -DOGRE_INSTALL_DOCS=OFF \
      -DOGRE_BUILD_DOCS=OFF \
      -DOpenGL_GL_PREFERENCE=LEGACY \
      -DOPENGL_gl_LIBRARY="$STAGE_SYSROOT$PREFIX/opt/mesa/lib/libEGL_mesa.so" \
      -DOPENGL_INCLUDE_DIR="$STAGE_SYSROOT$PREFIX/opt/mesa/include" \
      -DEGL_egl_LIBRARY="$STAGE_SYSROOT$PREFIX/opt/mesa/lib/libEGL_mesa.so" \
      -DEGL_INCLUDE_DIR="$STAGE_SYSROOT$PREFIX/opt/mesa/include" \
      -DCMAKE_INSTALL_RPATH="$PREFIX/opt/mesa/lib" \
      -DCMAKE_SKIP_INSTALL_RPATH=OFF
cmake --build build/$QNX_ARCH/ogre-next -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/ogre-next
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- ogre-next: OGRE-Next 2.3, the 3D engine gz-rendering's default "ogre2" render engine is built on -- the scene manager with HLMS materials (PBS, Unlit), compositor, overlays, planar reflections, mesh LOD, the ParticleFX plugin and the command-line mesh tool (OgreMeshTool) -- with the OpenGL 3+ render system in its headless EGL form (pbuffers, no window system).
- The package needs Mesa at run time (RenderSystem_GL3Plus needs libEGL_mesa.so.1), and has to say so: Mesa's libraries are under its private prefix, which no package provides by library name, so the dependency is not found from the libraries the way the others are.
- QNX has no desktop OpenGL of its own (the SDP's EGL gives OpenGL ES only): the GL3+ render system runs on Mesa (ports/mesa: OpenGL 4.6 core on llvmpipe, under /usr/local/opt/mesa), through EGL. OGRE_CONFIG_UNIX_NO_X11 makes OGRE take every GL entry point from eglGetProcAddress (no libGL, which Mesa without GLX does not have) and OGRE_GLSUPPORT_USE_EGL_HEADLESS selects the EGL device/pbuffer windowing. FindOpenGL is pointed at Mesa's libEGL and headers (the "legacy" libGL variables: that library is what the render system needs at run time), and the libraries carry Mesa's library directory as run path -- Mesa is never on the default library path, a program opts in. OGRE_USE_NEW_PROJECT_NAME: libOgreNext*.so, include/OGRE-Next, OGRE-Next.pc (as Linux distributions package 2.3), so nothing clashes with the OGRE 1.12 that RViz carries (libOgreMain.so.1.12). No samples, unit tests, Vulkan or GLES render systems.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH ogre-next`.

### 5. What it installs

769 files under `/usr/local`: 14 shared-library entries, 2 programs, 731 headers.

```
/usr/local/lib/libOgreNextHlmsPbs.so
/usr/local/lib/libOgreNextHlmsPbs.so.2.3.3
/usr/local/lib/libOgreNextHlmsUnlit.so
/usr/local/lib/libOgreNextHlmsUnlit.so.2.3.3
/usr/local/lib/libOgreNextMain.so
/usr/local/lib/libOgreNextMain.so.2.3.3
/usr/local/lib/libOgreNextMeshLodGenerator.so
/usr/local/lib/libOgreNextMeshLodGenerator.so.2.3.3
/usr/local/lib/libOgreNextOverlay.so
/usr/local/lib/libOgreNextOverlay.so.2.3.3
/usr/local/lib/libOgreNextPlanarReflections.so
/usr/local/lib/libOgreNextPlanarReflections.so.2.3.3
/usr/local/lib/libOgreNextSceneFormat.so
/usr/local/lib/libOgreNextSceneFormat.so.2.3.3
/usr/local/bin/OgreCmgenToCubemap
/usr/local/bin/OgreMeshTool
```

The complete list is `stage/<arch>/.manifest/ogre-next` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa ogre-next
ls dists/8.0/*/ | grep '^ogre-next-'
```

This writes `ogre-next-<ver>-r0.tar.gz` (run time) and `ogre-next-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add ogre-next
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/ogre-next-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/ogre-next-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_ogre_next`](../../tests/src/) links ogre-next the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-ogre-next`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-ogre-next
/usr/local/bin/qnx-port-tests/test_ogre_next
```

```
== ogre-next ==
  ok   ...
PASS ogre-next
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_ogre_next` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_ogre_next`](../../tests/src/) -- a program linked against ogre-next the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - ToAngleAxis: 90 deg about +Y
   - Matrix4 inverse maps it back
   - determinant of a scale-2 transform: 8
   - Ray from z=10 hits the unit box at distance 9
   - Ray meets the plane z=0 at distance 10, at the origin
   - a ray beside the box misses it
   - Degree/Radian: 180 deg = pi
   - cross product X x Y = Z; |(3,4,0)| = 5
   - StringConverter::parseVector3(\"1.5 -2 3\")
   - StringConverter toString / parseInt / parseBool
   - IdString: same text same id, other text other id
   - NULL window 64x48
   - createSceneManager(ST_GENERIC)
   - derived scale 2
   - camera at z=10 looking at the origin: direction -Z
   - frustum: the unit box at the origin is visible
   - frustum: a box behind the camera is culled
   - frustum: a box 50 units to the left (half width 10 at that depth) is culled
   - frustum: a box beyond the far plane is culled
   - viewport ray through the centre meets z=0 at the origin
   - renderOneFrame with the NULL render system
   - Image2::save writes a PNG (FreeImage codec)
   - the PNG read back: 4x2, every pixel the same
   - RenderSystem_GL3Plus loaded (OpenGL 3+ Rendering Subsystem)
   - headless EGL window (pbuffer) created
   - ... and 4 more

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ogre-next 2.3.3-r0 | ✅ PASS | 2026-12-15 | [log](../../tests/logs/8.0.6/aarch64le/ogre-next-2.3.3-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ogre-next 2.3.3-r1 | ✅ PASS | 2026-12-15 | [log](../../tests/logs/8.0.6/aarch64le/ogre-next-2.3.3-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ogre-next 2.3.3-r1 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/aarch64le/ogre-next-2.3.3-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ogre-next 2.3.3-r0 | ✅ PASS | 2026-12-15 | [log](../../tests/logs/8.0.6/x86_64/ogre-next-2.3.3-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ogre-next 2.3.3-r1 | ✅ PASS | 2026-12-15 | [log](../../tests/logs/8.0.6/x86_64/ogre-next-2.3.3-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ogre-next 2.3.3-r1 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/x86_64/ogre-next-2.3.3-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **2.3.3**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add ogre-next=<version>`), sources in `ported/ogre-next/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates ogre-next`; port one with `scripts/port-update ogre-next`.

<details><summary>recipe.sh</summary>

```bash
# ogre-next: OGRE-Next 2.3, the 3D engine gz-rendering's default "ogre2"
# render engine is built on -- the scene manager with HLMS materials (PBS,
# Unlit), compositor, overlays, planar reflections, mesh LOD, the ParticleFX
# plugin and the command-line mesh tool (OgreMeshTool) -- with the OpenGL 3+
# render system in its headless EGL form (pbuffers, no window system).
VERSION=2.3.3; GIT=https://github.com/OGRECave/ogre-next.git; REF=v2.3.3
DEPS="mesa freetype zlib rapidjson freeimage"
# The package needs Mesa at run time (RenderSystem_GL3Plus needs
# libEGL_mesa.so.1), and has to say so: Mesa's libraries are under its
# private prefix, which no package provides by library name, so the
# dependency is not found from the libraries the way the others are.
RUNTIME_DEPS="mesa"
# QNX has no desktop OpenGL of its own (the SDP's EGL gives OpenGL ES only):
# the GL3+ render system runs on Mesa (ports/mesa: OpenGL 4.6 core on
# llvmpipe, under /usr/local/opt/mesa), through EGL. OGRE_CONFIG_UNIX_NO_X11
# makes OGRE take every GL entry point from eglGetProcAddress (no libGL, which
# Mesa without GLX does not have) and OGRE_GLSUPPORT_USE_EGL_HEADLESS selects
# the EGL device/pbuffer windowing. FindOpenGL is pointed at Mesa's libEGL and
# headers (the "legacy" libGL variables: that library is what the render
# system needs at run time), and the libraries carry Mesa's library
# directory as run path -- Mesa is never on the default library path, a
# program opts in.
# OGRE_USE_NEW_PROJECT_NAME: libOgreNext*.so, include/OGRE-Next, OGRE-Next.pc
# (as Linux distributions package 2.3), so nothing clashes with the OGRE 1.12
# that RViz carries (libOgreMain.so.1.12).
# No samples, unit tests, Vulkan or GLES render systems.
CMAKE_ARGS_EXTRA=( -DOGRE_USE_NEW_PROJECT_NAME=ON -DOGRE_STATIC=OFF
  -DOGRE_BUILD_SAMPLES2=OFF -DOGRE_BUILD_TESTS=OFF -DOGRE_BUILD_TOOLS=ON
  -DOGRE_BUILD_RENDERSYSTEM_GL3PLUS=ON -DOGRE_BUILD_RENDERSYSTEM_VULKAN=OFF -DOGRE_BUILD_RENDERSYSTEM_GLES2=OFF
  -DOGRE_CONFIG_UNIX_NO_X11=ON -DOGRE_GLSUPPORT_USE_GLX=OFF -DOGRE_GLSUPPORT_USE_EGL_HEADLESS=ON
  -DOGRE_BUILD_COMPONENT_PLANAR_REFLECTIONS=ON -DOGRE_BUILD_COMPONENT_OVERLAY=ON
  -DOGRE_BUILD_COMPONENT_HLMS_PBS=ON -DOGRE_BUILD_COMPONENT_HLMS_UNLIT=ON
  -DOGRE_CONFIG_ENABLE_FREEIMAGE=ON -DOGRE_CONFIG_ENABLE_JSON=ON
  -DOGRE_INSTALL_SAMPLES=OFF -DOGRE_INSTALL_DOCS=OFF -DOGRE_BUILD_DOCS=OFF
  -DOpenGL_GL_PREFERENCE=LEGACY
  -DOPENGL_gl_LIBRARY="$STAGE_SYSROOT$PREFIX/opt/mesa/lib/libEGL_mesa.so"
  -DOPENGL_INCLUDE_DIR="$STAGE_SYSROOT$PREFIX/opt/mesa/include"
  -DEGL_egl_LIBRARY="$STAGE_SYSROOT$PREFIX/opt/mesa/lib/libEGL_mesa.so"
  -DEGL_INCLUDE_DIR="$STAGE_SYSROOT$PREFIX/opt/mesa/include"
  -DCMAKE_INSTALL_RPATH="$PREFIX/opt/mesa/lib" -DCMAKE_SKIP_INSTALL_RPATH=OFF )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
