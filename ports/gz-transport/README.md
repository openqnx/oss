# gz-transport 15.2.1

> Gazebo transport: topics and services over ZeroMQ with multicast discovery, topic logging to SQLite, parameters, command-line tools

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/gazebosim/gz-transport.git (tag `gz-transport15_15.2.1`) |
| Build system | CMake |
| QNX patches | 1 |
| Build dependencies | [`gz-cmake`](../gz-cmake/) [`gz-utils`](../gz-utils/) [`gz-msgs`](../gz-msgs/) [`protobuf`](../protobuf/) [`libzmq`](../libzmq/) [`cppzmq`](../cppzmq/) [`libuuid`](../libuuid/) [`sqlite`](../sqlite/) |
| Run-time dependencies | [`abseil`](../abseil/) [`gz-math`](../gz-math/) [`gz-msgs`](../gz-msgs/) [`gz-utils`](../gz-utils/) [`libsodium`](../libsodium/) [`libuuid`](../libuuid/) [`libzmq`](../libzmq/) [`protobuf`](../protobuf/) [`sqlite`](../sqlite/) [`tinyxml2`](../tinyxml2/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_gz_transport`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `gz-transport` (programs, shared libraries, run-time data) and `gz-transport-dev` (headers, pkg-config/CMake files, static libraries; needs `gz-transport`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`gz-transport`](https://openqnx.github.io/oss/package/x86_64/gz-transport.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/gz-transport.html)) · [`gz-transport-dev`](https://openqnx.github.io/oss/package/x86_64/gz-transport-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/gz-transport-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add gz-transport` (dependencies come along); one version: `apk add gz-transport=<version>` | `apk del gz-transport` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install gz-transport` (dependencies first) | `oss-get remove gz-transport` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`gz-transport-dev` the same way, by its own name (`apk add gz-transport-dev`, `oss-get install gz-transport-dev`, by hand with its own file and list `gz-transport-dev.list`); remove it before `gz-transport`, which it needs.

```sh
# on the QNX target, as root
apk add gz-transport gz-transport-dev
apk add qnx-test-gz-transport && /usr/local/bin/qnx-port-tests/test_gz_transport    # its on-target test, from tests-8.0.6-<arch>-g
apk del gz-transport gz-transport-dev qnx-test-gz-transport
```

By hand (B-2), from the release `packages-8.0.6-<arch>-g`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-g/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/gz-transport.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/gz-transport.list
rm var/lib/manual/gz-transport.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild gz-transport` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (17 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild gz-cmake gz-utils gz-msgs protobuf libzmq cppzmq libuuid sqlite
```

<details><summary>Full build chain (17)</summary>

[`abseil`](../abseil/) [`cli11`](../cli11/) [`cppzmq`](../cppzmq/) [`eigen`](../eigen/) [`fmt`](../fmt/) [`gz-cmake`](../gz-cmake/) [`gz-math`](../gz-math/) [`gz-msgs`](../gz-msgs/) [`gz-utils`](../gz-utils/) [`libsodium`](../libsodium/) [`libuuid`](../libuuid/) [`libzmq`](../libzmq/) [`protobuf`](../protobuf/) [`spdlog`](../spdlog/) [`sqlite`](../sqlite/) [`tinyxml2`](../tinyxml2/) [`zlib`](../zlib/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b gz-transport15_15.2.1 --recurse-submodules --shallow-submodules \
    https://github.com/gazebosim/gz-transport.git src/gz-transport
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/gz-transport < ports/gz-transport/patches/0001-qnx-ifr-index.patch
```

**[`0001-qnx-ifr-index.patch`](patches/0001-qnx-ifr-index.patch)** — Read the SIOCGIFINDEX result from ifr_index on QNX.

> gz-transport's determineInterfaces() asks SIOCGIFINDEX for the index of each
> interface, to list one address per interface, and reads it from
> struct ifreq's ifr_ifindex: that is Linux's name. QNX's network stack is
> BSD-derived; its <net/if.h> calls the same field ifr_index (FreeBSD does
> too), so the file did not compile ("struct ifreq has no member named
> ifr_ifindex"). Map the Linux name to QNX's on QNX. SIOCGIFINDEX itself is
> the same request (<sys/sockio.h>) with the same meaning: one index per
> interface, shared by all its addresses.

Touches: `src/NetUtils.cc` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/gz-transport -B build/$QNX_ARCH/gz-transport -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DBUILD_DOCS=OFF \
      -DGZ_TRANSPORT_ENABLE_ZENOH=OFF \
      -DSKIP_PYBIND11=ON \
      -DPython3_EXECUTABLE=/usr/bin/python3
cmake --build build/$QNX_ARCH/gz-transport -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/gz-transport
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- gz-transport: Gazebo's middleware -- topics (publish/subscribe of gz-msgs messages) and services between processes, discovered over UDP multicast and carried by ZeroMQ, plus the "log" component (record and play back topics to and from SQLite files), the "parameters" component and the gz-transport command-line tools (topic, service, log).
- Zenoh (Jetty's optional second implementation) is off: no zenoh-c/zenoh-cpp here; ZeroMQ, upstream's default, carries everything. No Python bindings. The build machine's python3 by name (the project looks for one; FindPython3 would otherwise find the SDP's QNX python3 and fail to run it).

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH gz-transport`.

### 5. What it installs

86 files under `/usr/local`: 9 shared-library entries, 48 headers.

```
/usr/local/lib/libgz-transport-log.so
/usr/local/lib/libgz-transport-log.so.15
/usr/local/lib/libgz-transport-log.so.15.2.1
/usr/local/lib/libgz-transport-parameters.so
/usr/local/lib/libgz-transport-parameters.so.15
/usr/local/lib/libgz-transport-parameters.so.15.2.1
/usr/local/lib/libgz-transport.so
/usr/local/lib/libgz-transport.so.15
/usr/local/lib/libgz-transport.so.15.2.1
```

The complete list is `stage/<arch>/.manifest/gz-transport` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa gz-transport
ls dists/8.0/*/ | grep '^gz-transport-'
```

This writes `gz-transport-<ver>-r0.tar.gz` (run time) and `gz-transport-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add gz-transport
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/gz-transport-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/gz-transport-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_gz_transport`](../../tests/src/) links gz-transport the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-gz-transport`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-g`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-gz-transport
/usr/local/bin/qnx-port-tests/test_gz_transport
```

```
== gz-transport ==
  ok   ...
PASS gz-transport
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_gz_transport` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_gz_transport`](../../tests/src/) -- a program linked against gz-transport the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - TopicUtils::IsValidTopic
   - TopicUtils::IsValidNamespace
   - TopicUtils::IsValidPartition
   - TopicUtils::FullyQualifiedName (namespace + relative topic)
   - TopicUtils::FullyQualifiedName (absolute topic ignores namespace)
   - TopicUtils::DecomposeFullyQualifiedTopic
   - Node picks GZ_PARTITION
   - Subscribe (with MessageInfo)
   - Advertise<StringMsg> -> valid publisher
   - Publish -> local subscriber gets 3 messages in order
   - MessageInfo Topic / Type
   - Publish of the wrong message type is refused
   - SubscribedTopics
   - TopicList contains the advertised topic
   - Unsubscribe
   - no delivery after Unsubscribe
   - AdvertiseMessageOptions::SetMsgsPerSec(2): 20 quick messages -> 1..2 delivered
   - Advertise service
   - Request (blocking)
   - service without input
   - Request to a missing service times out
   - ServiceList contains the advertised service
   - AdvertisedServices / UnadvertiseSrv
   - log::Log::Open (in memory)
   - log::Log::InsertMessage
   - ... and 15 more

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gz-transport 15.2.1-r0 | ✅ PASS | 2026-12-15 | [log](../../tests/logs/8.0.6/aarch64le/gz-transport-15.2.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gz-transport 15.2.1-r1 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/aarch64le/gz-transport-15.2.1-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gz-transport 15.2.1-r2 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/aarch64le/gz-transport-15.2.1-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gz-transport 15.2.1-r0 | ✅ PASS | 2026-12-15 | [log](../../tests/logs/8.0.6/x86_64/gz-transport-15.2.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gz-transport 15.2.1-r1 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/x86_64/gz-transport-15.2.1-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gz-transport 15.2.1-r2 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/x86_64/gz-transport-15.2.1-r2.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **15.2.1**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add gz-transport=<version>`), sources in `ported/gz-transport/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates gz-transport`; port one with `scripts/port-update gz-transport`.

<details><summary>recipe.sh</summary>

```bash
# gz-transport: Gazebo's middleware -- topics (publish/subscribe of gz-msgs
# messages) and services between processes, discovered over UDP multicast and
# carried by ZeroMQ, plus the "log" component (record and play back topics to
# and from SQLite files), the "parameters" component and the gz-transport
# command-line tools (topic, service, log).
VERSION=15.2.1; GIT=https://github.com/gazebosim/gz-transport.git; REF=gz-transport15_15.2.1
DEPS="gz-cmake gz-utils gz-msgs protobuf libzmq cppzmq libuuid sqlite"
# Zenoh (Jetty's optional second implementation) is off: no zenoh-c/zenoh-cpp
# here; ZeroMQ, upstream's default, carries everything. No Python bindings.
# The build machine's python3 by name (the project looks for one; FindPython3
# would otherwise find the SDP's QNX python3 and fail to run it).
CMAKE_ARGS_EXTRA=( -DBUILD_DOCS=OFF -DGZ_TRANSPORT_ENABLE_ZENOH=OFF -DSKIP_PYBIND11=ON -DPython3_EXECUTABLE=/usr/bin/python3 )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
