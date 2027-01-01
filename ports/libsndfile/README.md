# libsndfile 1.2.2

> C library for reading and writing sampled audio files

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/libsndfile/libsndfile.git (tag `1.2.2`) |
| Build system | CMake |
| QNX patches | 0 |
| Build dependencies | [`libogg`](../libogg/) [`libvorbis`](../libvorbis/) [`flac`](../flac/) [`opus`](../opus/) |
| Run-time dependencies | [`flac`](../flac/) [`libogg`](../libogg/) [`libvorbis`](../libvorbis/) [`opus`](../opus/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_libsndfile`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `libsndfile` (programs, shared libraries, run-time data) and `libsndfile-dev` (headers, pkg-config/CMake files, static libraries; needs `libsndfile`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`libsndfile`](https://openqnx.github.io/oss/package/x86_64/libsndfile.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libsndfile.html)) · [`libsndfile-dev`](https://openqnx.github.io/oss/package/x86_64/libsndfile-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libsndfile-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add libsndfile` (dependencies come along); one version: `apk add libsndfile=<version>` | `apk del libsndfile` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install libsndfile` (dependencies first) | `oss-get remove libsndfile` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`libsndfile-dev` the same way, by its own name (`apk add libsndfile-dev`, `oss-get install libsndfile-dev`, by hand with its own file and list `libsndfile-dev.list`); remove it before `libsndfile`, which it needs.

```sh
# on the QNX target, as root
apk add libsndfile libsndfile-dev
apk add qnx-test-libsndfile && /usr/local/bin/qnx-port-tests/test_libsndfile    # its on-target test, from tests-8.0.6-<arch>-l
apk del libsndfile libsndfile-dev qnx-test-libsndfile
```

By hand (B-2), from the release `packages-8.0.6-<arch>-l`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-l/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/libsndfile.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/libsndfile.list
rm var/lib/manual/libsndfile.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild libsndfile` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (4 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild libogg libvorbis flac opus
```

### 2. Get the upstream source

```bash
git clone --depth 1 -b 1.2.2 --recurse-submodules --shallow-submodules \
    https://github.com/libsndfile/libsndfile.git src/libsndfile
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/libsndfile -B build/$QNX_ARCH/libsndfile -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DBUILD_SHARED_LIBS=ON \
      -DBUILD_PROGRAMS=OFF \
      -DBUILD_EXAMPLES=OFF \
      -DBUILD_TESTING=OFF \
      -DENABLE_EXTERNAL_LIBS=ON \
      -DENABLE_MPEG=OFF \
      -DCMAKE_POSITION_INDEPENDENT_CODE=ON \
      -DPYTHON_EXECUTABLE=/usr/bin/python3
cmake --build build/$QNX_ARCH/libsndfile -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/libsndfile
```

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH libsndfile`.

### 5. What it installs

26 files under `/usr/local`: 3 shared-library entries, 2 headers.

```
/usr/local/lib/libsndfile.so
/usr/local/lib/libsndfile.so.1
/usr/local/lib/libsndfile.so.1.0.37
```

The complete list is `stage/<arch>/.manifest/libsndfile` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa libsndfile
ls dists/8.0/*/ | grep '^libsndfile-'
```

This writes `libsndfile-<ver>-r0.tar.gz` (run time) and `libsndfile-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add libsndfile
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/libsndfile-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/libsndfile-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_libsndfile`](../../tests/src/) links libsndfile the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-libsndfile`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-l`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-libsndfile
/usr/local/bin/qnx-port-tests/test_libsndfile
```

```
== libsndfile ==
  ok   ...
PASS libsndfile
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_libsndfile` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_libsndfile`](../../tests/src/) -- a program linked against libsndfile the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - sf_write_short
   - reopen for reading
   - header round trip
   - sf_read_short
   - samples are bit-exact (lossless format)

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64 virt (mkqnximage image + SDP runtime libraries) | bundle | – | ✅ PASS | 2026-10-30 | – |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | libsndfile 1.2.2-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/libsndfile-1.2.2-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libsndfile 1.2.2-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/aarch64le/libsndfile-1.2.2-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libsndfile 1.2.2-r1 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/aarch64le/libsndfile-1.2.2-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libsndfile 1.2.2-r2 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/aarch64le/libsndfile-1.2.2-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libsndfile 1.2.2-r3 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/libsndfile-1.2.2-r3.log) |
| x86_64 | QEMU x86_64 (mkqnximage image + SDP runtime libraries) | bundle | – | ✅ PASS | 2026-10-30 | – |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | – | ✅ PASS | 2026-10-30 | – |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | libsndfile 1.2.2-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/libsndfile-1.2.2-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libsndfile 1.2.2-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/x86_64/libsndfile-1.2.2-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libsndfile 1.2.2-r1 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/libsndfile-1.2.2-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libsndfile 1.2.2-r2 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/libsndfile-1.2.2-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libsndfile 1.2.2-r3 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/libsndfile-1.2.2-r3.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.2.2**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add libsndfile=<version>`), sources in `ported/libsndfile/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates libsndfile`; port one with `scripts/port-update libsndfile`.

<details><summary>recipe.sh</summary>

```bash
VERSION=1.2.2; GIT=https://github.com/libsndfile/libsndfile.git; REF=1.2.2
DEPS="libogg libvorbis flac opus"
CMAKE_ARGS_EXTRA=( -DBUILD_SHARED_LIBS=ON -DBUILD_PROGRAMS=OFF -DBUILD_EXAMPLES=OFF
                   -DBUILD_TESTING=OFF -DENABLE_EXTERNAL_LIBS=ON -DENABLE_MPEG=OFF
                   -DCMAKE_POSITION_INDEPENDENT_CODE=ON
                   # the build machine's Python makes the symbol files; SDP 8.0.6
                   # has a python3 for the target, which cmake found instead
                   -DPYTHON_EXECUTABLE=/usr/bin/python3 )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
