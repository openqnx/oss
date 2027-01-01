# libhangul 0.2.0

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/libhangul/libhangul.git (tag `libhangul-0.2.0`) |
| Build system | CMake |
| QNX patches | 1 |
| Build dependencies | [`libiconv`](../libiconv/) |
| Run-time dependencies | [`libiconv`](../libiconv/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_libhangul`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `libhangul` (programs, shared libraries, run-time data) and `libhangul-dev` (headers, pkg-config/CMake files, static libraries; needs `libhangul`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`libhangul`](https://openqnx.github.io/oss/package/x86_64/libhangul.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libhangul.html)) · [`libhangul-dev`](https://openqnx.github.io/oss/package/x86_64/libhangul-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libhangul-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add libhangul` (dependencies come along); one version: `apk add libhangul=<version>` | `apk del libhangul` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install libhangul` (dependencies first) | `oss-get remove libhangul` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`libhangul-dev` the same way, by its own name (`apk add libhangul-dev`, `oss-get install libhangul-dev`, by hand with its own file and list `libhangul-dev.list`); remove it before `libhangul`, which it needs.

```sh
# on the QNX target, as root
apk add libhangul libhangul-dev
apk add qnx-test-libhangul && /usr/local/bin/qnx-port-tests/test_libhangul    # its on-target test, from tests-8.0.6-<arch>-l
apk del libhangul libhangul-dev qnx-test-libhangul
```

By hand (B-2), from the release `packages-8.0.6-<arch>-l`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-l/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/libhangul.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/libhangul.list
rm var/lib/manual/libhangul.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild libhangul` performs exactly the same steps (2–5) in one command.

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
./scripts/qnxbuild libiconv
```

### 2. Get the upstream source

```bash
git clone --depth 1 -b libhangul-0.2.0 --recurse-submodules --shallow-submodules \
    https://github.com/libhangul/libhangul.git src/libhangul
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/libhangul < ports/libhangul/patches/0001-hanja-table-load-few-file-calls.patch
```

**[`0001-hanja-table-load-few-file-calls.patch`](patches/0001-hanja-table-load-few-file-calls.patch)** — libhangul: load the Hanja table with few file system calls.

> hanja_table_load() reads hanja.txt (6 MB, 300000 lines) twice through stdio
> and calls ftell() after every line of the second pass. On QNX the stdio
> buffer is 1 KiB and both a read and ftell() are messages to the file system,
> so loading took seconds, and an input method that loads the table at the
> first Hangul key does not answer meanwhile.
>
> Use a 64 KiB buffer and count the offset from the line lengths; the
> resulting table is the same.

Touches: `hangul/hanja.c` · Upstream status: Pending

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/libhangul -B build/$QNX_ARCH/libhangul -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DBUILD_TESTING=OFF \
      -DCMAKE_SHARED_LINKER_FLAGS=-liconv \
      -DCMAKE_EXE_LINKER_FLAGS=-liconv
cmake --build build/$QNX_ARCH/libhangul -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/libhangul
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- libhangul: Hangul input (keyboard automata) and Hanja lookup library. The patch makes loading the Hanja table quick on QNX (seconds before).
- iconv is not in QNX's C library: libhangul converts with the ported libiconv, which has to be named at link time (the build does not look for it).

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH libhangul`.

### 5. What it installs

9 files under `/usr/local`: 3 shared-library entries, 1 headers.

```
/usr/local/lib/libhangul.so
/usr/local/lib/libhangul.so.1
/usr/local/lib/libhangul.so.1.1.0
```

The complete list is `stage/<arch>/.manifest/libhangul` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa libhangul
ls dists/8.0/*/ | grep '^libhangul-'
```

This writes `libhangul-<ver>-r0.tar.gz` (run time) and `libhangul-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add libhangul
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/libhangul-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/libhangul-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_libhangul`](../../tests/src/) links libhangul the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-libhangul`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-l`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-libhangul
/usr/local/bin/qnx-port-tests/test_libhangul
```

```
== libhangul ==
  ok   ...
PASS libhangul
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_libhangul` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_libhangul`](../../tests/src/) -- a program linked against libhangul the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - choseong G + jungseong A is U+AC00 (GA)
   - H + A + N is U+D55C (HAN)
   - U+AC00 is a syllable, U+0041 is not
   - an input context for the 2-set keyboard is created
   - the keys r, k give the preedit GA
   - then s gives GAN (U+AC04)
   - then k commits GA and starts NA (U+B098)

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libhangul 0.2.0-r0 | ✅ PASS | 2026-12-04 | [log](../../tests/logs/8.0.6/aarch64le/libhangul-0.2.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libhangul 0.2.0-r1 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/libhangul-0.2.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libhangul 0.2.0-r2 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/libhangul-0.2.0-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libhangul 0.2.0-r0 | ✅ PASS | 2026-12-04 | [log](../../tests/logs/8.0.6/x86_64/libhangul-0.2.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libhangul 0.2.0-r1 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/libhangul-0.2.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libhangul 0.2.0-r2 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/libhangul-0.2.0-r2.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **0.2.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add libhangul=<version>`), sources in `ported/libhangul/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates libhangul`; port one with `scripts/port-update libhangul`.

<details><summary>recipe.sh</summary>

```bash
# libhangul: Hangul input (keyboard automata) and Hanja lookup library.
# The patch makes loading the Hanja table quick on QNX (seconds before).
VERSION=0.2.0; GIT=https://github.com/libhangul/libhangul.git; REF=libhangul-0.2.0
# iconv is not in QNX's C library: libhangul converts with the ported libiconv, which has
# to be named at link time (the build does not look for it).
DEPS="libiconv"
BUILDSYS=cmake
CMAKE_ARGS_EXTRA=( -DBUILD_TESTING=OFF -DCMAKE_SHARED_LINKER_FLAGS=-liconv -DCMAKE_EXE_LINKER_FLAGS=-liconv )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
