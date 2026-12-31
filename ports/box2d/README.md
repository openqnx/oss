# box2d 3.2.0

> 2D physics engine for games

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://github.com/erincatto/box2d.git (tag `v3.2.0`) |
| Build system | CMake |
| QNX patches | 1 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_box2d`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `box2d` (programs, shared libraries, run-time data) and `box2d-dev` (headers, pkg-config/CMake files, static libraries; needs `box2d`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`box2d`](https://openqnx.github.io/oss/package/x86_64/box2d.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/box2d.html)) · [`box2d-dev`](https://openqnx.github.io/oss/package/x86_64/box2d-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/box2d-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add box2d` (dependencies come along); one version: `apk add box2d=<version>` | `apk del box2d` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install box2d` (dependencies first) | `oss-get remove box2d` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`box2d-dev` the same way, by its own name (`apk add box2d-dev`, `oss-get install box2d-dev`, by hand with its own file and list `box2d-dev.list`); remove it before `box2d`, which it needs.

```sh
# on the QNX target, as root
apk add box2d box2d-dev
apk add qnx-test-box2d && /usr/local/bin/qnx-port-tests/test_box2d    # its on-target test, from tests-8.0.6-<arch>
apk del box2d box2d-dev qnx-test-box2d
```

By hand (B-2), from the release `packages-8.0.6-<arch>`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/box2d.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/box2d.list
rm var/lib/manual/box2d.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild box2d` performs exactly the same steps (2–5) in one command.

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
git clone --depth 1 -b v3.2.0 --recurse-submodules --shallow-submodules \
    https://github.com/erincatto/box2d.git src/box2d
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/box2d < ports/box2d/patches/0001-qnx-posix-timer-and-threads.patch
```

**[`0001-qnx-posix-timer-and-threads.patch`](patches/0001-qnx-posix-timer-and-threads.patch)** — timer: use the POSIX implementation on QNX

> Clock, yield, mutexes, semaphores and threads are chosen by operating system:
> Windows, Linux/Emscripten and macOS have an implementation, and every other
> system gets fallbacks that do nothing: b2GetTicks() returns 0, b2LockMutex()
> does not lock and b2CreateThread() starts no thread. On QNX the library built
> that way without a warning, but the built-in task scheduler (worldDef.workerCount
> greater than 1) had no working lock or worker, and b2World_GetProfile() reported
> 0 ms for every step.
>
> QNX has everything the Linux branch uses (clock_gettime, sched_yield, pthreads,
> POSIX semaphores). Its pthread_setname_np() takes the same arguments and allows
> names longer than the 15 characters of Linux.

Touches: `src/timer.c` · Upstream status: Not yet submitted

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/box2d -B build/$QNX_ARCH/box2d -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DBUILD_SHARED_LIBS=ON \
      -DBOX2D_SAMPLES=OFF \
      -DBOX2D_BENCHMARKS=OFF \
      -DBOX2D_DOCS=OFF \
      -DBOX2D_UNIT_TESTS=OFF \
      -DBOX2D_VALIDATE=OFF
cmake --build build/$QNX_ARCH/box2d -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/box2d
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- Box2D: 2D rigid body physics (version 3, the C API). The library only: samples need OpenGL, GLFW and Dear ImGui sources that upstream's build downloads; the unit tests test internal functions. On x86_64 it is compiled for SSE2 and uses AVX2 when the processor has it (checked when a world is made); on aarch64 it uses NEON.
- Deterministic results need -ffp-contract=off (no fused multiply-add). Upstream adds it for the compiler IDs GNU and Clang; CMake calls the QNX compiler driver, which is GCC, "QCC".

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH box2d`.

### 5. What it installs

16 files under `/usr/local`: 3 shared-library entries, 9 headers.

```
/usr/local/lib/libbox2d.so
/usr/local/lib/libbox2d.so.3
/usr/local/lib/libbox2d.so.3.2.0
```

The complete list is `stage/<arch>/.manifest/box2d` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa box2d
ls dists/8.0/*/ | grep '^box2d-'
```

This writes `box2d-<ver>-r0.tar.gz` (run time) and `box2d-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add box2d
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/box2d-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/box2d-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_box2d`](../../tests/src/) links box2d the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-box2d`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-box2d
/usr/local/bin/qnx-port-tests/test_box2d
```

```
== box2d ==
  ok   ...
PASS box2d
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_box2d` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_box2d`](../../tests/src/) -- a program linked against box2d the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - and has gone to sleep

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | box2d 3.2.0-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/aarch64le/box2d-3.2.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | box2d 3.2.0-r0 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/box2d-3.2.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | box2d 3.2.0-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/box2d-3.2.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | box2d 3.2.0-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/box2d-3.2.0-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **3.2.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add box2d=<version>`), sources in `ported/box2d/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates box2d`; port one with `scripts/port-update box2d`.

<details><summary>recipe.sh</summary>

```bash
# Box2D: 2D rigid body physics (version 3, the C API). The library only:
# samples need OpenGL, GLFW and Dear ImGui sources that upstream's build
# downloads; the unit tests test internal functions.
# On x86_64 it is compiled for SSE2 and uses AVX2 when the processor has it
# (checked when a world is made); on aarch64 it uses NEON.
VERSION=3.2.0; GIT=https://github.com/erincatto/box2d.git; REF=v3.2.0
BUILDSYS=cmake
CMAKE_ARGS_EXTRA=( -DBUILD_SHARED_LIBS=ON -DBOX2D_SAMPLES=OFF -DBOX2D_BENCHMARKS=OFF
                   -DBOX2D_DOCS=OFF -DBOX2D_UNIT_TESTS=OFF -DBOX2D_VALIDATE=OFF )
# Deterministic results need -ffp-contract=off (no fused multiply-add).
# Upstream adds it for the compiler IDs GNU and Clang; CMake calls the QNX
# compiler driver, which is GCC, "QCC".
CMAKE_ARGS_EXTRA+=( "-DCMAKE_C_FLAGS=-ffp-contract=off $QNX_PREFIX_MAP_FLAGS" )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
