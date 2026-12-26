# gz-msgs 12.1.0

> Gazebo messages: protobuf message definitions, the generated C++ library and message factory, descriptor set, Python modules

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/gazebosim/gz-msgs.git (tag `gz-msgs12_12.1.0`) |
| Build system | custom (see recipe) |
| QNX patches | 1 |
| Build dependencies | [`gz-cmake`](../gz-cmake/) [`gz-utils`](../gz-utils/) [`gz-math`](../gz-math/) [`protobuf`](../protobuf/) [`tinyxml2`](../tinyxml2/) |
| Run-time dependencies | [`abseil`](../abseil/) [`gz-math`](../gz-math/) [`gz-utils`](../gz-utils/) [`protobuf`](../protobuf/) [`tinyxml2`](../tinyxml2/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_gz_msgs`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `gz-msgs` (programs, shared libraries, run-time data) and `gz-msgs-dev` (headers, pkg-config/CMake files, static libraries; needs `gz-msgs`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`gz-msgs`](https://openqnx.github.io/oss/package/x86_64/gz-msgs.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/gz-msgs.html)) · [`gz-msgs-dev`](https://openqnx.github.io/oss/package/x86_64/gz-msgs-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/gz-msgs-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add gz-msgs` (dependencies come along); one version: `apk add gz-msgs=<version>` | `apk del gz-msgs` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install gz-msgs` (dependencies first) | `oss-get remove gz-msgs` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`gz-msgs-dev` the same way, by its own name (`apk add gz-msgs-dev`, `oss-get install gz-msgs-dev`, by hand with its own file and list `gz-msgs-dev.list`); remove it before `gz-msgs`, which it needs.

```sh
# on the QNX target, as root
apk add gz-msgs gz-msgs-dev
apk add qnx-test-gz-msgs && /usr/local/bin/qnx-port-tests/test_gz_msgs    # its on-target test, from tests-8.0.6-<arch>-g
apk del gz-msgs gz-msgs-dev qnx-test-gz-msgs
```

By hand (B-2), from the release `packages-8.0.6-<arch>-g`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-g/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/gz-msgs.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/gz-msgs.list
rm var/lib/manual/gz-msgs.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild gz-msgs` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (11 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild gz-cmake gz-utils gz-math protobuf tinyxml2
```

<details><summary>Full build chain (11)</summary>

[`abseil`](../abseil/) [`cli11`](../cli11/) [`eigen`](../eigen/) [`fmt`](../fmt/) [`gz-cmake`](../gz-cmake/) [`gz-math`](../gz-math/) [`gz-utils`](../gz-utils/) [`protobuf`](../protobuf/) [`spdlog`](../spdlog/) [`tinyxml2`](../tinyxml2/) [`zlib`](../zlib/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b gz-msgs12_12.1.0 --recurse-submodules --shallow-submodules \
    https://github.com/gazebosim/gz-msgs.git src/gz-msgs
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/gz-msgs < ports/gz-msgs/patches/0001-qnx-generated-major-minor.patch
```

**[`0001-qnx-generated-major-minor.patch`](patches/0001-qnx-generated-major-minor.patch)** — Generated message headers: undefine QNX's major()/minor() macros.

> QNX's <sys/types.h> defines major(dev) and minor(dev) as function-like
> macros (device numbers). gz.msgs.Version has fields named major and minor,
> and protoc generates accessors major(), set_major(), minor(), ... for them:
> with the macros in effect, version.pb.h and everything including it
> (fuel_metadata.pb.h, gz-fuel-tools, gz-sim) did not compile. glibc no longer
> defines these macros in <sys/types.h>, so Linux never sees the clash.
>
> Every header the gz-msgs protoc plugin generates is the public wrapper that
> includes protoc's own header (gz/msgs/details/<msg>.pb.h): on QNX it now
> includes <sys/types.h> first and undefines the two macros, so the generated
> accessors keep upstream's names and the messages stay the same API, text and
> JSON format as on every other platform.
>
> QNX's own port (qnx-ports/gz-msgs, qnx-gz-msgs12_12.0.2) renamed the proto
> fields to _major/_minor instead; that changes the C++ API and the text/JSON
> field names that other Gazebo installations exchange, so it is not taken.

Touches: `core/generator/Generator.cc` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/gz-msgs; B=build/$QNX_ARCH/gz-msgs; mkdir -p $B
```

```bash
do_configure() {
  _host_tools || return 1
  local HB; HB=$(_HB)
  cmake -S "$S" -B "$B" -G Ninja \
    -DCMAKE_TOOLCHAIN_FILE="$TOOLCHAIN_DIR/qnx-$QNX_ARCH.cmake" \
    -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$PREFIX" \
    -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF -DBUILD_DOCS=OFF \
    -Dgz-msgs_PROTO_GENERATOR_PLUGIN="$HB/gz-msgs_protoc_plugin" \
    -Dgz-msgs_PROTOC_EXECUTABLE="$HB/protoc" \
    -DProtobuf_PROTOC_EXECUTABLE="$HB/protoc" \
    -DPython3_EXECUTABLE=/usr/bin/python3
}
```

```bash
do_build()   { cmake --build "$B" -j"$(nproc)"; }
```

```bash
do_install() { DESTDIR="$STAGE" cmake --install "$B"; }
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- gz-msgs: Gazebo's message definitions (about 190 protobuf messages: geometry, sensors, world state, GUI requests, ...), the generated C++ library with its message factory, the descriptor set, the Python modules and the gz-msgs command-line tool.
- The messages are generated at build time by protoc with gz-msgs' own protoc plugin (gz-msgs_protoc_plugin) and two Python scripts, so all three must run on the build machine: protoc   the protobuf recipe's host build (its VERSION, the version of the staged runtime: protobuf gencode compiles only against the exact runtime version), wrapped to also search the staged include directory for google/protobuf/any.proto -- a protoc built from source has no include directory of its own; plugin   built here for the build machine from core/generator against that same host protobuf (its static libprotoc/libprotobuf and the abseil it was built with: the copy that build downloaded into its _deps directory); python   the build machine's python3 (the scripts use the standard library only), named explicitly: FindPython3 otherwise takes the SDP's QNX python3 (the toolchain's prefix path holds the SDP's target usr/), which cannot run here. Both tools stay in $BUILD_DIR/host/gz-msgs for the downstream builds that generate messages of their own (gz-sim: -Dgz-msgs_PROTO_GENERATOR_PLUGIN, -Dgz-msgs_PROTOC_EXECUTABLE). The QNX build of the plugin is installed too (bin/gz-msgs_protoc_plugin), for builds on the target.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH gz-msgs`.

### 5. What it installs

902 files under `/usr/local`: 3 shared-library entries, 3 programs, 453 headers.

```
/usr/local/lib/libgz-msgs.so
/usr/local/lib/libgz-msgs.so.12
/usr/local/lib/libgz-msgs.so.12.1.0
/usr/local/bin/gz-msgs_generate.py
/usr/local/bin/gz-msgs_generate_factory.py
/usr/local/bin/gz-msgs_protoc_plugin
```

The complete list is `stage/<arch>/.manifest/gz-msgs` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa gz-msgs
ls dists/8.0/*/ | grep '^gz-msgs-'
```

This writes `gz-msgs-<ver>-r0.tar.gz` (run time) and `gz-msgs-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add gz-msgs
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/gz-msgs-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/gz-msgs-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_gz_msgs`](../../tests/src/) links gz-msgs the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-gz-msgs`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-g`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-gz-msgs
/usr/local/bin/qnx-port-tests/test_gz_msgs
```

```
== gz-msgs ==
  ok   ...
PASS gz-msgs
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_gz_msgs` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_gz_msgs`](../../tests/src/) -- a program linked against gz-msgs the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - Factory::Types (> 150 types, gz.msgs.Pose among them)
   - Factory::New for every listed type
   - Factory::New<T> (gz.msgs / gz_msgs / leading dot)
   - Factory::New<T> from text
   - Factory::New<T> with malformed text -> nullptr
   - Factory::New of unknown / not fully qualified names -> nullptr
   - Convert Vector3d both ways
   - Convert Pose both ways
   - Set(Pose3d*, msgs::Pose)
   - Convert Color both ways
   - Convert AxisAlignedBox both ways
   - Convert Inertiald
   - Convert duration -> Time
   - Set(duration*, Time)
   - Convert std types (string, bool, int64, double)
   - ConvertGeometryType
   - ConvertGeometryType defaults (upstream test)
   - ConvertJointType
   - ConvertJointType defaults (upstream test)
   - ConvertPixelFormatType round trip
   - InitPointCloudPacked offsets / point_step (upstream test)
   - PointCloudPackedIterator write/read (xyz)
   - SerializeToString
   - ParseFromString
   - GetTypeName
   - ... and 3 more

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gz-msgs 12.1.0-r0 | ✅ PASS | 2026-12-15 | [log](../../tests/logs/8.0.6/aarch64le/gz-msgs-12.1.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gz-msgs 12.1.0-r1 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/aarch64le/gz-msgs-12.1.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gz-msgs 12.1.0-r2 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/aarch64le/gz-msgs-12.1.0-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gz-msgs 12.1.0-r0 | ✅ PASS | 2026-12-15 | [log](../../tests/logs/8.0.6/x86_64/gz-msgs-12.1.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gz-msgs 12.1.0-r1 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/x86_64/gz-msgs-12.1.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gz-msgs 12.1.0-r2 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/x86_64/gz-msgs-12.1.0-r2.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **12.1.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add gz-msgs=<version>`), sources in `ported/gz-msgs/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates gz-msgs`; port one with `scripts/port-update gz-msgs`.

<details><summary>recipe.sh</summary>

```bash
# gz-msgs: Gazebo's message definitions (about 190 protobuf messages:
# geometry, sensors, world state, GUI requests, ...), the generated C++
# library with its message factory, the descriptor set, the Python modules
# and the gz-msgs command-line tool.
VERSION=12.1.0; GIT=https://github.com/gazebosim/gz-msgs.git; REF=gz-msgs12_12.1.0
DEPS="gz-cmake gz-utils gz-math protobuf tinyxml2"
BUILDSYS=custom
# The messages are generated at build time by protoc with gz-msgs' own protoc
# plugin (gz-msgs_protoc_plugin) and two Python scripts, so all three must run
# on the build machine:
#   protoc   the protobuf recipe's host build (its VERSION, the version of the
#            staged runtime: protobuf gencode compiles only against the
#            exact runtime version), wrapped to also search the staged
#            include directory for google/protobuf/any.proto -- a protoc
#            built from source has no include directory of its own;
#   plugin   built here for the build machine from core/generator against
#            that same host protobuf (its static libprotoc/libprotobuf and
#            the abseil it was built with: the copy that build downloaded
#            into its _deps directory);
#   python   the build machine's python3 (the scripts use the standard
#            library only), named explicitly: FindPython3 otherwise takes the
#            SDP's QNX python3 (the toolchain's prefix path holds the SDP's
#            target usr/), which cannot run here.
# Both tools stay in $BUILD_DIR/host/gz-msgs for the downstream builds that
# generate messages of their own (gz-sim: -Dgz-msgs_PROTO_GENERATOR_PLUGIN,
# -Dgz-msgs_PROTOC_EXECUTABLE). The QNX build of the plugin is installed too
# (bin/gz-msgs_protoc_plugin), for builds on the target.
_HB() { echo "$BUILD_DIR/host/gz-msgs"; }
_host_tools() {
  local HB PB PS AB
  HB=$(_HB); PB="$BUILD_DIR/host/protobuf"; PS="$SRC_DIR/protobuf"; AB="$PB/_deps/absl-src"
  [ -x "$PB/protoc" ] && [ -f "$PB/libprotoc.a" ] && [ -f "$PS/src/google/protobuf/descriptor.h" ] && [ -d "$AB/absl" ] \
    || { echo "host protobuf missing: build the protobuf component first ($PB, $PS)"; return 1; }
  mkdir -p "$HB"
  # protoc wrapper: the staged include directory last, after the project's own paths
  printf '#!/bin/sh\nexec "%s" "$@" "-I%s"\n' "$PB/protoc" "$STAGE_SYSROOT$PREFIX/include" > "$HB/protoc"
  chmod +x "$HB/protoc"
  # Built on every configure (about a minute): the plugin is this source
  # tree's generator with this tree's patches, never a copy left over.
  rm -f "$HB/gz-msgs_protoc_plugin"
  ( unset CC CXX CFLAGS CXXFLAGS LDFLAGS CPATH
    g++ -std=c++17 -O2 -o "$HB/gz-msgs_protoc_plugin" \
      "$S/core/generator/Generator.cc" "$S/core/generator/generator_main.cc" \
      -I"$S/core/generator" -I"$PS/src" -I"$AB" -I"$PS/third_party/utf8_range" \
      -Wl,--start-group "$PB/libprotoc.a" "$PB/libprotobuf.a" \
        $(find "$PB" -name 'libutf8_*.a') $(find "$PB" -name 'libabsl_*.a') -Wl,--end-group -lpthread ) || return 1
}
do_configure() {
  _host_tools || return 1
  local HB; HB=$(_HB)
  cmake -S "$S" -B "$B" -G Ninja \
    -DCMAKE_TOOLCHAIN_FILE="$TOOLCHAIN_DIR/qnx-$QNX_ARCH.cmake" \
    -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$PREFIX" \
    -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF -DBUILD_DOCS=OFF \
    -Dgz-msgs_PROTO_GENERATOR_PLUGIN="$HB/gz-msgs_protoc_plugin" \
    -Dgz-msgs_PROTOC_EXECUTABLE="$HB/protoc" \
    -DProtobuf_PROTOC_EXECUTABLE="$HB/protoc" \
    -DPython3_EXECUTABLE=/usr/bin/python3
}
do_build()   { cmake --build "$B" -j"$(nproc)"; }
do_install() { DESTDIR="$STAGE" cmake --install "$B"; }
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
