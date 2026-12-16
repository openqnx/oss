# fmt 12.2.1

> Fast and safe C++ formatting library

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://github.com/fmtlib/fmt.git (tag `12.2.1`) |
| Build system | CMake |
| QNX patches | 0 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_fmt`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `fmt` (programs, shared libraries, run-time data) and `fmt-dev` (headers, pkg-config/CMake files, static libraries; needs `fmt`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`fmt`](https://openqnx.github.io/oss/package/x86_64/fmt.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/fmt.html)) · [`fmt-dev`](https://openqnx.github.io/oss/package/x86_64/fmt-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/fmt-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add fmt` (dependencies come along); one version: `apk add fmt=<version>` | `apk del fmt` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install fmt` (dependencies first) | `oss-get remove fmt` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`fmt-dev` the same way, by its own name (`apk add fmt-dev`, `oss-get install fmt-dev`, by hand with its own file and list `fmt-dev.list`); remove it before `fmt`, which it needs.

```sh
# on the QNX target, as root
apk add fmt fmt-dev
apk add qnx-test-fmt && /usr/local/bin/qnx-port-tests/test_fmt    # its on-target test, from tests-8.0.6-<arch>
apk del fmt fmt-dev qnx-test-fmt
```

By hand (B-2), from the release `packages-8.0.6-<arch>`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/fmt.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/fmt.list
rm var/lib/manual/fmt.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild fmt` performs exactly the same steps (2–5) in one command.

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
git clone --depth 1 -b 12.2.1 --recurse-submodules --shallow-submodules \
    https://github.com/fmtlib/fmt.git src/fmt
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/fmt -B build/$QNX_ARCH/fmt -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DFMT_TEST=OFF \
      -DFMT_DOC=OFF \
      -DBUILD_SHARED_LIBS=ON \
      -DCMAKE_POSITION_INDEPENDENT_CODE=ON
cmake --build build/$QNX_ARCH/fmt -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/fmt
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- fmt 12 (11.2.0 kept in versions/): libfmt.so.12 (SOVERSION is the major version, not libtool), symbols in namespace fmt::v12 -- every component linking libfmt.so.11 is rebuilt with it. 12 removed fmt::localtime, has_formatter and the is_*char traits; none of the dependent ports use them. 12.2 adds a C API (fmt/fmt-c.h), installed as the static libfmt-c.a.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH fmt`.

### 5. What it installs

24 files under `/usr/local`: 3 shared-library entries, 15 headers.

```
/usr/local/lib/libfmt.so
/usr/local/lib/libfmt.so.12
/usr/local/lib/libfmt.so.12.2.1
```

The complete list is `stage/<arch>/.manifest/fmt` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa fmt
ls dists/8.0/*/ | grep '^fmt-'
```

This writes `fmt-<ver>-r0.tar.gz` (run time) and `fmt-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add fmt
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/fmt-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/fmt-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_fmt`](../../tests/src/) links fmt the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-fmt`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-fmt
/usr/local/bin/qnx-port-tests/test_fmt
```

```
== fmt ==
  ok   ...
PASS fmt
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_fmt` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_fmt`](../../tests/src/) -- a program linked against fmt the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - headers are fmt 12
   - automatic positions
   - explicit positions, reused
   - named arguments
   - dynamic argument store
   - zero padded
   - sign: plus and space
   - hex, octal, binary, upper hex
   - fill and alignment
   - char presentation
   - string precision truncates
   - LLONG_MIN
   - L with the C locale adds no separators
   - fixed precision rounds
   - shortest round trip: 0.1, 1e+23
   - shortest round trip of 0.1+0.2
   - e, g and a forms
   - inf, -inf, nan
   - float (not double) shortest form
   - format_to_n: truncated output, full size 7
   - formatted_size
   - memory_buffer and to_string
   - format_to a back_inserter of std::string
   - null pointer is 0x0
   - vector
   - ... and 16 more

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64 virt (mkqnximage image + SDP runtime libraries) | bundle | – | ✅ PASS | 2026-10-30 | – |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | fmt 11.2.0-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/fmt-11.2.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | fmt 11.2.0-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/aarch64le/fmt-11.2.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | fmt 11.2.0-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/aarch64le/fmt-11.2.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | fmt 12.2.1-r0 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/fmt-12.2.1-r0.log) |
| x86_64 | QEMU x86_64 (mkqnximage image + SDP runtime libraries) | bundle | – | ✅ PASS | 2026-10-30 | – |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | fmt 11.2.0-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/fmt-11.2.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | fmt 11.2.0-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/fmt-11.2.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | fmt 11.2.0-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/fmt-11.2.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | fmt 12.2.1-r0 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/fmt-12.2.1-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **12.2.1**. Kept from earlier: `11.2.0` ([recipe and patches](versions/11.2.0/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add fmt=<version>`), sources in `ported/fmt/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates fmt`; port one with `scripts/port-update fmt`.

<details><summary>recipe.sh</summary>

```bash
VERSION=12.2.1; GIT=https://github.com/fmtlib/fmt.git; REF=12.2.1
# fmt 12 (11.2.0 kept in versions/): libfmt.so.12 (SOVERSION is the major
# version, not libtool), symbols in namespace fmt::v12 -- every component
# linking libfmt.so.11 is rebuilt with it. 12 removed fmt::localtime,
# has_formatter and the is_*char traits; none of the dependent ports use
# them. 12.2 adds a C API (fmt/fmt-c.h), installed as the static libfmt-c.a.
CMAKE_ARGS_EXTRA=( -DFMT_TEST=OFF -DFMT_DOC=OFF -DBUILD_SHARED_LIBS=ON -DCMAKE_POSITION_INDEPENDENT_CODE=ON )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
