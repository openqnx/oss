# gz-utils 4.0.0

> Gazebo utilities: environment and subprocess helpers, command-line (CLI11) and logging (spdlog) components

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/gazebosim/gz-utils.git (tag `gz-utils4_4.0.0`) |
| Build system | CMake |
| QNX patches | 0 |
| Build dependencies | [`gz-cmake`](../gz-cmake/) [`cli11`](../cli11/) [`spdlog`](../spdlog/) |
| Run-time dependencies | [`fmt`](../fmt/) [`spdlog`](../spdlog/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_gz_utils`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `gz-utils` (programs, shared libraries, run-time data) and `gz-utils-dev` (headers, pkg-config/CMake files, static libraries; needs `gz-utils`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`gz-utils`](https://openqnx.github.io/oss/package/x86_64/gz-utils.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/gz-utils.html)) · [`gz-utils-dev`](https://openqnx.github.io/oss/package/x86_64/gz-utils-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/gz-utils-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add gz-utils` (dependencies come along); one version: `apk add gz-utils=<version>` | `apk del gz-utils` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install gz-utils` (dependencies first) | `oss-get remove gz-utils` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`gz-utils-dev` the same way, by its own name (`apk add gz-utils-dev`, `oss-get install gz-utils-dev`, by hand with its own file and list `gz-utils-dev.list`); remove it before `gz-utils`, which it needs.

```sh
# on the QNX target, as root
apk add gz-utils gz-utils-dev
apk add qnx-test-gz-utils && /usr/local/bin/qnx-port-tests/test_gz_utils    # its on-target test, from tests-8.0.6-<arch>-g
apk del gz-utils gz-utils-dev qnx-test-gz-utils
```

By hand (B-2), from the release `packages-8.0.6-<arch>-g`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-g/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/gz-utils.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/gz-utils.list
rm var/lib/manual/gz-utils.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild gz-utils` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (4 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild gz-cmake cli11 spdlog
```

<details><summary>Full build chain (4)</summary>

[`cli11`](../cli11/) [`fmt`](../fmt/) [`gz-cmake`](../gz-cmake/) [`spdlog`](../spdlog/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b gz-utils4_4.0.0 --recurse-submodules --shallow-submodules \
    https://github.com/gazebosim/gz-utils.git src/gz-utils
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/gz-utils -B build/$QNX_ARCH/gz-utils -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DBUILD_DOCS=OFF \
      -DGZ_UTILS_VENDOR_CLI11=OFF
cmake --build build/$QNX_ARCH/gz-utils -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/gz-utils
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- gz-utils: Gazebo's basic utilities -- the ImplPtr/environment/subprocess helpers, the "cli" component (CLI11 helpers for the gz-* command-line tools) and the "log" component (spdlog sinks Gazebo logs through).
- The cli component takes this tree's CLI11 rather than the copy in vendor/CLI11 (GZ_UTILS_VENDOR_CLI11 off, upstream's default): one CLI11.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH gz-utils`.

### 5. What it installs

60 files under `/usr/local`: 6 shared-library entries, 37 headers.

```
/usr/local/lib/libgz-utils-log.so
/usr/local/lib/libgz-utils-log.so.4
/usr/local/lib/libgz-utils-log.so.4.0.0
/usr/local/lib/libgz-utils.so
/usr/local/lib/libgz-utils.so.4
/usr/local/lib/libgz-utils.so.4.0.0
```

The complete list is `stage/<arch>/.manifest/gz-utils` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa gz-utils
ls dists/8.0/*/ | grep '^gz-utils-'
```

This writes `gz-utils-<ver>-r0.tar.gz` (run time) and `gz-utils-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add gz-utils
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/gz-utils-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/gz-utils-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_gz_utils`](../../tests/src/) links gz-utils the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-gz-utils`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-g`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-gz-utils
/usr/local/bin/qnx-port-tests/test_gz_utils
```

```
== gz-utils ==
  ok   ...
PASS gz-utils
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_gz_utils` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_gz_utils`](../../tests/src/) -- a program linked against gz-utils the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - config.hh: major version 4
   - setenv(name, value)
   - env(name, value): reads it back
   - setenv to an empty value
   - env: set-but-empty is 'not found' by default
   - env(..., allowEmpty=true): found, empty
   - unsetenv
   - env: unknown variable not found
   - envStringsToMap: split at the first '=', skip entries without one
   - envMapToStrings: KEY=VALUE, sorted by key
   - setenv(map)
   - env(): whole environment
   - printenv: KEY=VALUE lines
   - clearenv
   - after clearenv: environment empty
   - setenv(map) restores the environment
   - Subprocess::Join: exit status
   - Subprocess::Stdout
   - Subprocess::Stderr
   - Subprocess::Alive: false after Join
   - Subprocess with its own environment (map)
   - Subprocess with its own environment (KEY=VALUE strings)
   - Subprocess inherits the environment by default
   - Subprocess::Alive: running process
   - Subprocess::Terminate: process gone (Alive false)
   - ... and 14 more

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gz-utils 4.0.0-r0 | ✅ PASS | 2026-12-15 | [log](../../tests/logs/8.0.6/aarch64le/gz-utils-4.0.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gz-utils 4.0.0-r0 | ✅ PASS | 2026-12-15 | [log](../../tests/logs/8.0.6/x86_64/gz-utils-4.0.0-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **4.0.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add gz-utils=<version>`), sources in `ported/gz-utils/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates gz-utils`; port one with `scripts/port-update gz-utils`.

<details><summary>recipe.sh</summary>

```bash
# gz-utils: Gazebo's basic utilities -- the ImplPtr/environment/subprocess
# helpers, the "cli" component (CLI11 helpers for the gz-* command-line
# tools) and the "log" component (spdlog sinks Gazebo logs through).
VERSION=4.0.0; GIT=https://github.com/gazebosim/gz-utils.git; REF=gz-utils4_4.0.0
DEPS="gz-cmake cli11 spdlog"
# The cli component takes this tree's CLI11 rather than the copy in
# vendor/CLI11 (GZ_UTILS_VENDOR_CLI11 off, upstream's default): one CLI11.
CMAKE_ARGS_EXTRA=( -DBUILD_DOCS=OFF -DGZ_UTILS_VENDOR_CLI11=OFF )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
