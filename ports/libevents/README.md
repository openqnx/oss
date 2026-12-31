# libevents 0_git20260928

> MAVLink events interface: event definition parser and health/arming checks (C++)

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://github.com/mavlink/libevents.git |
| Build system | CMake |
| QNX patches | 0 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_libevents`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `libevents-dev` -- header-only: there is no run-time package, the -dev package is the whole component (headers, pkg-config/CMake files).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`libevents-dev`](https://openqnx.github.io/oss/package/x86_64/libevents-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libevents-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add libevents-dev` (dependencies come along); one version: `apk add libevents-dev=<version>` | `apk del libevents-dev` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install libevents-dev` (dependencies first) | `oss-get remove libevents-dev` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-libevents && /usr/local/bin/qnx-port-tests/test_libevents    # its on-target test, from tests-8.0.6-<arch>-l
apk del libevents-dev qnx-test-libevents
```

By hand (B-2), from the release `packages-8.0.6-<arch>-l`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-l/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/libevents-dev.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/libevents-dev.list
rm var/lib/manual/libevents-dev.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild libevents` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

No other component has to be built first.

### 2. Get the upstream source

```bash
git clone --depth 1 --recurse-submodules --shallow-submodules \
    https://github.com/mavlink/libevents.git src/libevents
```

The project lives in the `libs/cpp/` subdirectory of the repository.

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/libevents/libs/cpp -B build/$QNX_ARCH/libevents -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DENABLE_TESTING=OFF \
      -DBUILD_SHARED_LIBS=OFF \
      -DCMAKE_POSITION_INDEPENDENT_CODE=ON
cmake --build build/$QNX_ARCH/libevents -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/libevents
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- libevents: the C++ side of the MAVLink events interface -- it parses the JSON event definitions a flight controller publishes (events::parser::Parser), turns a received event into its message and description text, and evaluates the health and arming check events. MAVSDK's Events plugin is built on it. (Not libevent, the event loop library: that is the component "libevent".) No releases: this is the commit MAVSDK 4.4.0 pins, and the version is the date of that commit.
- The CMake project is in libs/cpp; the rest of the repository is the JSON schema and the Python generator.
- ENABLE_TESTING=OFF: the tests download googletest at configure time (FetchContent) and are host programs. Static and position independent, the way MAVSDK builds it: the libraries have no soname or symbol versioning, and are meant to be linked into the shared libmavsdk. The parser is compiled with the nlohmann/json 3.11.3 that upstream carries in parse/nlohmann/; its public interface takes std::string, so the json version does not show in the installed headers' ABI.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH libevents`.

### 5. What it installs

10 files under `/usr/local`, 5 headers.

The complete list is `stage/<arch>/.manifest/libevents` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa libevents
ls dists/8.0/*/ | grep '^libevents-'
```

This writes `libevents-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add libevents
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/libevents-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/libevents-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_libevents`](../../tests/src/) links libevents the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-libevents`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-l`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-libevents
/usr/local/bin/qnx-port-tests/test_libevents
```

```
== libevents ==
  ok   ...
PASS libevents
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_libevents` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_libevents`](../../tests/src/) -- a program linked against libevents the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - truncated JSON is refused
   - load event definitions
   - parse an event without arguments
   - id, name and namespace
   - group and argument count
   - message text
   - parse an event with five arguments
   - int8_t argument
   - int16_t argument
   - int32_t argument
   - int64_t argument
   - float argument
   - arguments formatted into the message
   - description: tags, escapes and the URL formatter
   - an event without a definition is not parsed
   - an ordinary event is not a health or arming check
   - no check results from it

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libevents 0_git20260928-r0 | ✅ PASS | 2026-12-10 | [log](../../tests/logs/8.0.6/aarch64le/libevents-0_git20260928-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libevents 0_git20260928-r1 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/aarch64le/libevents-0_git20260928-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libevents 0_git20260928-r0 | ✅ PASS | 2026-12-10 | [log](../../tests/logs/8.0.6/x86_64/libevents-0_git20260928-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libevents 0_git20260928-r1 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/libevents-0_git20260928-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **0_git20260928**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add libevents=<version>`), sources in `ported/libevents/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates libevents`; port one with `scripts/port-update libevents`.

<details><summary>recipe.sh</summary>

```bash
# libevents: the C++ side of the MAVLink events interface -- it parses the
# JSON event definitions a flight controller publishes (events::parser::Parser),
# turns a received event into its message and description text, and evaluates
# the health and arming check events. MAVSDK's Events plugin is built on it.
# (Not libevent, the event loop library: that is the component "libevent".)
# No releases: this is the commit MAVSDK 4.4.0 pins, and the version is the
# date of that commit.
VERSION=0_git20260928; GIT=https://github.com/mavlink/libevents.git; COMMIT=0ef305faa4cffdb09f01ca862ebfc108b7ff0cd5
DEPS=""
BUILDSYS=cmake
# The CMake project is in libs/cpp; the rest of the repository is the JSON
# schema and the Python generator.
SUBDIR=libs/cpp
# ENABLE_TESTING=OFF: the tests download googletest at configure time
#   (FetchContent) and are host programs.
# Static and position independent, the way MAVSDK builds it: the libraries
#   have no soname or symbol versioning, and are meant to be linked into the
#   shared libmavsdk.
# The parser is compiled with the nlohmann/json 3.11.3 that upstream carries in
#   parse/nlohmann/; its public interface takes std::string, so the json
#   version does not show in the installed headers' ABI.
CMAKE_ARGS_EXTRA=( -DENABLE_TESTING=OFF -DBUILD_SHARED_LIBS=OFF -DCMAKE_POSITION_INDEPENDENT_CODE=ON )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
