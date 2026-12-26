# gz-physics 9.6.1

> Gazebo physics: feature-based physics plugin API with the TPE, Bullet and Bullet Featherstone engine plugins

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/gazebosim/gz-physics.git (tag `gz-physics9_9.6.1`) |
| Build system | CMake |
| QNX patches | 0 |
| Build dependencies | [`gz-cmake`](../gz-cmake/) [`gz-utils`](../gz-utils/) [`gz-math`](../gz-math/) [`gz-plugin`](../gz-plugin/) [`gz-common`](../gz-common/) [`sdformat`](../sdformat/) [`eigen`](../eigen/) [`bullet3`](../bullet3/) [`dartsim`](../dartsim/) |
| Run-time dependencies | [`assimp`](../assimp/) [`bullet3`](../bullet3/) [`dartsim`](../dartsim/) [`fcl`](../fcl/) [`fmt`](../fmt/) [`gz-common`](../gz-common/) [`gz-math`](../gz-math/) [`gz-plugin`](../gz-plugin/) [`gz-utils`](../gz-utils/) [`libccd`](../libccd/) [`libuuid`](../libuuid/) [`octomap`](../octomap/) [`ode`](../ode/) [`sdformat`](../sdformat/) [`spdlog`](../spdlog/) [`tinyxml2`](../tinyxml2/) [`urdfdom`](../urdfdom/) [`zlib`](../zlib/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_gz_physics`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `gz-physics` (programs, shared libraries, run-time data) and `gz-physics-dev` (headers, pkg-config/CMake files, static libraries; needs `gz-physics`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`gz-physics`](https://openqnx.github.io/oss/package/x86_64/gz-physics.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/gz-physics.html)) · [`gz-physics-dev`](https://openqnx.github.io/oss/package/x86_64/gz-physics-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/gz-physics-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add gz-physics` (dependencies come along); one version: `apk add gz-physics=<version>` | `apk del gz-physics` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install gz-physics` (dependencies first) | `oss-get remove gz-physics` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`gz-physics-dev` the same way, by its own name (`apk add gz-physics-dev`, `oss-get install gz-physics-dev`, by hand with its own file and list `gz-physics-dev.list`); remove it before `gz-physics`, which it needs.

```sh
# on the QNX target, as root
apk add gz-physics gz-physics-dev
apk add qnx-test-gz-physics && /usr/local/bin/qnx-port-tests/test_gz_physics    # its on-target test, from tests-8.0.6-<arch>-g
apk del gz-physics gz-physics-dev qnx-test-gz-physics
```

By hand (B-2), from the release `packages-8.0.6-<arch>-g`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-g/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/gz-physics.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/gz-physics.list
rm var/lib/manual/gz-physics.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild gz-physics` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (61 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild gz-cmake gz-utils gz-math gz-plugin gz-common sdformat eigen bullet3 dartsim
```

<details><summary>Full build chain (61)</summary>

[`assimp`](../assimp/) [`brotli`](../brotli/) [`bullet3`](../bullet3/) [`bzip2`](../bzip2/) [`c-ares`](../c-ares/) [`cli11`](../cli11/) [`console_bridge`](../console_bridge/) [`curl`](../curl/) [`dartsim`](../dartsim/) [`dav1d`](../dav1d/) [`eigen`](../eigen/) [`expat`](../expat/) [`fcl`](../fcl/) [`ffmpeg`](../ffmpeg/) [`fmt`](../fmt/) [`gdal`](../gdal/) [`geos`](../geos/) [`gettext`](../gettext/) [`giflib`](../giflib/) [`gz-cmake`](../gz-cmake/) [`gz-common`](../gz-common/) [`gz-math`](../gz-math/) [`gz-plugin`](../gz-plugin/) [`gz-utils`](../gz-utils/) [`json-c`](../json-c/) [`lame`](../lame/) [`libccd`](../libccd/) [`libdeflate`](../libdeflate/) [`libiconv`](../libiconv/) [`libjpeg-turbo`](../libjpeg-turbo/) [`libogg`](../libogg/) [`libpng`](../libpng/) [`libtheora`](../libtheora/) [`libtiff`](../libtiff/) [`libunistring`](../libunistring/) [`libuuid`](../libuuid/) [`libvorbis`](../libvorbis/) [`libvpx`](../libvpx/) [`libwebp`](../libwebp/) [`mpg123`](../mpg123/) [`ncurses`](../ncurses/) [`nghttp2`](../nghttp2/) [`nghttp3`](../nghttp3/) [`ngtcp2`](../ngtcp2/) [`octomap`](../octomap/) [`ode`](../ode/) [`openh264`](../openh264/) [`openssl`](../openssl/) [`opus`](../opus/) [`proj`](../proj/) [`sdformat`](../sdformat/) [`spdlog`](../spdlog/) [`sqlite`](../sqlite/) [`tinyxml2`](../tinyxml2/) [`urdfdom`](../urdfdom/) [`urdfdom_headers`](../urdfdom_headers/) [`x264`](../x264/) [`x265`](../x265/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b gz-physics9_9.6.1 --recurse-submodules --shallow-submodules \
    https://github.com/gazebosim/gz-physics.git src/gz-physics
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/gz-physics; B=build/$QNX_ARCH/gz-physics; mkdir -p $B
```

```bash
do_install() {
  DESTDIR="$STAGE" cmake --install "$B"
  local e="$STAGE$PREFIX/lib/gz-physics-9/engine-plugins" f
  for f in "$e"/libgz-physics-*-plugin.so*; do
    [ -e "$STAGE$PREFIX/lib/$(basename "$f")" ] || continue
    rm -f "$f"; ln -s "../../$(basename "$(readlink -f "$STAGE$PREFIX/lib/$(basename "$f")")")" "$f"
  done
  # The dartsim component's exported target carries DART's include directory
  # as the absolute path it was found at -- the staging tree of the build
  # machine, which a target never has (CMake refuses an imported target with
  # an include directory that does not exist). DART's headers are installed
  # under the same prefix: name it relative to the installed package.
  local t="$STAGE$PREFIX/lib/cmake/gz-physics-dartsim/gz-physics-dartsim-targets.cmake" s
  if [ -f "$t" ]; then
    for s in "$STAGE_SYSROOT" "$(readlink -f "$STAGE_SYSROOT")"; do
      sed -i "s|\"$s$PREFIX/include\"|\"\${_IMPORT_PREFIX}/include\"|g" "$t"
    done
  fi
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- gz-physics: Gazebo's physics abstraction -- a feature-based plugin API (worlds, models, links, joints, shapes, collisions, ...) with engine plugins loaded at run time: TPE (trivial physics engine, kinematics and collision checks only, built in), dartsim (Gazebo's default engine, on this tree's DART), bullet and bullet-featherstone (on this tree's bullet3), plus the sdf, mesh and heightmap feature components.
- dartsim: DART >= 6.10 with its collision-bullet, collision-ode, utils and utils-urdf components (ports/dartsim, 6.20.4); without it gz-cmake would skip the dartsim component and gz-sim's default engine would be missing.
- Upstream installs every engine plugin twice, in lib/ (to link against) and in lib/gz-physics-9/engine-plugins/ (where gz-sim looks for engines): two identical copies of one soname. Keep the lib/ copy and make the engine-plugins entries symbolic links to it, so one file exists. Every link names the library file itself (libgz-physics-<engine>-plugin.so.9.6.1), never lib/'s unversioned name: that one is the link-time name, which the -dev package carries, and engines are looked up by the unversioned name in engine-plugins/ -- with only the runtime package installed the link would lead nowhere and no engine would be found.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH gz-physics`.

### 5. What it installs

221 files under `/usr/local`: 18 shared-library entries, 130 headers.

```
/usr/local/lib/libgz-physics-bullet-featherstone-plugin.so
/usr/local/lib/libgz-physics-bullet-featherstone-plugin.so.9
/usr/local/lib/libgz-physics-bullet-featherstone-plugin.so.9.6.1
/usr/local/lib/libgz-physics-bullet-plugin.so
/usr/local/lib/libgz-physics-bullet-plugin.so.9
/usr/local/lib/libgz-physics-bullet-plugin.so.9.6.1
/usr/local/lib/libgz-physics-dartsim-plugin.so
/usr/local/lib/libgz-physics-dartsim-plugin.so.9
/usr/local/lib/libgz-physics-dartsim-plugin.so.9.6.1
/usr/local/lib/libgz-physics-tpe-plugin.so
/usr/local/lib/libgz-physics-tpe-plugin.so.9
/usr/local/lib/libgz-physics-tpe-plugin.so.9.6.1
/usr/local/lib/libgz-physics-tpelib.so
/usr/local/lib/libgz-physics-tpelib.so.9
/usr/local/lib/libgz-physics-tpelib.so.9.6.1
/usr/local/lib/libgz-physics.so
...
```

The complete list is `stage/<arch>/.manifest/gz-physics` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa gz-physics
ls dists/8.0/*/ | grep '^gz-physics-'
```

This writes `gz-physics-<ver>-r0.tar.gz` (run time) and `gz-physics-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add gz-physics
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/gz-physics-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/gz-physics-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_gz_physics`](../../tests/src/) links gz-physics the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-gz-physics`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-g`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-gz-physics
/usr/local/bin/qnx-port-tests/test_gz_physics
```

```
== gz-physics ==
  ok   ...
PASS gz-physics
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_gz_physics` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_gz_physics`](../../tests/src/) -- a program linked against gz-physics the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - SDFormat world loads
   - dartsim: engine name dartsim-<DART 6.x version>
   - tpe: no gravity (kinematic engine)
   - dartsim: free fall is exactly semi-implicit Euler

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gz-physics 9.6.1-r0 | ✅ PASS | 2026-12-15 | [log](../../tests/logs/8.0.6/aarch64le/gz-physics-9.6.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gz-physics 9.6.1-r1 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/gz-physics-9.6.1-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gz-physics 9.6.1-r2 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/gz-physics-9.6.1-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gz-physics 9.6.1-r3 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/aarch64le/gz-physics-9.6.1-r3.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gz-physics 9.6.1-r4 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/aarch64le/gz-physics-9.6.1-r4.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gz-physics 9.6.1-r0 | ✅ PASS | 2026-12-15 | [log](../../tests/logs/8.0.6/x86_64/gz-physics-9.6.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gz-physics 9.6.1-r1 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/x86_64/gz-physics-9.6.1-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gz-physics 9.6.1-r2 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/x86_64/gz-physics-9.6.1-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gz-physics 9.6.1-r3 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/x86_64/gz-physics-9.6.1-r3.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gz-physics 9.6.1-r4 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/x86_64/gz-physics-9.6.1-r4.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **9.6.1**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add gz-physics=<version>`), sources in `ported/gz-physics/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates gz-physics`; port one with `scripts/port-update gz-physics`.

<details><summary>recipe.sh</summary>

```bash
# gz-physics: Gazebo's physics abstraction -- a feature-based plugin API
# (worlds, models, links, joints, shapes, collisions, ...) with engine
# plugins loaded at run time: TPE (trivial physics engine, kinematics and
# collision checks only, built in), dartsim (Gazebo's default engine, on
# this tree's DART), bullet and bullet-featherstone (on this tree's
# bullet3), plus the sdf, mesh and heightmap feature components.
VERSION=9.6.1; GIT=https://github.com/gazebosim/gz-physics.git; REF=gz-physics9_9.6.1
# dartsim: DART >= 6.10 with its collision-bullet, collision-ode, utils and
# utils-urdf components (ports/dartsim, 6.20.4); without it gz-cmake would
# skip the dartsim component and gz-sim's default engine would be missing.
DEPS="gz-cmake gz-utils gz-math gz-plugin gz-common sdformat eigen bullet3 dartsim"
CMAKE_ARGS_EXTRA=( -DBUILD_DOCS=OFF )
# Upstream installs every engine plugin twice, in lib/ (to link against) and
# in lib/gz-physics-9/engine-plugins/ (where gz-sim looks for engines): two
# identical copies of one soname. Keep the lib/ copy and make the
# engine-plugins entries symbolic links to it, so one file exists. Every
# link names the library file itself (libgz-physics-<engine>-plugin.so.9.6.1),
# never lib/'s unversioned name: that one is the link-time name, which the
# -dev package carries, and engines are looked up by the unversioned name
# in engine-plugins/ -- with only the runtime package installed the link
# would lead nowhere and no engine would be found.
do_install() {
  DESTDIR="$STAGE" cmake --install "$B"
  local e="$STAGE$PREFIX/lib/gz-physics-9/engine-plugins" f
  for f in "$e"/libgz-physics-*-plugin.so*; do
    [ -e "$STAGE$PREFIX/lib/$(basename "$f")" ] || continue
    rm -f "$f"; ln -s "../../$(basename "$(readlink -f "$STAGE$PREFIX/lib/$(basename "$f")")")" "$f"
  done
  # The dartsim component's exported target carries DART's include directory
  # as the absolute path it was found at -- the staging tree of the build
  # machine, which a target never has (CMake refuses an imported target with
  # an include directory that does not exist). DART's headers are installed
  # under the same prefix: name it relative to the installed package.
  local t="$STAGE$PREFIX/lib/cmake/gz-physics-dartsim/gz-physics-dartsim-targets.cmake" s
  if [ -f "$t" ]; then
    for s in "$STAGE_SYSROOT" "$(readlink -f "$STAGE_SYSROOT")"; do
      sed -i "s|\"$s$PREFIX/include\"|\"\${_IMPORT_PREFIX}/include\"|g" "$t"
    done
  fi
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
