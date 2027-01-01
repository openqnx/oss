# ode 0.16.6

> Open Dynamics Engine: rigid-body physics and collision detection

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://bitbucket.org/odedevs/ode.git (tag `0.16.6`) |
| Build system | CMake |
| QNX patches | 3 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_ode`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `ode` (programs, shared libraries, run-time data) and `ode-dev` (headers, pkg-config/CMake files, static libraries; needs `ode`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`ode`](https://openqnx.github.io/oss/package/x86_64/ode.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/ode.html)) · [`ode-dev`](https://openqnx.github.io/oss/package/x86_64/ode-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/ode-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add ode` (dependencies come along); one version: `apk add ode=<version>` | `apk del ode` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install ode` (dependencies first) | `oss-get remove ode` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`ode-dev` the same way, by its own name (`apk add ode-dev`, `oss-get install ode-dev`, by hand with its own file and list `ode-dev.list`); remove it before `ode`, which it needs.

```sh
# on the QNX target, as root
apk add ode ode-dev
apk add qnx-test-ode && /usr/local/bin/qnx-port-tests/test_ode    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del ode ode-dev qnx-test-ode
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/ode.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/ode.list
rm var/lib/manual/ode.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild ode` performs exactly the same steps (2–5) in one command.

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
git clone --depth 1 -b 0.16.6 --recurse-submodules --shallow-submodules \
    https://bitbucket.org/odedevs/ode.git src/ode
```

### 3. Apply the QNX patches

3 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/ode < ports/ode/patches/0001-qnx-platform.patch
patch -p1 -d src/ode < ports/ode/patches/0002-qnx-offsetof.patch
patch -p1 -d src/ode < ports/ode/patches/0003-qnx-smpxchg-c-linkage.patch
```

**[`0001-qnx-platform.patch`](patches/0001-qnx-platform.patch)** — ODE stops with '#error Need some help identifying the platform!' on QNX: its config header knows Linux, macOS, FreeBSD and Windows only. QNX is a POSIX system like the BSD branch, and nothing else in the library tests these macros, so it only needs its own branch.

Touches: `config.h.cmake.in` · Upstream status: QNX-specific

**[`0002-qnx-offsetof.patch`](patches/0002-qnx-offsetof.patch)** — ODE's bundled 'ou' library redefines offsetof on QNX as pointer arithmetic on the address 8, a workaround for an old QNX compiler warning. With the SDP 8.0 libc++ that is no constant expression, and <string>/<vector> fail to compile ('reinterpret_cast ... is not a constant expression'). The SDP's own offsetof is __builtin_offsetof, so the redefinition is dropped.

Touches: `ou/include/ou/macros.h` · Upstream status: QNX-specific

**[`0003-qnx-smpxchg-c-linkage.patch`](patches/0003-qnx-smpxchg-c-linkage.patch)** — On aarch64le libode.so is left with an undefined C++ symbol _smp_cmpxchg(unsigned int volatile*, unsigned int, unsigned int) and nothing links against it. The bundled 'ou' library includes the SDP's <aarch64/smpxchg.h>, which declares _smp_cmpxchg and _smp_xchg (C functions exported by libc) without extern "C". (x86_64's header defines them inline, so it builds there.) The include is wrapped in extern "C".

Touches: `ou/include/ou/atomic.h` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/ode -B build/$QNX_ARCH/ode -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DODE_WITH_DEMOS=OFF \
      -DODE_WITH_TESTS=OFF \
      -DBUILD_TESTING=OFF
cmake --build build/$QNX_ARCH/ode -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/ode
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- ode: the Open Dynamics Engine, a rigid-body physics library (bodies, joints, collision detection with boxes, spheres, capsules, trimeshes; a world stepper) used in robotics simulators and games. Ported by request; see ports/ode/README.md. Double precision (upstream's default), OPCODE trimesh collider, the built-in thread pool. The demos and their DrawStuff library are left out (they draw with OpenGL through GLX/X11, which QNX does not have), and so are upstream's unit tests (UnitTest++ run on the build host); tests/src/test_ode.c drops a body under gravity and checks the result against the closed-form answer.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH ode`.

### 5. What it installs

37 files under `/usr/local`: 3 shared-library entries, 1 programs, 28 headers.

```
/usr/local/lib/libode.so
/usr/local/lib/libode.so.8
/usr/local/lib/libode.so.8.2.0
/usr/local/bin/ode-config
```

The complete list is `stage/<arch>/.manifest/ode` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa ode
ls dists/8.0/*/ | grep '^ode-'
```

This writes `ode-<ver>-r0.tar.gz` (run time) and `ode-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add ode
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/ode-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/ode-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_ode`](../../tests/src/) links ode the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-ode`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-ode
/usr/local/bin/qnx-port-tests/test_ode
```

```
== ode ==
  ok   ...
PASS ode
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_ode` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_ode`](../../tests/src/) -- a program linked against ode the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - dInitODE2 initialises the library
   - built with double precision
   - dMassSetSphere: mass = density * 4/3 pi r^3
   - after 100 steps z = z0 - g dt^2 n(n+1)/2 (4.954 m fallen)
   - vertical speed = -g dt n (-9.81 m/s)
   - no sideways drift
   - a sphere touching the plane gives one contact
   - contact depth is 0.1
   - contact normal is the plane's z axis
   - a sphere above the plane: no contact

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ode 0.16.6-r0 | ✅ PASS | 2026-12-04 | [log](../../tests/logs/8.0.6/aarch64le/ode-0.16.6-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ode 0.16.6-r1 | ✅ PASS | 2026-12-05 | [log](../../tests/logs/8.0.6/aarch64le/ode-0.16.6-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ode 0.16.6-r2 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/ode-0.16.6-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ode 0.16.6-r0 | ✅ PASS | 2026-12-04 | [log](../../tests/logs/8.0.6/x86_64/ode-0.16.6-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ode 0.16.6-r1 | ✅ PASS | 2026-12-05 | [log](../../tests/logs/8.0.6/x86_64/ode-0.16.6-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ode 0.16.6-r2 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/ode-0.16.6-r2.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **0.16.6**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add ode=<version>`), sources in `ported/ode/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates ode`; port one with `scripts/port-update ode`.

<details><summary>recipe.sh</summary>

```bash
# ode: the Open Dynamics Engine, a rigid-body physics library (bodies, joints,
# collision detection with boxes, spheres, capsules, trimeshes; a world
# stepper) used in robotics simulators and games. Ported by request; see
# ports/ode/README.md.
# Double precision (upstream's default), OPCODE trimesh collider, the built-in
# thread pool. The demos and their DrawStuff library are left out (they draw
# with OpenGL through GLX/X11, which QNX does not have), and so are upstream's
# unit tests (UnitTest++ run on the build host); tests/src/test_ode.c drops a
# body under gravity and checks the result against the closed-form answer.
VERSION=0.16.6; GIT=https://bitbucket.org/odedevs/ode.git; REF=0.16.6
DEPS=""
BUILDSYS=cmake
CMAKE_ARGS_EXTRA=( -DODE_WITH_DEMOS=OFF -DODE_WITH_TESTS=OFF -DBUILD_TESTING=OFF )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
