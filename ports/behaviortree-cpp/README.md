# behaviortree-cpp 4.11.2

> Behavior trees in C++ for robots and games (BehaviorTree.CPP 4)

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/BehaviorTree/BehaviorTree.CPP.git (tag `4.11.2`) |
| Build system | CMake |
| QNX patches | 2 |
| Build dependencies | [`tinyxml2`](../tinyxml2/) [`libzmq`](../libzmq/) [`cppzmq`](../cppzmq/) [`sqlite`](../sqlite/) [`nlohmann_json`](../nlohmann_json/) |
| Run-time dependencies | [`libzmq`](../libzmq/) [`sqlite`](../sqlite/) [`tinyxml2`](../tinyxml2/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_behaviortree_cpp`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `behaviortree-cpp`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`behaviortree-cpp`](https://openqnx.github.io/oss/package/x86_64/behaviortree-cpp.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/behaviortree-cpp.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add behaviortree-cpp` (dependencies come along); one version: `apk add behaviortree-cpp=<version>` | `apk del behaviortree-cpp` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install behaviortree-cpp` (dependencies first) | `oss-get remove behaviortree-cpp` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-behaviortree-cpp && /usr/local/bin/qnx-port-tests/test_behaviortree_cpp    # its on-target test, from tests-8.0.6-<arch>
apk del behaviortree-cpp qnx-test-behaviortree-cpp
```

By hand (B-2), from the release `packages-8.0.6-<arch>`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/behaviortree-cpp.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/behaviortree-cpp.list
rm var/lib/manual/behaviortree-cpp.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild behaviortree-cpp` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (7 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild tinyxml2 libzmq cppzmq sqlite nlohmann_json
```

<details><summary>Full build chain (7)</summary>

[`cppzmq`](../cppzmq/) [`libsodium`](../libsodium/) [`libzmq`](../libzmq/) [`nlohmann_json`](../nlohmann_json/) [`sqlite`](../sqlite/) [`tinyxml2`](../tinyxml2/) [`zlib`](../zlib/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b 4.11.2 --recurse-submodules --shallow-submodules \
    https://github.com/BehaviorTree/BehaviorTree.CPP.git src/behaviortree-cpp
```

### 3. Apply the QNX patches

2 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/behaviortree-cpp < ports/behaviortree-cpp/patches/0001-warnings-are-not-errors.patch
patch -p1 -d src/behaviortree-cpp < ports/behaviortree-cpp/patches/0002-qnx-working-directory.patch
```

**[`0001-warnings-are-not-errors.patch`](patches/0001-warnings-are-not-errors.patch)** — build: warnings are not errors

> Upstream compiles the library with -Werror to keep its headers warning-free
> with the compilers it tests. GCC 12 with QNX's libc++ is not one of them: a
> warning from a C++ library header must not stop the build. The warnings stay on.

Touches: `CMakeLists.txt` · Upstream status: Inappropriate (build policy)

**[`0002-qnx-working-directory.patch`](patches/0002-qnx-working-directory.patch)** — Load a tree also where the working directory cannot be told.

> The XML parser asks for the working directory whenever a tree is loaded, also
> from a string. On QNX std::filesystem::current_path() throws when the program
> runs in "/" and nothing but the boot image is mounted there (pathconf() gives
> EINVAL), so no tree could be loaded by a program started at boot. The path is
> only the base of relative <include> paths: use "." if there is none.

Touches: `src/xml_parsing.cpp` · Upstream status: suitable for upstream

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/behaviortree-cpp -B build/$QNX_ARCH/behaviortree-cpp -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DCMAKE_INSTALL_PREFIX="$OWN_PREFIX" \
      -DCMAKE_INSTALL_LIBDIR=lib \
      -DCMAKE_INSTALL_RPATH="$OWN_PREFIX/lib" \
      -DBTCPP_SHARED_LIBS=ON \
      -DBTCPP_BUILD_TOOLS=ON \
      -DBTCPP_EXAMPLES=OFF \
      -DBTCPP_GROOT_INTERFACE=ON \
      -DBTCPP_SQLITE_LOGGING=ON \
      -DUSE_VENDORED_TINYXML2=OFF \
      -DUSE_VENDORED_CPPZMQ=OFF \
      -DUSE_VENDORED_JSON=OFF \
      -DCMAKE_DISABLE_FIND_PACKAGE_ament_cmake=ON
cmake --build build/$QNX_ARCH/behaviortree-cpp -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/behaviortree-cpp
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- BehaviorTree.CPP 4: behavior trees for robots, loaded from XML at run time; with the Groot2 connection (ZeroMQ) and the SQLite logger, and the bt4_* command line tools. In a prefix of its own, /usr/local/opt/behaviortree-cpp: the ros2-jazzy-nav2 component has the version Nav2 is made for (4.9.0) in the ROS prefix, with the same library name, headers and CMake package and another ABI. In /usr/local this one would be found first when Nav2 or another ROS package is built. To use it: cmake -DCMAKE_PREFIX_PATH=/usr/local/opt/behaviortree-cpp ...
- nlohmann_json: this tree's, not the bundled copy. The public headers include it, and two versions in one program are two incompatible sets of types. The other bundled libraries (minitrace, minicoro, flatbuffers' base header, magic_enum) are compiled in or have headers under behaviortree_cpp/.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH behaviortree-cpp`.

### 5. What it installs

89 files under `/usr/local`.

The complete list is `stage/<arch>/.manifest/behaviortree-cpp` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa behaviortree-cpp
ls dists/8.0/*/ | grep '^behaviortree-cpp-'
```

This writes `behaviortree-cpp-<ver>-r0.tar.gz` (run time), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add behaviortree-cpp
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/behaviortree-cpp-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/behaviortree-cpp-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_behaviortree_cpp`](../../tests/src/) links behaviortree-cpp the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-behaviortree-cpp`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-behaviortree-cpp
/usr/local/bin/qnx-port-tests/test_behaviortree_cpp
```

```
== behaviortree-cpp ==
  ok   ...
PASS behaviortree-cpp
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_behaviortree_cpp` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_behaviortree_cpp`](../../tests/src/) -- a program linked against behaviortree-cpp the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - first tick: fallback stops at the first success, Slow starts
   - the tree succeeds
   - asynchronous action: started once, ran three times
   - RetryUntilSuccessful: third attempt succeeds
   - output port wrote answer = 42
   - script: twice = 84, ok = true
   - SqliteLogger wrote a database
   - haltTree() halts the running action
   - an unknown node in the XML throws RuntimeError
   - node model XML for the Groot2 editor
   - no unexpected exception

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | behaviortree-cpp 4.11.2-r1 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/aarch64le/behaviortree-cpp-4.11.2-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | behaviortree-cpp 4.11.2-r2 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/behaviortree-cpp-4.11.2-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | behaviortree-cpp 4.11.2-r1 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/behaviortree-cpp-4.11.2-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | behaviortree-cpp 4.11.2-r2 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/behaviortree-cpp-4.11.2-r2.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **4.11.2**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add behaviortree-cpp=<version>`), sources in `ported/behaviortree-cpp/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates behaviortree-cpp`; port one with `scripts/port-update behaviortree-cpp`.

<details><summary>recipe.sh</summary>

```bash
# BehaviorTree.CPP 4: behavior trees for robots, loaded from XML at run time;
# with the Groot2 connection (ZeroMQ) and the SQLite logger, and the
# bt4_* command line tools.
# In a prefix of its own, /usr/local/opt/behaviortree-cpp: the
# ros2-jazzy-nav2 component has the version Nav2 is made for (4.9.0) in the ROS
# prefix, with the same library name, headers and CMake package and another
# ABI. In /usr/local this one would be found first when Nav2 or another ROS
# package is built. To use it:
#   cmake -DCMAKE_PREFIX_PATH=/usr/local/opt/behaviortree-cpp ...
VERSION=4.11.2; GIT=https://github.com/BehaviorTree/BehaviorTree.CPP.git; REF=4.11.2
DEPS="tinyxml2 libzmq cppzmq sqlite nlohmann_json"
RUNTIME_DEPS="tinyxml2 libzmq sqlite"
BUILDSYS=cmake
OWN_PREFIX="$PREFIX/opt/behaviortree-cpp"
# nlohmann_json: this tree's, not the bundled copy. The public headers include
# it, and two versions in one program are two incompatible sets of types.
# The other bundled libraries (minitrace, minicoro, flatbuffers' base header,
# magic_enum) are compiled in or have headers under behaviortree_cpp/.
CMAKE_ARGS_EXTRA=( -DCMAKE_INSTALL_PREFIX="$OWN_PREFIX" -DCMAKE_INSTALL_LIBDIR=lib
                   -DCMAKE_INSTALL_RPATH="$OWN_PREFIX/lib"
                   -DBTCPP_SHARED_LIBS=ON -DBTCPP_BUILD_TOOLS=ON -DBTCPP_EXAMPLES=OFF
                   -DBTCPP_GROOT_INTERFACE=ON -DBTCPP_SQLITE_LOGGING=ON
                   -DUSE_VENDORED_TINYXML2=OFF -DUSE_VENDORED_CPPZMQ=OFF -DUSE_VENDORED_JSON=OFF
                   -DCMAKE_DISABLE_FIND_PACKAGE_ament_cmake=ON )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
