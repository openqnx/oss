# libmavlike 0.1.0-git-20260928

> MAVLink library with a message set defined at run time (fork of libmav for MAVSDK)

**🟡 Runtime-standalone** — Needs other components **to build** (listed below), but what it installs runs on the target **on its own**.

| | |
|---|---|
| Upstream | https://github.com/julianoes/libmavlike.git |
| Build system | CMake |
| QNX patches | 0 |
| Build dependencies | [`tinyxml2`](../tinyxml2/) [`picosha2`](../picosha2/) |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_libmavlike`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `libmavlike` (programs, shared libraries, run-time data) and `libmavlike-dev` (headers, pkg-config/CMake files, static libraries; needs `libmavlike`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`libmavlike`](https://openqnx.github.io/oss/package/x86_64/libmavlike.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libmavlike.html)) · [`libmavlike-dev`](https://openqnx.github.io/oss/package/x86_64/libmavlike-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libmavlike-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add libmavlike` (dependencies come along); one version: `apk add libmavlike=<version>` | `apk del libmavlike` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install libmavlike` (dependencies first) | `oss-get remove libmavlike` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`libmavlike-dev` the same way, by its own name (`apk add libmavlike-dev`, `oss-get install libmavlike-dev`, by hand with its own file and list `libmavlike-dev.list`); remove it before `libmavlike`, which it needs.

```sh
# on the QNX target, as root
apk add libmavlike libmavlike-dev
apk add qnx-test-libmavlike && /usr/local/bin/qnx-port-tests/test_libmavlike    # its on-target test, from tests-8.0.6-<arch>-l
apk del libmavlike libmavlike-dev qnx-test-libmavlike
```

By hand (B-2), from the release `packages-8.0.6-<arch>-l`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-l/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/libmavlike.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/libmavlike.list
rm var/lib/manual/libmavlike.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild libmavlike` performs exactly the same steps (2–5) in one command.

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
./scripts/qnxbuild tinyxml2 picosha2
```

### 2. Get the upstream source

```bash
git clone --depth 1 --recurse-submodules --shallow-submodules \
    https://github.com/julianoes/libmavlike.git src/libmavlike
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_build`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/libmavlike; B=build/$QNX_ARCH/libmavlike; mkdir -p $B
```

```bash
do_build() { CCACHE_DISABLE=1 cmake --build "$B" -j"$(nproc)"; }
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- libmavlike: a MAVLink library whose message set is defined at run time -- it loads the XML message definitions (mav::MessageSet), builds, serialises and parses messages by field name (mav::Message, mav::BufferParser), and works without exceptions. A fork of libmav made for MAVSDK, which uses it for its MavlinkDirect plugin and JSON message interception. It installs as the CMake package "mav" (libmav.a, <mav/MessageSet.h>). No releases: this is the commit MAVSDK 4.4.0 pins; 0.1.0 is the version its CMake package reports, the date that of the commit.
- Upstream only builds a static library (add_library(mav STATIC ...)). It ends up inside the shared libmavsdk, so it has to be position independent.
- Upstream wraps the compiler in ccache whenever the build machine has one, without an option to turn that off: make ccache pass every call through.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH libmavlike`.

### 5. What it installs

12 files under `/usr/local`, 7 headers.

The complete list is `stage/<arch>/.manifest/libmavlike` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa libmavlike
ls dists/8.0/*/ | grep '^libmavlike-'
```

This writes `libmavlike-<ver>-r0.tar.gz` (run time) and `libmavlike-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add libmavlike
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/libmavlike-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/libmavlike-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_libmavlike`](../../tests/src/) links libmavlike the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-libmavlike`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-l`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-libmavlike
/usr/local/bin/qnx-port-tests/test_libmavlike
```

```
== libmavlike ==
  ok   ...
PASS libmavlike
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_libmavlike` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_libmavlike`](../../tests/src/) -- a program linked against libmavlike the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - message definitions from an XML string
   - broken XML is refused, without an exception
   - message lookup by name and id
   - idForMessage
   - enum value
   - unknown message cannot be created
   - create a message
   - set integer, float, array and string fields
   - unknown field is reported
   - finalize
   - MAVLink 2 header on the wire
   - parse the serialised message
   - read the fields back
   - name and id of the parsed message
   - integer and float values survive
   - array values survive
   - string value survives
   - a corrupted frame is rejected
   - parse a reference HEARTBEAT frame
   - it is a HEARTBEAT
   - custom_mode (little endian on the wire)
   - the other HEARTBEAT fields
   - sender and sequence from the header

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libmavlike 0.1.0_git20260928-r0 | ✅ PASS | 2026-12-10 | [log](../../tests/logs/8.0.6/aarch64le/libmavlike-0.1.0_git20260928-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libmavlike 0.1.0_git20260928-r1 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/aarch64le/libmavlike-0.1.0_git20260928-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libmavlike 0.1.0_git20260928-r0 | ✅ PASS | 2026-12-10 | [log](../../tests/logs/8.0.6/x86_64/libmavlike-0.1.0_git20260928-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libmavlike 0.1.0_git20260928-r1 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/libmavlike-0.1.0_git20260928-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **0.1.0-git-20260928**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add libmavlike=<version>`), sources in `ported/libmavlike/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates libmavlike`; port one with `scripts/port-update libmavlike`.

<details><summary>recipe.sh</summary>

```bash
# libmavlike: a MAVLink library whose message set is defined at run time --
# it loads the XML message definitions (mav::MessageSet), builds, serialises
# and parses messages by field name (mav::Message, mav::BufferParser), and
# works without exceptions. A fork of libmav made for MAVSDK, which uses it
# for its MavlinkDirect plugin and JSON message interception. It installs as
# the CMake package "mav" (libmav.a, <mav/MessageSet.h>).
# No releases: this is the commit MAVSDK 4.4.0 pins; 0.1.0 is the version its
# CMake package reports, the date that of the commit.
VERSION=0.1.0-git-20260928; GIT=https://github.com/julianoes/libmavlike.git; COMMIT=1fa194035bf309ddeba3e12890d1c161c790a0b1
DEPS="tinyxml2 picosha2"
BUILDSYS=cmake
# Upstream only builds a static library (add_library(mav STATIC ...)). It ends
# up inside the shared libmavsdk, so it has to be position independent.
CMAKE_ARGS_EXTRA=( -DCMAKE_POSITION_INDEPENDENT_CODE=ON -DBUILD_TESTING=OFF )
# Upstream wraps the compiler in ccache whenever the build machine has one,
# without an option to turn that off: make ccache pass every call through.
do_build() { CCACHE_DISABLE=1 cmake --build "$B" -j"$(nproc)"; }
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
