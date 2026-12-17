# open-amp 2026.10.1

> OpenAMP framework for asymmetric multiprocessing (remoteproc, RPMsg)

**🟡 Runtime-standalone** — Needs other components **to build** (listed below), but what it installs runs on the target **on its own**.

| | |
|---|---|
| Upstream | https://github.com/OpenAMP/open-amp.git (tag `v2026.10.1`) |
| Build system | CMake |
| QNX patches | 0 |
| Build dependencies | [`libmetal`](../libmetal/) |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_open_amp`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `open-amp-dev` -- header-only: there is no run-time package, the -dev package is the whole component (headers, pkg-config/CMake files).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`open-amp-dev`](https://openqnx.github.io/oss/package/x86_64/open-amp-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/open-amp-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add open-amp-dev` (dependencies come along); one version: `apk add open-amp-dev=<version>` | `apk del open-amp-dev` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install open-amp-dev` (dependencies first) | `oss-get remove open-amp-dev` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-open-amp && /usr/local/bin/qnx-port-tests/test_open_amp    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del open-amp-dev qnx-test-open-amp
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/open-amp-dev.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/open-amp-dev.list
rm var/lib/manual/open-amp-dev.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild open-amp` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (1 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild libmetal
```

### 2. Get the upstream source

```bash
git clone --depth 1 -b v2026.10.1 --recurse-submodules --shallow-submodules \
    https://github.com/OpenAMP/open-amp.git src/open-amp
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/open-amp -B build/$QNX_ARCH/open-amp -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DWITH_APPS=OFF \
      -DWITH_PROXY=OFF
cmake --build build/$QNX_ARCH/open-amp -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/open-amp
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- qnx-ports/open-amp's qnx-v2024.10.0 branch is identical to upstream v2024.10.0: it builds for QNX unmodified.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH open-amp`.

### 5. What it installs

16 files under `/usr/local`, 15 headers.

The complete list is `stage/<arch>/.manifest/open-amp` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa open-amp
ls dists/8.0/*/ | grep '^open-amp-'
```

This writes `open-amp-<ver>-r0.tar.gz` (run time) and `open-amp-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add open-amp
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/open-amp-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/open-amp-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_open_amp`](../../tests/src/) links open-amp the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-open-amp`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-open-amp
/usr/local/bin/qnx-port-tests/test_open_amp
```

```
== open-amp ==
  ok   ...
PASS open-amp
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_open_amp` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_open_amp`](../../tests/src/) -- a program linked against open-amp the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - metal_init
   - vrings fit their slots
   - virtio driver and device created on one resource table
   - both vrings set up on both sides
   - host (driver) rpmsg device: buffers posted, DRIVER_OK
   - remote (device) rpmsg device: saw the driver ready
   - payload size 496 bytes
   - remote endpoint qnx-echo created
   - name service: host bound an endpoint to it
   - 3 messages host -> remote -> host, upper-cased
   - remote learned the host's address
   - 40 more round trips: buffers recycled through the vrings
   - destroying the remote endpoint unbound the host's

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | open-amp 2024.10.0-r0 | ✅ PASS | 2026-10-31 | [log](../../tests/logs/aarch64le/open-amp-2024.10.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | open-amp 2024.10.0-r2 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/open-amp-2024.10.0-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | open-amp 2024.10.0-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/aarch64le/open-amp-2024.10.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | open-amp 2026.10.0-r0 | ✅ PASS | 2026-11-23 | [log](../../tests/logs/8.0.6/aarch64le/open-amp-2026.10.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | open-amp 2026.10.0-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/aarch64le/open-amp-2026.10.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | open-amp 2026.10.1-r0 | ✅ PASS | 2026-12-17 | [log](../../tests/logs/8.0.6/aarch64le/open-amp-2026.10.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | open-amp 2024.10.0-r0 | ✅ PASS | 2026-10-31 | [log](../../tests/logs/x86_64/open-amp-2024.10.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | open-amp 2024.10.0-r2 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/open-amp-2024.10.0-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | open-amp 2024.10.0-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/x86_64/open-amp-2024.10.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | open-amp 2026.10.0-r0 | ✅ PASS | 2026-11-23 | [log](../../tests/logs/8.0.6/x86_64/open-amp-2026.10.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | open-amp 2026.10.0-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/open-amp-2026.10.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | open-amp 2026.10.1-r0 | ✅ PASS | 2026-12-17 | [log](../../tests/logs/8.0.6/x86_64/open-amp-2026.10.1-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **2026.10.1**. Kept from earlier: `2024.10.0` ([recipe and patches](versions/2024.10.0/)), `2026.10.0` ([recipe and patches](versions/2026.10.0/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add open-amp=<version>`), sources in `ported/open-amp/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates open-amp`; port one with `scripts/port-update open-amp`.

<details><summary>recipe.sh</summary>

```bash
# qnx-ports/open-amp's qnx-v2024.10.0 branch is identical to upstream v2024.10.0:
# it builds for QNX unmodified.
VERSION=2026.10.1; GIT=https://github.com/OpenAMP/open-amp.git; REF=v2026.10.1
DEPS="libmetal"
CMAKE_ARGS_EXTRA=( -DWITH_APPS=OFF -DWITH_PROXY=OFF )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
