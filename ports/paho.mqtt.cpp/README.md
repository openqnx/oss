# paho.mqtt.cpp 1.7.0

> Eclipse Paho MQTT client library for C++

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/eclipse-paho/paho.mqtt.cpp.git (tag `v1.7.0`) |
| Build system | CMake |
| QNX patches | 0 |
| Build dependencies | [`paho.mqtt.c`](../paho.mqtt.c/) |
| Run-time dependencies | [`openssl`](../openssl/) [`paho.mqtt.c`](../paho.mqtt.c/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_paho_mqtt_cpp`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `paho.mqtt.cpp` (programs, shared libraries, run-time data) and `paho.mqtt.cpp-dev` (headers, pkg-config/CMake files, static libraries; needs `paho.mqtt.cpp`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`paho.mqtt.cpp`](https://openqnx.github.io/oss/package/x86_64/paho.mqtt.cpp.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/paho.mqtt.cpp.html)) · [`paho.mqtt.cpp-dev`](https://openqnx.github.io/oss/package/x86_64/paho.mqtt.cpp-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/paho.mqtt.cpp-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add paho.mqtt.cpp` (dependencies come along); one version: `apk add paho.mqtt.cpp=<version>` | `apk del paho.mqtt.cpp` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install paho.mqtt.cpp` (dependencies first) | `oss-get remove paho.mqtt.cpp` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`paho.mqtt.cpp-dev` the same way, by its own name (`apk add paho.mqtt.cpp-dev`, `oss-get install paho.mqtt.cpp-dev`, by hand with its own file and list `paho.mqtt.cpp-dev.list`); remove it before `paho.mqtt.cpp`, which it needs.

```sh
# on the QNX target, as root
apk add paho.mqtt.cpp paho.mqtt.cpp-dev
apk add qnx-test-paho-mqtt-cpp && /usr/local/bin/qnx-port-tests/test_paho_mqtt_cpp    # its on-target test, from tests-8.0.6-<arch>-p
apk del paho.mqtt.cpp paho.mqtt.cpp-dev qnx-test-paho-mqtt-cpp
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/paho.mqtt.cpp.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/paho.mqtt.cpp.list
rm var/lib/manual/paho.mqtt.cpp.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild paho.mqtt.cpp` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (2 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild paho.mqtt.c
```

<details><summary>Full build chain (2)</summary>

[`openssl`](../openssl/) [`paho.mqtt.c`](../paho.mqtt.c/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b v1.7.0 --recurse-submodules --shallow-submodules \
    https://github.com/eclipse-paho/paho.mqtt.cpp.git src/paho.mqtt.cpp
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/paho.mqtt.cpp -B build/$QNX_ARCH/paho.mqtt.cpp -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DPAHO_BUILD_SHARED=ON \
      -DPAHO_BUILD_STATIC=ON \
      -DPAHO_WITH_MQTT_C=OFF \
      -DPAHO_WITH_SSL=ON \
      -DPAHO_BUILD_SAMPLES=OFF \
      -DPAHO_BUILD_TESTS=OFF \
      -DPAHO_BUILD_DOCUMENTATION=OFF \
      -DOPENSSL_ROOT_DIR="$STAGE$PREFIX"
cmake --build build/$QNX_ARCH/paho.mqtt.cpp -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/paho.mqtt.cpp
```

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH paho.mqtt.cpp`.

### 5. What it installs

38 files under `/usr/local`: 3 shared-library entries, 30 headers.

```
/usr/local/lib/libpaho-mqttpp3.so
/usr/local/lib/libpaho-mqttpp3.so.1
/usr/local/lib/libpaho-mqttpp3.so.1.7.0
```

The complete list is `stage/<arch>/.manifest/paho.mqtt.cpp` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa paho.mqtt.cpp
ls dists/8.0/*/ | grep '^paho.mqtt.cpp-'
```

This writes `paho.mqtt.cpp-<ver>-r0.tar.gz` (run time) and `paho.mqtt.cpp-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add paho.mqtt.cpp
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/paho.mqtt.cpp-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/paho.mqtt.cpp-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_paho_mqtt_cpp`](../../tests/src/) links paho.mqtt.cpp the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-paho-mqtt-cpp`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-p`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-paho-mqtt-cpp
/usr/local/bin/qnx-port-tests/test_paho_mqtt_cpp
```

```
== paho.mqtt.cpp ==
  ok   ...
PASS paho.mqtt.cpp
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_paho_mqtt_cpp` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_paho_mqtt_cpp`](../../tests/src/) -- a program linked against paho.mqtt.cpp the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - mosquitto broker listening on 127.0.0.1
   - message object
   - client created, not connected
   - connected to the broker
   - subscribed to qnx/test/# at QoS 1
   - QoS 1 publish acknowledged (PUBACK)
   - own message received through the broker
   - delivered at QoS 1
   - binary payload (with NUL bytes) intact
   - retained publish
   - second client connected
   - late subscriber receives the retained message
   - second client disconnected
   - disconnected
   - connect to a port without a broker fails

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64 virt (mkqnximage image + SDP runtime libraries) | bundle | – | ✅ PASS | 2026-10-30 | – |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | paho.mqtt.cpp 1.5.2-r0 | ✅ PASS | 2026-10-31 | [log](../../tests/logs/aarch64le/paho.mqtt.cpp-1.5.2-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | paho.mqtt.cpp 1.5.2-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/paho.mqtt.cpp-1.5.2-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | paho.mqtt.cpp 1.5.2-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/aarch64le/paho.mqtt.cpp-1.5.2-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | paho.mqtt.cpp 1.6.0-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/aarch64le/paho.mqtt.cpp-1.6.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | paho.mqtt.cpp 1.6.0-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/aarch64le/paho.mqtt.cpp-1.6.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | paho.mqtt.cpp 1.7.0-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/aarch64le/paho.mqtt.cpp-1.7.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | paho.mqtt.cpp 1.7.0-r1 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/paho.mqtt.cpp-1.7.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | paho.mqtt.cpp 1.7.0-r2 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/paho.mqtt.cpp-1.7.0-r2.log) |
| x86_64 | QEMU x86_64 (mkqnximage image + SDP runtime libraries) | bundle | – | ✅ PASS | 2026-10-30 | – |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | paho.mqtt.cpp 1.5.2-r0 | ✅ PASS | 2026-10-31 | [log](../../tests/logs/x86_64/paho.mqtt.cpp-1.5.2-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | paho.mqtt.cpp 1.5.2-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/paho.mqtt.cpp-1.5.2-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | paho.mqtt.cpp 1.5.2-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/x86_64/paho.mqtt.cpp-1.5.2-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | paho.mqtt.cpp 1.6.0-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/paho.mqtt.cpp-1.6.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | paho.mqtt.cpp 1.6.0-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/paho.mqtt.cpp-1.6.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | paho.mqtt.cpp 1.7.0-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/x86_64/paho.mqtt.cpp-1.7.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | paho.mqtt.cpp 1.7.0-r1 | ✅ PASS | 2026-12-23 | [log](../../tests/logs/8.0.6/x86_64/paho.mqtt.cpp-1.7.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | paho.mqtt.cpp 1.7.0-r2 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/paho.mqtt.cpp-1.7.0-r2.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.7.0**. Kept from earlier: `1.5.2` ([recipe and patches](versions/1.5.2/)), `1.6.0` ([recipe and patches](versions/1.6.0/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add paho.mqtt.cpp=<version>`), sources in `ported/paho.mqtt.cpp/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates paho.mqtt.cpp`; port one with `scripts/port-update paho.mqtt.cpp`.

<details><summary>recipe.sh</summary>

```bash
VERSION=1.7.0; GIT=https://github.com/eclipse-paho/paho.mqtt.cpp.git; REF=v1.7.0
DEPS="paho.mqtt.c"
CMAKE_ARGS_EXTRA=( -DPAHO_BUILD_SHARED=ON -DPAHO_BUILD_STATIC=ON
                   -DPAHO_WITH_MQTT_C=OFF -DPAHO_WITH_SSL=ON
                   -DPAHO_BUILD_SAMPLES=OFF -DPAHO_BUILD_TESTS=OFF
                   -DPAHO_BUILD_DOCUMENTATION=OFF
                   -DOPENSSL_ROOT_DIR="$STAGE$PREFIX" )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
