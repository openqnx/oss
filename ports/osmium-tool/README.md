# osmium-tool 1.19.1

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/osmcode/osmium-tool.git (tag `v1.19.1`) |
| Build system | CMake |
| QNX patches | 0 |
| Build dependencies | [`libosmium`](../libosmium/) [`protozero`](../protozero/) [`boost`](../boost/) [`zlib`](../zlib/) [`bzip2`](../bzip2/) [`expat`](../expat/) [`lz4`](../lz4/) [`nlohmann_json`](../nlohmann_json/) |
| Run-time dependencies | [`boost`](../boost/) [`bzip2`](../bzip2/) [`expat`](../expat/) [`lz4`](../lz4/) [`zlib`](../zlib/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_osmium_tool`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `osmium-tool`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`osmium-tool`](https://openqnx.github.io/oss/package/x86_64/osmium-tool.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/osmium-tool.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add osmium-tool` (dependencies come along); one version: `apk add osmium-tool=<version>` | `apk del osmium-tool` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install osmium-tool` (dependencies first) | `oss-get remove osmium-tool` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-osmium-tool && /usr/local/bin/qnx-port-tests/test_osmium_tool    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del osmium-tool qnx-test-osmium-tool
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/osmium-tool.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/osmium-tool.list
rm var/lib/manual/osmium-tool.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild osmium-tool` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (13 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild libosmium protozero boost zlib bzip2 expat lz4 nlohmann_json
```

<details><summary>Full build chain (13)</summary>

[`boost`](../boost/) [`bzip2`](../bzip2/) [`expat`](../expat/) [`gettext`](../gettext/) [`libiconv`](../libiconv/) [`libosmium`](../libosmium/) [`libunistring`](../libunistring/) [`lz4`](../lz4/) [`ncurses`](../ncurses/) [`nlohmann_json`](../nlohmann_json/) [`protozero`](../protozero/) [`xz`](../xz/) [`zlib`](../zlib/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b v1.19.1 --recurse-submodules --shallow-submodules \
    https://github.com/osmcode/osmium-tool.git src/osmium-tool
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/osmium-tool -B build/$QNX_ARCH/osmium-tool -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DBUILD_TESTING=OFF \
      -DWITH_LZ4=ON
cmake --build build/$QNX_ARCH/osmium-tool -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/osmium-tool
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- osmium-tool: command line tool for OpenStreetMap data (convert, filter, extract, merge, inspect .osm/.pbf/.o5m files). Ported by request; see ports/osmium-tool/README.md. Built on libosmium (headers) and protozero for the PBF format; the I/O compressions are zlib (gzip, PBF blocks), bzip2 (.osm.bz2), expat (XML) and lz4 (PBF blocks written with lz4). Boost program_options parses the command line; nlohmann_json writes the JSON of "osmium fileinfo -j".

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH osmium-tool`.

### 5. What it installs

1 files under `/usr/local`, 1 programs.

```
/usr/local/bin/osmium
```

The complete list is `stage/<arch>/.manifest/osmium-tool` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa osmium-tool
ls dists/8.0/*/ | grep '^osmium-tool-'
```

This writes `osmium-tool-<ver>-r0.tar.gz` (run time), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add osmium-tool
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/osmium-tool-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/osmium-tool-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_osmium_tool`](../../tests/src/) links osmium-tool the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-osmium-tool`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-osmium-tool
/usr/local/bin/qnx-port-tests/test_osmium_tool
```

```
== osmium-tool ==
  ok   ...
PASS osmium-tool
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_osmium_tool` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_osmium_tool`](../../tests/src/) -- a program linked against osmium-tool the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - --version: …
   - help lists the commands
   - fileinfo: 4 nodes
   - fileinfo: 1 way
   - fileinfo: 1 relation
   - fileinfo: bounding box
   - fileinfo -j: JSON output
   - fileinfo: input not ordered
   - XML -> PBF (zlib)
   - XML -> PBF (lz4)
   - XML -> XML.bz2
   - PBF (zlib) has the same objects
   - PBF (lz4) has the same objects
   - XML.bz2 has the same objects
   - sort: objects ordered
   - tags-filter: only the cafe
   - tags-filter: the way and its 2 nodes

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | osmium-tool 1.19.1-r0 | ✅ PASS | 2026-12-07 | [log](../../tests/logs/8.0.6/aarch64le/osmium-tool-1.19.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | osmium-tool 1.19.1-r1 | ✅ PASS | 2026-12-08 | [log](../../tests/logs/8.0.6/aarch64le/osmium-tool-1.19.1-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | osmium-tool 1.19.1-r2 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/osmium-tool-1.19.1-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | osmium-tool 1.19.1-r0 | ✅ PASS | 2026-12-07 | [log](../../tests/logs/8.0.6/x86_64/osmium-tool-1.19.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | osmium-tool 1.19.1-r1 | ✅ PASS | 2026-12-08 | [log](../../tests/logs/8.0.6/x86_64/osmium-tool-1.19.1-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | osmium-tool 1.19.1-r2 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/osmium-tool-1.19.1-r2.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.19.1**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add osmium-tool=<version>`), sources in `ported/osmium-tool/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates osmium-tool`; port one with `scripts/port-update osmium-tool`.

<details><summary>recipe.sh</summary>

```bash
# osmium-tool: command line tool for OpenStreetMap data (convert, filter, extract, merge, inspect .osm/.pbf/.o5m files). Ported by request; see ports/osmium-tool/README.md.
# Built on libosmium (headers) and protozero for the PBF format; the I/O
# compressions are zlib (gzip, PBF blocks), bzip2 (.osm.bz2), expat (XML) and
# lz4 (PBF blocks written with lz4). Boost program_options parses the command
# line; nlohmann_json writes the JSON of "osmium fileinfo -j".
VERSION=1.19.1; GIT=https://github.com/osmcode/osmium-tool.git; REF=v1.19.1
DEPS="libosmium protozero boost zlib bzip2 expat lz4 nlohmann_json"
BUILDSYS=cmake
CMAKE_ARGS_EXTRA=( -DBUILD_TESTING=OFF -DWITH_LZ4=ON )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
