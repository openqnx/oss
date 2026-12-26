# gz-plugin 4.0.0

> Gazebo plugin library: register plugins in a shared library and load them at run time

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/gazebosim/gz-plugin.git (tag `gz-plugin4_4.0.0`) |
| Build system | CMake |
| QNX patches | 0 |
| Build dependencies | [`gz-cmake`](../gz-cmake/) [`gz-utils`](../gz-utils/) |
| Run-time dependencies | [`gz-utils`](../gz-utils/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_gz_plugin`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `gz-plugin` (programs, shared libraries, run-time data) and `gz-plugin-dev` (headers, pkg-config/CMake files, static libraries; needs `gz-plugin`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`gz-plugin`](https://openqnx.github.io/oss/package/x86_64/gz-plugin.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/gz-plugin.html)) · [`gz-plugin-dev`](https://openqnx.github.io/oss/package/x86_64/gz-plugin-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/gz-plugin-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add gz-plugin` (dependencies come along); one version: `apk add gz-plugin=<version>` | `apk del gz-plugin` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install gz-plugin` (dependencies first) | `oss-get remove gz-plugin` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`gz-plugin-dev` the same way, by its own name (`apk add gz-plugin-dev`, `oss-get install gz-plugin-dev`, by hand with its own file and list `gz-plugin-dev.list`); remove it before `gz-plugin`, which it needs.

```sh
# on the QNX target, as root
apk add gz-plugin gz-plugin-dev
apk add qnx-test-gz-plugin && /usr/local/bin/qnx-port-tests/test_gz_plugin    # its on-target test, from tests-8.0.6-<arch>-g
apk del gz-plugin gz-plugin-dev qnx-test-gz-plugin
```

By hand (B-2), from the release `packages-8.0.6-<arch>-g`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-g/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/gz-plugin.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/gz-plugin.list
rm var/lib/manual/gz-plugin.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild gz-plugin` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (5 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild gz-cmake gz-utils
```

<details><summary>Full build chain (5)</summary>

[`cli11`](../cli11/) [`fmt`](../fmt/) [`gz-cmake`](../gz-cmake/) [`gz-utils`](../gz-utils/) [`spdlog`](../spdlog/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b gz-plugin4_4.0.0 --recurse-submodules --shallow-submodules \
    https://github.com/gazebosim/gz-plugin.git src/gz-plugin
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/gz-plugin -B build/$QNX_ARCH/gz-plugin -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DBUILD_DOCS=OFF
cmake --build build/$QNX_ARCH/gz-plugin -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/gz-plugin
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- gz-plugin: Gazebo's plugin system -- the "register" component (macros a plugin library uses to declare its plugins) and the "loader" component (dlopen a library, list and instantiate its plugins), plus the gz-plugin command-line tool that lists the plugins of a library.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH gz-plugin`.

### 5. What it installs

57 files under `/usr/local`: 6 shared-library entries, 30 headers.

```
/usr/local/lib/libgz-plugin-loader.so
/usr/local/lib/libgz-plugin-loader.so.4
/usr/local/lib/libgz-plugin-loader.so.4.0.0
/usr/local/lib/libgz-plugin.so
/usr/local/lib/libgz-plugin.so.4
/usr/local/lib/libgz-plugin.so.4.0.0
```

The complete list is `stage/<arch>/.manifest/gz-plugin` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa gz-plugin
ls dists/8.0/*/ | grep '^gz-plugin-'
```

This writes `gz-plugin-<ver>-r0.tar.gz` (run time) and `gz-plugin-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add gz-plugin
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/gz-plugin-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/gz-plugin-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_gz_plugin`](../../tests/src/) links gz-plugin the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-gz-plugin`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-g`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-gz-plugin
/usr/local/bin/qnx-port-tests/test_gz_plugin
```

```
== gz-plugin ==
  ok   ...
PASS gz-plugin
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_gz_plugin` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_gz_plugin`](../../tests/src/) -- a program linked against gz-plugin the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - write the plugin library
   - Loader::LoadLib: the library's plugins
   - Loader::LoadLib of a missing file: nothing
   - Loader::AllPlugins
   - Loader::InterfacesImplemented
   - Loader::PluginsImplementing<Greeter>
   - Loader::PluginsImplementing(name)
   - Loader::PluginsWithAlias
   - Loader::AliasesOfPlugin
   - Loader::LookupPlugin
   - Loader::PrettyStr
   - Instantiate / HasInterface
   - Plugin::QueryInterface: call into the plugin
   - Plugin::Name
   - Plugin::HasInterface(name)
   - Instantiate by alias, QueryInterfaceSharedPtr
   - SpecializedPluginPtr
   - Instantiate an unknown plugin: empty
   - Loader::Factory / Factory::Construct
   - GZ_ADD_STATIC_PLUGIN: instantiate a static plugin
   - Loader::ForgetLibraryOfPlugin
   - after forgetting: plugins unknown
   - Loader::ForgetLibrary of a forgotten library: false

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gz-plugin 4.0.0-r0 | ✅ PASS | 2026-12-15 | [log](../../tests/logs/8.0.6/aarch64le/gz-plugin-4.0.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gz-plugin 4.0.0-r0 | ✅ PASS | 2026-12-15 | [log](../../tests/logs/8.0.6/x86_64/gz-plugin-4.0.0-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **4.0.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add gz-plugin=<version>`), sources in `ported/gz-plugin/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates gz-plugin`; port one with `scripts/port-update gz-plugin`.

<details><summary>recipe.sh</summary>

```bash
# gz-plugin: Gazebo's plugin system -- the "register" component (macros a
# plugin library uses to declare its plugins) and the "loader" component
# (dlopen a library, list and instantiate its plugins), plus the gz-plugin
# command-line tool that lists the plugins of a library.
VERSION=4.0.0; GIT=https://github.com/gazebosim/gz-plugin.git; REF=gz-plugin4_4.0.0
DEPS="gz-cmake gz-utils"
CMAKE_ARGS_EXTRA=( -DBUILD_DOCS=OFF )
# QNX's port (qnx-ports/gz-plugin, qnx-gz-plugin4_4.0.0) changes only what the
# upstream tests link (stdc++fs, the whole-archive flags); the tests are not
# built here, so nothing of it is needed.
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
