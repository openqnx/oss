# ninja 1.13.2

> Small build system with a focus on speed

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://github.com/ninja-build/ninja.git (tag `v1.13.2`) |
| Build system | CMake |
| QNX patches | 2 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_ninja`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `ninja`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`ninja`](https://openqnx.github.io/oss/package/x86_64/ninja.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/ninja.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add ninja` (dependencies come along); one version: `apk add ninja=<version>` | `apk del ninja` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install ninja` (dependencies first) | `oss-get remove ninja` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-ninja && /usr/local/bin/qnx-port-tests/test_ninja    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del ninja qnx-test-ninja
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/ninja.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/ninja.list
rm var/lib/manual/ninja.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild ninja` performs exactly the same steps (2–5) in one command.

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
git clone --depth 1 -b v1.13.2 --recurse-submodules --shallow-submodules \
    https://github.com/ninja-build/ninja.git src/ninja
```

### 3. Apply the QNX patches

2 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/ninja < ports/ninja/patches/0001-aports-not-use-linux-specific.patch
patch -p1 -d src/ninja < ports/ninja/patches/0002-qnx-main-stack-size.patch
```

**[`0001-aports-not-use-linux-specific.patch`](patches/0001-aports-not-use-linux-specific.patch)** — QNX change from QNX's aports (core/ninja/not-use-linux-specific.patch).

> Taken from qnx-ports/aports core/ninja -- the APKBUILD the QNX Everywhere 8.0.4r1
> image's package is built from.

Touches: `src/disk_interface.cc`, `src/util.cc` · Upstream status: QNX-specific

**[`0002-qnx-main-stack-size.patch`](patches/0002-qnx-main-stack-size.patch)** — Give ninja an 8 MiB main stack: DepsLog::Load needs 512 KiB of it

Touches: `CMakeLists.txt` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/ninja -B build/$QNX_ARCH/ninja -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DBUILD_TESTING=OFF \
      -DNINJA_BUILD_BINARY=ON
cmake --build build/$QNX_ARCH/ninja -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/ninja
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- Ninja, the build tool, for the target. Version as in the QNX Everywhere image.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH ninja`.

### 5. What it installs

1 files under `/usr/local`, 1 programs.

```
/usr/local/bin/ninja
```

The complete list is `stage/<arch>/.manifest/ninja` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa ninja
ls dists/8.0/*/ | grep '^ninja-'
```

This writes `ninja-<ver>-r0.tar.gz` (run time) and `ninja-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add ninja
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/ninja-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/ninja-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_ninja`](../../tests/src/) links ninja the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-ninja`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-ninja
/usr/local/bin/qnx-port-tests/test_ninja
```

```
== ninja ==
  ok   ...
PASS ninja
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_ninja` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_ninja`](../../tests/src/) -- a program linked against ninja the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - first build
   - all.txt = QNX ONE TWO
   - second run: no work to do
   - implicit dependency hdr.txt rebuilt b.up
   - a.up left alone
   - -t targets all
   - -t query all.txt (inputs and outputs)
   - -t commands a.up
   - -t clean removed outputs
   - -n dry run builds nothing

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | ninja 1.13.1-r0 | ✅ PASS | 2026-10-31 | [log](../../tests/logs/aarch64le/ninja-1.13.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | ninja 1.13.1-r1 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/ninja-1.13.1-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ninja 1.13.1-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/aarch64le/ninja-1.13.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ninja 1.13.1-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/aarch64le/ninja-1.13.1-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ninja 1.13.2-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/aarch64le/ninja-1.13.2-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | ninja 1.13.1-r0 | ✅ PASS | 2026-10-31 | [log](../../tests/logs/x86_64/ninja-1.13.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | ninja 1.13.1-r1 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/ninja-1.13.1-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ninja 1.13.1-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/ninja-1.13.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ninja 1.13.1-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/ninja-1.13.1-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ninja 1.13.2-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/x86_64/ninja-1.13.2-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.13.2**. Kept from earlier: `1.13.1` ([recipe and patches](versions/1.13.1/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add ninja=<version>`), sources in `ported/ninja/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates ninja`; port one with `scripts/port-update ninja`.

<details><summary>recipe.sh</summary>

```bash
# Ninja, the build tool, for the target. Version as in the QNX Everywhere image.
VERSION=1.13.2; GIT=https://github.com/ninja-build/ninja.git; REF=v1.13.2
CMAKE_ARGS_EXTRA=( -DBUILD_TESTING=OFF -DNINJA_BUILD_BINARY=ON )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
