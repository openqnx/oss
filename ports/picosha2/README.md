# picosha2 1.0.1-git-20250712

> Header-only SHA-256 implementation for C++

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://github.com/julianoes/PicoSHA2.git |
| Build system | CMake |
| QNX patches | 0 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_picosha2`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `picosha2-dev` -- header-only: there is no run-time package, the -dev package is the whole component (headers, pkg-config/CMake files).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`picosha2-dev`](https://openqnx.github.io/oss/package/x86_64/picosha2-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/picosha2-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add picosha2-dev` (dependencies come along); one version: `apk add picosha2-dev=<version>` | `apk del picosha2-dev` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install picosha2-dev` (dependencies first) | `oss-get remove picosha2-dev` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-picosha2 && /usr/local/bin/qnx-port-tests/test_picosha2    # its on-target test, from tests-8.0.6-<arch>-p
apk del picosha2-dev qnx-test-picosha2
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/picosha2-dev.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/picosha2-dev.list
rm var/lib/manual/picosha2-dev.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild picosha2` performs exactly the same steps (2–5) in one command.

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
    https://github.com/julianoes/PicoSHA2.git src/picosha2
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/picosha2 -B build/$QNX_ARCH/picosha2 -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DPICOSHA2_TEST=OFF \
      -DPICOSHA2_EXAMPLE=OFF
cmake --build build/$QNX_ARCH/picosha2 -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/picosha2
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- picosha2: a header-only SHA-256 implementation in C++ (picosha2::hash256, hash256_hex_string, and a streaming hash256_one_by_one). libmavlike and MAVSDK use it for MAVLink 2 message signing. This is the fork MAVSDK builds against: upstream PicoSHA2 (okdshin) plus a CMake install step, which adds the picosha2Config.cmake that find_package(picosha2) needs. The fork has no release tags, so its commit is pinned; 1.0.1 is the version its CMake package reports, the date that of the commit.
- Nothing is compiled: the example programs and the test stay off (the default).

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH picosha2`.

### 5. What it installs

4 files under `/usr/local`, 1 headers.

The complete list is `stage/<arch>/.manifest/picosha2` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa picosha2
ls dists/8.0/*/ | grep '^picosha2-'
```

This writes `picosha2-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add picosha2
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/picosha2-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/picosha2-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_picosha2`](../../tests/src/) links picosha2 the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-picosha2`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-p`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-picosha2
/usr/local/bin/qnx-port-tests/test_picosha2
```

```
== picosha2 ==
  ok   ...
PASS picosha2
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_picosha2` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_picosha2`](../../tests/src/) -- a program linked against picosha2 the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - SHA-256 of the empty string
   - SHA-256 of \"abc\"
   - SHA-256 of the 56-byte vector (two blocks)
   - digest bytes
   - bytes_to_hex_string
   - streaming hasher, one million 'a'

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | picosha2 1.0.1_git20250712-r0 | ✅ PASS | 2026-12-10 | [log](../../tests/logs/8.0.6/aarch64le/picosha2-1.0.1_git20250712-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | picosha2 1.0.1_git20250712-r1 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/aarch64le/picosha2-1.0.1_git20250712-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | picosha2 1.0.1_git20250712-r0 | ✅ PASS | 2026-12-10 | [log](../../tests/logs/8.0.6/x86_64/picosha2-1.0.1_git20250712-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | picosha2 1.0.1_git20250712-r1 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/picosha2-1.0.1_git20250712-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.0.1-git-20250712**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add picosha2=<version>`), sources in `ported/picosha2/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates picosha2`; port one with `scripts/port-update picosha2`.

<details><summary>recipe.sh</summary>

```bash
# picosha2: a header-only SHA-256 implementation in C++ (picosha2::hash256,
# hash256_hex_string, and a streaming hash256_one_by_one). libmavlike and
# MAVSDK use it for MAVLink 2 message signing.
# This is the fork MAVSDK builds against: upstream PicoSHA2 (okdshin) plus a
# CMake install step, which adds the picosha2Config.cmake that
# find_package(picosha2) needs. The fork has no release tags, so its commit is
# pinned; 1.0.1 is the version its CMake package reports, the date that of
# the commit.
VERSION=1.0.1-git-20250712; GIT=https://github.com/julianoes/PicoSHA2.git; COMMIT=1bf940d8a03bb752604fbb366d47b97b50b9e6ce
DEPS=""
BUILDSYS=cmake
# Nothing is compiled: the example programs and the test stay off (the default).
CMAKE_ARGS_EXTRA=( -DPICOSHA2_TEST=OFF -DPICOSHA2_EXAMPLE=OFF )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
