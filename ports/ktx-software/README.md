# ktx-software 4.4.2

> Create, inspect and load KTX texture files (Khronos): libktx, ktx, toktx and tools

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/KhronosGroup/KTX-Software.git (tag `v4.4.2`) |
| Build system | CMake |
| QNX patches | 1 |
| Build dependencies | [`zstd`](../zstd/) |
| Run-time dependencies | [`zstd`](../zstd/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_ktx_software`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `ktx-software` (programs, shared libraries, run-time data) and `ktx-software-dev` (headers, pkg-config/CMake files, static libraries; needs `ktx-software`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`ktx-software`](https://openqnx.github.io/oss/package/x86_64/ktx-software.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/ktx-software.html)) · [`ktx-software-dev`](https://openqnx.github.io/oss/package/x86_64/ktx-software-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/ktx-software-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add ktx-software` (dependencies come along); one version: `apk add ktx-software=<version>` | `apk del ktx-software` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install ktx-software` (dependencies first) | `oss-get remove ktx-software` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`ktx-software-dev` the same way, by its own name (`apk add ktx-software-dev`, `oss-get install ktx-software-dev`, by hand with its own file and list `ktx-software-dev.list`); remove it before `ktx-software`, which it needs.

```sh
# on the QNX target, as root
apk add ktx-software ktx-software-dev
apk add qnx-test-ktx-software && /usr/local/bin/qnx-port-tests/test_ktx_software    # its on-target test, from tests-8.0.6-<arch>
apk del ktx-software ktx-software-dev qnx-test-ktx-software
```

By hand (B-2), from the release `packages-8.0.6-<arch>`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/ktx-software.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/ktx-software.list
rm var/lib/manual/ktx-software.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild ktx-software` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (1 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild zstd
```

### 2. Get the upstream source

```bash
git clone --depth 1 -b v4.4.2 --recurse-submodules --shallow-submodules \
    https://github.com/KhronosGroup/KTX-Software.git src/ktx-software
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/ktx-software < ports/ktx-software/patches/0001-qnx.patch
```

**[`0001-qnx.patch`](patches/0001-qnx.patch)** — QNX support

> - CMake calls the QNX compiler driver "QCC"; the build stops for a compiler it
>   does not know. The compiler is GCC, so take the options for GNU, among them
>   -ffp-contract=off, which upstream needs for the same encoder output on every
>   processor.
> - dlopen() is in libc: link CMAKE_DL_LIBS (empty on QNX), not "dl".
> - lib/gl_funcs.c, lib/vk_funcs.c: QNX is a "UNIX" (dlsym).
> - lib/writer2.c: use the file's own strnstr(); QNX's libc has none.
> - the installed Zstandard: its headers are found before upstream's zstd_errors.h
>   and do not fit the bundled 1.5.5; the bundled copy would also have exported
>   its functions from libktx next to those of libzstd.so.
> - the bundled fmt before an installed one of another version.
> The changes in lib/ are from the qnx-ports fork (github.com/qnx-ports/KTX-Software,
> branch qnx-v4.3.2, commit cc40bc7 by Ethan Leir).

Touches: `CMakeLists.txt`, `lib/gl_funcs.c`, `lib/vk_funcs.c`, `lib/writer2.c` · Upstream status: Pending

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/ktx-software; B=build/$QNX_ARCH/ktx-software; mkdir -p $B
```

```bash
do_install() {
  DESTDIR="$STAGE" cmake --install "$B" || return 1
  install -d "$STAGE$PREFIX/share/licenses/ktx-software" || return 1
  local l
  install -m 644 "$SRCROOT/LICENSE.md" "$STAGE$PREFIX/share/licenses/ktx-software/" || return 1
  for l in Apache-2.0 BSD-2-Clause BSD-3-Clause BSL-1.0 MIT Zlib; do
    install -m 644 "$SRCROOT/LICENSES/$l.txt" "$STAGE$PREFIX/share/licenses/ktx-software/" || return 1
  done
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- KTX-Software: the Khronos texture container (KTX 1 and 2) -- libktx for programs that load textures, and the ktx, toktx, ktxsc, ktxinfo, ktx2check and ktx2ktx2 tools, with the Basis Universal and ASTC encoders. CPU only: the OpenGL and Vulkan upload functions of libktx work on the context or device the program made, and find the functions with dlsym().
- KTX_FEATURE_ETC_UNPACK=OFF: external/etcdec/etcdec.cxx is under an Ericsson licence that is not open source. Without it ETC1/ETC2 textures are loaded and transcoded to as before; only unpacking them to RGB on the CPU is missing (ktxLoadError KTX_UNSUPPORTED_FEATURE). x86_64: for every processor (SSE2). Upstream's default needs AVX2 for the ASTC codec and SSE4.1 for the Basis encoder. KTX_GIT_VERSION_FULL: no version from git at build time.
- The licence texts of the parts that are compiled in.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH ktx-software`.

### 5. What it installs

23 files under `/usr/local`: 3 shared-library entries, 6 programs, 3 headers.

```
/usr/local/lib/libktx.so
/usr/local/lib/libktx.so.4
/usr/local/lib/libktx.so.4.4.2
/usr/local/bin/ktx
/usr/local/bin/ktx2check
/usr/local/bin/ktx2ktx2
/usr/local/bin/ktxinfo
/usr/local/bin/ktxsc
/usr/local/bin/toktx
```

The complete list is `stage/<arch>/.manifest/ktx-software` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa ktx-software
ls dists/8.0/*/ | grep '^ktx-software-'
```

This writes `ktx-software-<ver>-r0.tar.gz` (run time) and `ktx-software-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add ktx-software
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/ktx-software-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/ktx-software-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_ktx_software`](../../tests/src/) links ktx-software the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-ktx-software`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-ktx-software
/usr/local/bin/qnx-port-tests/test_ktx_software
```

```
== ktx-software ==
  ok   ...
PASS ktx-software
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_ktx_software` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_ktx_software`](../../tests/src/) -- a program linked against ktx-software the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - 64x64 RGBA texture
   - metadata added
   - written as KTX 2 (identifier)
   - read back: every pixel equal
   - metadata read back
   - Zstandard: smaller than the pixels
   - and unpacked without loss when loaded
   - ASTC 4x4: 8 bits per pixel

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ktx-software 4.4.2-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/aarch64le/ktx-software-4.4.2-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ktx-software 4.4.2-r0 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/ktx-software-4.4.2-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ktx-software 4.4.2-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/ktx-software-4.4.2-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ktx-software 4.4.2-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/ktx-software-4.4.2-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **4.4.2**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add ktx-software=<version>`), sources in `ported/ktx-software/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates ktx-software`; port one with `scripts/port-update ktx-software`.

<details><summary>recipe.sh</summary>

```bash
# KTX-Software: the Khronos texture container (KTX 1 and 2) -- libktx for
# programs that load textures, and the ktx, toktx, ktxsc, ktxinfo, ktx2check and
# ktx2ktx2 tools, with the Basis Universal and ASTC encoders. CPU only: the
# OpenGL and Vulkan upload functions of libktx work on the context or device the
# program made, and find the functions with dlsym().
VERSION=4.4.2; GIT=https://github.com/KhronosGroup/KTX-Software.git; REF=v4.4.2
DEPS="zstd"
BUILDSYS=cmake
# KTX_FEATURE_ETC_UNPACK=OFF: external/etcdec/etcdec.cxx is under an Ericsson
# licence that is not open source. Without it ETC1/ETC2 textures are loaded and
# transcoded to as before; only unpacking them to RGB on the CPU is missing
# (ktxLoadError KTX_UNSUPPORTED_FEATURE).
# x86_64: for every processor (SSE2). Upstream's default needs AVX2 for the ASTC
# codec and SSE4.1 for the Basis encoder.
# KTX_GIT_VERSION_FULL: no version from git at build time.
CMAKE_ARGS_EXTRA=( -DBUILD_SHARED_LIBS=ON -DKTX_GIT_VERSION_FULL=v4.4.2
                   -DKTX_FEATURE_ETC_UNPACK=OFF -DKTX_FEATURE_TOOLS=ON -DKTX_FEATURE_TESTS=OFF
                   -DKTX_FEATURE_TOOLS_CTS=OFF -DKTX_FEATURE_DOC=OFF -DKTX_FEATURE_JNI=OFF
                   -DKTX_FEATURE_PY=OFF -DKTX_FEATURE_LOADTEST_APPS=OFF
                   -DBASISU_SUPPORT_SSE=OFF -DBASISU_SUPPORT_OPENCL=OFF )
[ "$QNX_ARCH" = x86_64 ] && CMAKE_ARGS_EXTRA+=( -DASTCENC_ISA_SSE2=ON )
# The licence texts of the parts that are compiled in.
do_install() {
  DESTDIR="$STAGE" cmake --install "$B" || return 1
  install -d "$STAGE$PREFIX/share/licenses/ktx-software" || return 1
  local l
  install -m 644 "$SRCROOT/LICENSE.md" "$STAGE$PREFIX/share/licenses/ktx-software/" || return 1
  for l in Apache-2.0 BSD-2-Clause BSD-3-Clause BSL-1.0 MIT Zlib; do
    install -m 644 "$SRCROOT/LICENSES/$l.txt" "$STAGE$PREFIX/share/licenses/ktx-software/" || return 1
  done
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
