# micro-xrce-dds-agent 3.0.2

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/eProsima/Micro-XRCE-DDS-Agent.git (tag `v3.0.2`) |
| Build system | CMake |
| QNX patches | 1 |
| Build dependencies | [`fastcdr`](../fastcdr/) [`spdlog`](../spdlog/) |
| Run-time dependencies | [`fastcdr`](../fastcdr/) [`fmt`](../fmt/) [`spdlog`](../spdlog/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_micro_xrce_dds_agent`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `micro-xrce-dds-agent` (programs, shared libraries, run-time data) and `micro-xrce-dds-agent-dev` (headers, pkg-config/CMake files, static libraries; needs `micro-xrce-dds-agent`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`micro-xrce-dds-agent`](https://openqnx.github.io/oss/package/x86_64/micro-xrce-dds-agent.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/micro-xrce-dds-agent.html)) · [`micro-xrce-dds-agent-dev`](https://openqnx.github.io/oss/package/x86_64/micro-xrce-dds-agent-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/micro-xrce-dds-agent-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add micro-xrce-dds-agent` (dependencies come along); one version: `apk add micro-xrce-dds-agent=<version>` | `apk del micro-xrce-dds-agent` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install micro-xrce-dds-agent` (dependencies first) | `oss-get remove micro-xrce-dds-agent` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`micro-xrce-dds-agent-dev` the same way, by its own name (`apk add micro-xrce-dds-agent-dev`, `oss-get install micro-xrce-dds-agent-dev`, by hand with its own file and list `micro-xrce-dds-agent-dev.list`); remove it before `micro-xrce-dds-agent`, which it needs.

```sh
# on the QNX target, as root
apk add micro-xrce-dds-agent micro-xrce-dds-agent-dev
apk add qnx-test-micro-xrce-dds-agent && /usr/local/bin/qnx-port-tests/test_micro_xrce_dds_agent    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del micro-xrce-dds-agent micro-xrce-dds-agent-dev qnx-test-micro-xrce-dds-agent
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/micro-xrce-dds-agent.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/micro-xrce-dds-agent.list
rm var/lib/manual/micro-xrce-dds-agent.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild micro-xrce-dds-agent` performs exactly the same steps (2–5) in one command.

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
./scripts/qnxbuild fastcdr spdlog
```

<details><summary>Full build chain (3)</summary>

[`fastcdr`](../fastcdr/) [`fmt`](../fmt/) [`spdlog`](../spdlog/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b v3.0.2 --recurse-submodules --shallow-submodules \
    https://github.com/eProsima/Micro-XRCE-DDS-Agent.git src/micro-xrce-dds-agent
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/micro-xrce-dds-agent < ports/micro-xrce-dds-agent/patches/0001-qnx-port.patch
```

**[`0001-qnx-port.patch`](patches/0001-qnx-port.patch)** — Build the agent for QNX with the system Fast CDR/spdlog and without Fast DDS: (1) the POSIX ("Linux") UDP/TCP/serial/pseudo-terminal transports are chosen for Linux, Android and Darwin only -- QNX takes them too; (2) Root.cpp includes a Fast DDS header even when the Fast DDS middleware is off, which pulled the staged Fast DDS 2.x headers and their undefined fastrtps::Time_t into the library -- include it only with UAGENT_FAST_PROFILE; (3) the system spdlog uses fmt 11, which no longer formats types through operator<< on its own -- the endpoint and TransportAddress types the log lines print get fmt::ostream_formatter specializations; (4) QNX termios has no CRTSCTS (it is IHFLOW | OHFLOW) and no B230400 and up (its speed_t is the rate itself, so the custom-rate branch gives those), and MultiSerialAgentLinux.hpp needs <sys/select.h> for fd_set.

Touches: `CMakeLists.txt`, `include/uxr/agent/logger/Logger.hpp`, `include/uxr/agent/transport/serial/MultiSerialAgentLinux.hpp`, `include/uxr/agent/transport/serial/baud_rate_table_linux.h`, `include/uxr/agent/utils/ArgumentParser.hpp`, `src/cpp/Root.cpp` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/micro-xrce-dds-agent -B build/$QNX_ARCH/micro-xrce-dds-agent -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DBUILD_TESTING=OFF \
      -DUAGENT_SUPERBUILD=OFF \
      -DUAGENT_USE_SYSTEM_FASTCDR=ON \
      -DUAGENT_USE_SYSTEM_LOGGER=ON \
      -DUAGENT_FAST_PROFILE=OFF \
      -DUAGENT_P2P_PROFILE=OFF \
      -DUAGENT_SOCKETCAN_PROFILE=OFF \
      -DUAGENT_BUILD_TESTS=OFF
cmake --build build/$QNX_ARCH/micro-xrce-dds-agent -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/micro-xrce-dds-agent
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- micro-xrce-dds-agent: the agent (broker) of eProsima Micro XRCE-DDS: microcontroller clients reach it over UDP, TCP or serial. Ported by request; see ports/micro-xrce-dds-agent/README.md.
- Fast CDR (serialisation) and spdlog (logging) from this repository instead of the superbuild, which clones and builds its own copies during the build.
- UAGENT_SUPERBUILD=OFF with the system Fast CDR and spdlog: no downloads while building. UAGENT_FAST_PROFILE=OFF: agent 3.x needs Fast DDS 3; the Fast DDS here is 2.14 (the ROS 2 Jazzy one). The agent keeps its own "ced" middleware, which relays data between XRCE clients without DDS. UAGENT_P2P_PROFILE=OFF: it needs the Micro XRCE-DDS client library (and Micro CDR), not ported. UAGENT_SOCKETCAN_PROFILE=OFF: Linux SocketCAN; QNX has no AF_CAN.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH micro-xrce-dds-agent`.

### 5. What it installs

93 files under `/usr/local`: 3 shared-library entries, 1 programs, 84 headers.

```
/usr/local/lib/libmicroxrcedds_agent.so
/usr/local/lib/libmicroxrcedds_agent.so.3.0
/usr/local/lib/libmicroxrcedds_agent.so.3.0.2
/usr/local/bin/MicroXRCEAgent
```

The complete list is `stage/<arch>/.manifest/micro-xrce-dds-agent` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa micro-xrce-dds-agent
ls dists/8.0/*/ | grep '^micro-xrce-dds-agent-'
```

This writes `micro-xrce-dds-agent-<ver>-r0.tar.gz` (run time) and `micro-xrce-dds-agent-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add micro-xrce-dds-agent
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/micro-xrce-dds-agent-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/micro-xrce-dds-agent-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_micro_xrce_dds_agent`](../../tests/src/) links micro-xrce-dds-agent the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-micro-xrce-dds-agent`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-micro-xrce-dds-agent
/usr/local/bin/qnx-port-tests/test_micro_xrce_dds_agent
```

```
== micro-xrce-dds-agent ==
  ok   ...
PASS micro-xrce-dds-agent
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_micro_xrce_dds_agent` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_micro_xrce_dds_agent`](../../tests/src/) -- a program linked against micro-xrce-dds-agent the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - create client (CED middleware)
   - create participant 1
   - same participant again: ALREADY_EXISTS_ERROR
   - create topic 1 in participant 1
   - participant in an unknown client: UNKNOWN_REFERENCE_ERROR
   - delete topic
   - delete participant
   - delete it again: UNKNOWN_REFERENCE_ERROR
   - delete client
   - client is gone

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | micro-xrce-dds-agent 3.0.2-r0 | ✅ PASS | 2026-12-08 | [log](../../tests/logs/8.0.6/aarch64le/micro-xrce-dds-agent-3.0.2-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | micro-xrce-dds-agent 3.0.2-r1 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/micro-xrce-dds-agent-3.0.2-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | micro-xrce-dds-agent 3.0.2-r0 | ✅ PASS | 2026-12-08 | [log](../../tests/logs/8.0.6/x86_64/micro-xrce-dds-agent-3.0.2-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | micro-xrce-dds-agent 3.0.2-r1 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/micro-xrce-dds-agent-3.0.2-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **3.0.2**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add micro-xrce-dds-agent=<version>`), sources in `ported/micro-xrce-dds-agent/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates micro-xrce-dds-agent`; port one with `scripts/port-update micro-xrce-dds-agent`.

<details><summary>recipe.sh</summary>

```bash
# micro-xrce-dds-agent: the agent (broker) of eProsima Micro XRCE-DDS: microcontroller clients reach it over UDP, TCP or serial. Ported by request; see ports/micro-xrce-dds-agent/README.md.
VERSION=3.0.2; GIT=https://github.com/eProsima/Micro-XRCE-DDS-Agent.git; REF=v3.0.2
# Fast CDR (serialisation) and spdlog (logging) from this repository instead
# of the superbuild, which clones and builds its own copies during the build.
DEPS="fastcdr spdlog"
BUILDSYS=cmake
# UAGENT_SUPERBUILD=OFF with the system Fast CDR and spdlog: no downloads
# while building.
# UAGENT_FAST_PROFILE=OFF: agent 3.x needs Fast DDS 3; the Fast DDS here is
# 2.14 (the ROS 2 Jazzy one). The agent keeps its own "ced" middleware, which
# relays data between XRCE clients without DDS.
# UAGENT_P2P_PROFILE=OFF: it needs the Micro XRCE-DDS client library (and
# Micro CDR), not ported.
# UAGENT_SOCKETCAN_PROFILE=OFF: Linux SocketCAN; QNX has no AF_CAN.
CMAKE_ARGS_EXTRA=( -DBUILD_TESTING=OFF -DUAGENT_SUPERBUILD=OFF -DUAGENT_USE_SYSTEM_FASTCDR=ON
                   -DUAGENT_USE_SYSTEM_LOGGER=ON -DUAGENT_FAST_PROFILE=OFF -DUAGENT_P2P_PROFILE=OFF
                   -DUAGENT_SOCKETCAN_PROFILE=OFF -DUAGENT_BUILD_TESTS=OFF )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
