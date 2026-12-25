# fcl 0.7.0

> Flexible Collision Library for collision and proximity queries

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/flexible-collision-library/fcl.git (tag `0.7.0`) |
| Build system | CMake |
| QNX patches | 4 |
| Build dependencies | [`eigen`](../eigen/) [`libccd`](../libccd/) [`octomap`](../octomap/) |
| Run-time dependencies | [`libccd`](../libccd/) [`octomap`](../octomap/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_fcl`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `fcl` (programs, shared libraries, run-time data) and `fcl-dev` (headers, pkg-config/CMake files, static libraries; needs `fcl`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`fcl`](https://openqnx.github.io/oss/package/x86_64/fcl.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/fcl.html)) · [`fcl-dev`](https://openqnx.github.io/oss/package/x86_64/fcl-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/fcl-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add fcl` (dependencies come along); one version: `apk add fcl=<version>` | `apk del fcl` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install fcl` (dependencies first) | `oss-get remove fcl` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`fcl-dev` the same way, by its own name (`apk add fcl-dev`, `oss-get install fcl-dev`, by hand with its own file and list `fcl-dev.list`); remove it before `fcl`, which it needs.

```sh
# on the QNX target, as root
apk add fcl fcl-dev
apk add qnx-test-fcl && /usr/local/bin/qnx-port-tests/test_fcl    # its on-target test, from tests-8.0.6-<arch>
apk del fcl fcl-dev qnx-test-fcl
```

By hand (B-2), from the release `packages-8.0.6-<arch>`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/fcl.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/fcl.list
rm var/lib/manual/fcl.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild fcl` performs exactly the same steps (2–5) in one command.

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
./scripts/qnxbuild eigen libccd octomap
```

### 2. Get the upstream source

```bash
git clone --depth 1 -b 0.7.0 --recurse-submodules --shallow-submodules \
    https://github.com/flexible-collision-library/fcl.git src/fcl
```

### 3. Apply the QNX patches

4 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/fcl < ports/fcl/patches/0001-eigen-5-version-range.patch
patch -p1 -d src/fcl < ports/fcl/patches/0002-pkgconfig-cxx14-for-eigen-5.patch
patch -p1 -d src/fcl < ports/fcl/patches/0003-eigen-5-include-cassert.patch
patch -p1 -d src/fcl < ports/fcl/patches/0004-octomap-2-namespaced-target.patch
```

**[`0001-eigen-5-version-range.patch`](patches/0001-eigen-5-version-range.patch)** — find_package(Eigen3 3.0.5 CONFIG) is answered by Eigen 5's version file as "3.0.5 only"; the build then fell back to the bundled FindEigen3.cmake, which reads the version from a header that no longer holds it. Ask for the range 3.0.5...5 so that Eigen's own package file (and its Eigen3::Eigen target) is used.

Touches: `CMakeLists.txt` · Upstream status: Pending

**[`0002-pkgconfig-cxx14-for-eigen-5.patch`](patches/0002-pkgconfig-cxx14-for-eigen-5.patch)** — fcl.pc told its users to compile with -std=c++11. The FCL headers include Eigen, and Eigen 5 needs C++14, so a project that took its flags from fcl.pc could no longer compile. Name C++14 there.

Touches: `CMakeLists.txt` · Upstream status: Pending

**[`0003-eigen-5-include-cassert.patch`](patches/0003-eigen-5-include-cassert.patch)** — Several FCL headers call assert() without including <cassert>; they got it through Eigen 3.4's headers. Eigen 5 no longer brings it in ("there are no arguments to 'assert' that depend on a template parameter" in convex-inl.h). Include it in fcl/common/types.h, the header that includes Eigen for the rest of FCL.

Touches: `include/fcl/common/types.h` · Upstream status: Pending

**[`0004-octomap-2-namespaced-target.patch`](patches/0004-octomap-2-namespaced-target.patch)** — Link the octomap::octomap target of octomap 2.0.

> octomap 2.0 modernised its CMake package: the imported targets are now
> octomap::octomap and octomap::octomath (they were octomap and octomath), and
> OCTOMAP_INCLUDE_DIRS is no longer set. FCL links "octomap" when that target
> exists and otherwise needs OCTOMAP_INCLUDE_DIRS and OCTOMAP_LIBRARIES, so
> with octomap 2.0 it was compiled with FCL_HAVE_OCTOMAP but not linked with
> the library, and fcl-config.cmake did not look for octomap. Use the
> namespaced target when there is one.

Touches: `CMakeLists.txt`, `src/CMakeLists.txt` · Upstream status: Pending

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/fcl -B build/$QNX_ARCH/fcl -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DBUILD_SHARED_LIBS=ON \
      -DBUILD_TESTING=OFF \
      -DFCL_WITH_OCTOMAP=ON \
      -DFCL_USE_X64_SSE=OFF \
      -DFCL_STATIC_LIBRARY=OFF
cmake --build build/$QNX_ARCH/fcl -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/fcl
```

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH fcl`.

### 5. What it installs

323 files under `/usr/local`: 3 shared-library entries, 314 headers.

```
/usr/local/lib/libfcl.so
/usr/local/lib/libfcl.so.0.7
/usr/local/lib/libfcl.so.0.7.0
```

The complete list is `stage/<arch>/.manifest/fcl` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa fcl
ls dists/8.0/*/ | grep '^fcl-'
```

This writes `fcl-<ver>-r0.tar.gz` (run time) and `fcl-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add fcl
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/fcl-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/fcl-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_fcl`](../../tests/src/) links fcl the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-fcl`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-fcl
/usr/local/bin/qnx-port-tests/test_fcl
```

```
== fcl ==
  ok   ...
PASS fcl
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_fcl` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_fcl`](../../tests/src/) -- a program linked against fcl the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - overlapping boxes collide
   - distance is 2

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64 virt (mkqnximage image + SDP runtime libraries) | bundle | – | ✅ PASS | 2026-10-30 | – |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | libccd 2.1-r0 | ✅ PASS | 2026-10-31 | [log](../../tests/logs/aarch64le/libccd-2.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | fcl 0.7.0-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/fcl-0.7.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | libccd 2.1-r1 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/libccd-2.1-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | fcl 0.7.0-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/aarch64le/fcl-0.7.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libccd 2.1-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/aarch64le/libccd-2.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | fcl 0.7.0-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/aarch64le/fcl-0.7.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | fcl 0.7.0-r2 | ✅ PASS | 2026-12-15 | [log](../../tests/logs/8.0.6/aarch64le/fcl-0.7.0-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libccd 2.1-r1 | ✅ PASS | 2026-12-15 | [log](../../tests/logs/8.0.6/aarch64le/libccd-2.1-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | fcl 0.7.0-r3 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/fcl-0.7.0-r3.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | fcl 0.7.0-r4 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/aarch64le/fcl-0.7.0-r4.log) |
| x86_64 | QEMU x86_64 (mkqnximage image + SDP runtime libraries) | bundle | – | ✅ PASS | 2026-10-30 | – |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | libccd 2.1-r0 | ✅ PASS | 2026-10-31 | [log](../../tests/logs/x86_64/libccd-2.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | fcl 0.7.0-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/fcl-0.7.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | libccd 2.1-r1 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/libccd-2.1-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | fcl 0.7.0-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/fcl-0.7.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libccd 2.1-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/libccd-2.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | fcl 0.7.0-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/fcl-0.7.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | fcl 0.7.0-r2 | ✅ PASS | 2026-12-15 | [log](../../tests/logs/8.0.6/x86_64/fcl-0.7.0-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libccd 2.1-r1 | ✅ PASS | 2026-12-15 | [log](../../tests/logs/8.0.6/x86_64/libccd-2.1-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | fcl 0.7.0-r3 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/x86_64/fcl-0.7.0-r3.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | fcl 0.7.0-r4 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/x86_64/fcl-0.7.0-r4.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **0.7.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add fcl=<version>`), sources in `ported/fcl/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates fcl`; port one with `scripts/port-update fcl`.

<details><summary>recipe.sh</summary>

```bash
VERSION=0.7.0; GIT=https://github.com/flexible-collision-library/fcl.git; REF=0.7.0
DEPS="eigen libccd octomap"
CMAKE_ARGS_EXTRA=( -DBUILD_SHARED_LIBS=ON -DBUILD_TESTING=OFF -DFCL_WITH_OCTOMAP=ON
                   -DFCL_USE_X64_SSE=OFF -DFCL_STATIC_LIBRARY=OFF )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
