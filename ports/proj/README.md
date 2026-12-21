# proj 9.9.1

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/OSGeo/PROJ.git (tag `9.9.1`) |
| Build system | CMake |
| QNX patches | 0 |
| Build dependencies | [`sqlite`](../sqlite/) [`libtiff`](../libtiff/) [`curl`](../curl/) |
| Run-time dependencies | [`curl`](../curl/) [`libtiff`](../libtiff/) [`sqlite`](../sqlite/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_proj`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `proj` (programs, shared libraries, run-time data) and `proj-dev` (headers, pkg-config/CMake files, static libraries; needs `proj`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`proj`](https://openqnx.github.io/oss/package/x86_64/proj.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/proj.html)) · [`proj-dev`](https://openqnx.github.io/oss/package/x86_64/proj-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/proj-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add proj` (dependencies come along); one version: `apk add proj=<version>` | `apk del proj` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install proj` (dependencies first) | `oss-get remove proj` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`proj-dev` the same way, by its own name (`apk add proj-dev`, `oss-get install proj-dev`, by hand with its own file and list `proj-dev.list`); remove it before `proj`, which it needs.

```sh
# on the QNX target, as root
apk add proj proj-dev
apk add qnx-test-proj && /usr/local/bin/qnx-port-tests/test_proj    # its on-target test, from tests-8.0.6-<arch>-p
apk del proj proj-dev qnx-test-proj
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/proj.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/proj.list
rm var/lib/manual/proj.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild proj` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (20 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild sqlite libtiff curl
```

<details><summary>Full build chain (20)</summary>

[`brotli`](../brotli/) [`c-ares`](../c-ares/) [`curl`](../curl/) [`gettext`](../gettext/) [`giflib`](../giflib/) [`libiconv`](../libiconv/) [`libjpeg-turbo`](../libjpeg-turbo/) [`libpng`](../libpng/) [`libtiff`](../libtiff/) [`libunistring`](../libunistring/) [`libwebp`](../libwebp/) [`ncurses`](../ncurses/) [`nghttp2`](../nghttp2/) [`nghttp3`](../nghttp3/) [`ngtcp2`](../ngtcp2/) [`openssl`](../openssl/) [`sqlite`](../sqlite/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b 9.9.1 --recurse-submodules --shallow-submodules \
    https://github.com/OSGeo/PROJ.git src/proj
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/proj -B build/$QNX_ARCH/proj -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DBUILD_TESTING=OFF \
      "-DEXE_SQLITE3=$RECIPE_DIR/proj/files/host-sqlite3"
cmake --build build/$QNX_ARCH/proj -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/proj
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- proj: <what it is, in one line>. Ported by request; see ports/proj/README.md. <why it is built the way it is: options, what is left out and why>
- proj.db (the coordinate reference system database) is made at build time by running sqlite3 on the build machine: the QNX sqlite3 in the staging tree cannot run here, so a small host program (files/host-sqlite3, Python's sqlite3 module) is named instead. The command-line programs are built; the tests (which download googletest) are not.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH proj`.

### 5. What it installs

68 files under `/usr/local`: 3 shared-library entries, 9 programs, 16 headers.

```
/usr/local/lib/libproj.so
/usr/local/lib/libproj.so.25
/usr/local/lib/libproj.so.25.9.9.1
/usr/local/bin/cct
/usr/local/bin/cs2cs
/usr/local/bin/geod
/usr/local/bin/gie
/usr/local/bin/invgeod
/usr/local/bin/invproj
/usr/local/bin/proj
/usr/local/bin/projinfo
/usr/local/bin/projsync
```

The complete list is `stage/<arch>/.manifest/proj` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa proj
ls dists/8.0/*/ | grep '^proj-'
```

This writes `proj-<ver>-r0.tar.gz` (run time) and `proj-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add proj
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/proj-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/proj-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_proj`](../../tests/src/) links proj the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-proj`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-p`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-proj
/usr/local/bin/qnx-port-tests/test_proj
```

```
== proj ==
  ok   ...
PASS proj
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_proj` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_proj`](../../tests/src/) -- a program linked against proj the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - EPSG:4326 -> EPSG:3857 is created (proj.db found)
   - x of 127 E is 14137575.33 m
   - y of 37.5 N is 4509031.39 m
   - the inverse gives 37.5, 127 again
   - a geographic CRS on WGS84 is created
   - one degree of longitude on the equator is 111319.49 m

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | proj 9.9.0-r0 | ✅ PASS | 2026-12-08 | [log](../../tests/logs/8.0.6/aarch64le/proj-9.9.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | proj 9.9.1-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/aarch64le/proj-9.9.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | proj 9.9.0-r0 | ✅ PASS | 2026-12-08 | [log](../../tests/logs/8.0.6/x86_64/proj-9.9.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | proj 9.9.1-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/x86_64/proj-9.9.1-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **9.9.1**. Kept from earlier: `9.9.0` ([recipe and patches](versions/9.9.0/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add proj=<version>`), sources in `ported/proj/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates proj`; port one with `scripts/port-update proj`.

<details><summary>recipe.sh</summary>

```bash
# proj: <what it is, in one line>. Ported by request; see ports/proj/README.md.
# <why it is built the way it is: options, what is left out and why>
VERSION=9.9.1; GIT=https://github.com/OSGeo/PROJ.git; REF=9.9.1
# proj.db (the coordinate reference system database) is made at build time by running
# sqlite3 on the build machine: the QNX sqlite3 in the staging tree cannot run here, so a
# small host program (files/host-sqlite3, Python's sqlite3 module) is named instead.
# The command-line programs are built; the tests (which download googletest) are not.
DEPS="sqlite libtiff curl"
BUILDSYS=cmake
CMAKE_ARGS_EXTRA=( -DBUILD_TESTING=OFF "-DEXE_SQLITE3=$RECIPE_DIR/proj/files/host-sqlite3" )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
