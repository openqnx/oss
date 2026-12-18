# native-toolchain 1.0

> cc, c++, gcc and g++ on the target: clang set up for QNX programs

**🟡 Runtime-standalone** — Needs other components **to build** (listed below), but what it installs runs on the target **on its own**.

| | |
|---|---|
| Upstream | see recipe.sh |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | [`llvm`](../llvm/) [`binutils`](../binutils/) [`pkgconf`](../pkgconf/) [`make`](../make/) |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_native_toolchain`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `native-toolchain`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`native-toolchain`](https://openqnx.github.io/oss/package/x86_64/native-toolchain.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/native-toolchain.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add native-toolchain` (dependencies come along); one version: `apk add native-toolchain=<version>` | `apk del native-toolchain` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install native-toolchain` (dependencies first) | `oss-get remove native-toolchain` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-native-toolchain && /usr/local/bin/qnx-port-tests/test_native_toolchain    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del native-toolchain qnx-test-native-toolchain
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/native-toolchain.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/native-toolchain.list
rm var/lib/manual/native-toolchain.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild native-toolchain` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (21 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild llvm binutils pkgconf make
```

<details><summary>Full build chain (21)</summary>

[`binutils`](../binutils/) [`bzip2`](../bzip2/) [`expat`](../expat/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libunistring`](../libunistring/) [`libxml2`](../libxml2/) [`llvm`](../llvm/) [`make`](../make/) [`msgpack-c`](../msgpack-c/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`pkgconf`](../pkgconf/) [`python3`](../python3/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

Fetched by the recipe's `do_fetch` hook:

```bash
do_fetch() { mkdir -p "$SRCROOT" && cp -a "$RECIPE_DIR/native-toolchain/files/." "$SRCROOT/"; }
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/native-toolchain; B=build/$QNX_ARCH/native-toolchain; mkdir -p $B
```

```bash
do_build() { :; }
```

```bash
do_install() {
  local f
  for f in cc c++ gcc g++; do install -Dm755 "$S/bin/$f" "$STAGE$PREFIX/bin/$f" || return 1; done
  ln -sf pkgconf "$STAGE$PREFIX/bin/pkg-config"
  for f in clang.cfg clang++.cfg; do install -Dm644 "$S/bin/$f" "$STAGE$PREFIX/bin/$f" || return 1; done
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- native-toolchain: cc, c++, gcc and g++ on the target, and the configuration that makes the ported clang (llvm) a ready compiler for QNX programs -- as on QNX Everywhere's images, where cc is clang and gcc/g++ call it. clang needs QNX's headers, start files and link libraries; they are QNX's own files and no package carries them. scripts/target-sysroot copies them from the user's SDP to <prefix>/qnx-sysroot on the target, and clang.cfg / clang++.cfg here (read by clang from its own directory) point --sysroot there. C++ is libc++ on the SDP's libc++.so.2, the ABI of every C++ component here, so programs built on the target link with them. This component is only the wrappers and the configuration (files/); the compiler (llvm), linker (binutils), make and pkg-config (a link to pkgconf) are the components below. cmake and ninja are packages of their own.
- pkg-config: pkgconf installs only "pkgconf"; build systems call pkg-config.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH native-toolchain`.

### 5. What it installs

7 files under `/usr/local`, 7 programs.

```
/usr/local/bin/c++
/usr/local/bin/cc
/usr/local/bin/clang++.cfg
/usr/local/bin/clang.cfg
/usr/local/bin/g++
/usr/local/bin/gcc
/usr/local/bin/pkg-config
```

The complete list is `stage/<arch>/.manifest/native-toolchain` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa native-toolchain
ls dists/8.0/*/ | grep '^native-toolchain-'
```

This writes `native-toolchain-<ver>-r0.tar.gz` (run time) and `native-toolchain-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add native-toolchain
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/native-toolchain-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/native-toolchain-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_native_toolchain`](../../tests/src/) links native-toolchain the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-native-toolchain`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-native-toolchain
/usr/local/bin/qnx-port-tests/test_native_toolchain
```

```
== native-toolchain ==
  ok   ...
PASS native-toolchain
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_native_toolchain` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_native_toolchain`](../../tests/src/) -- a program linked against native-toolchain the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - … is installed
   - clang reads clang.cfg (…)
   - …: C with a thread, libm and ClockTime: …
   - cc -O2 -g -pthread ... -lm: same answer
   - cc -c, then nm: T main
   - … -std=c++20: …
   - the C++ program needs libc++.so.2 (the SDP's libc++)
   - shared library (-fPIC -shared), linked and loaded: square(12) = 144
   - static archive (ar rcs), linked: square(12) = 144
   - cc -fuse-ld=lld links too
   - pkg-config --cflags --libs fmt: …
   - a ported C++ library (fmt) through pkg-config: …
   - make: the built-in rules call cc; the program prints 144
   - cmake -G Ninja configures (…)
   - ninja builds a shared library and two programs
   - the cmake-built programs run: …, …

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | native-toolchain 1.0-r0 | ✅ PASS | 2026-11-11 | [log](../../tests/logs/aarch64le/native-toolchain-1.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | native-toolchain 1.0-r1 | ✅ PASS | 2026-11-11 | [log](../../tests/logs/aarch64le/native-toolchain-1.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | native-toolchain 1.0-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/aarch64le/native-toolchain-1.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | native-toolchain 1.0-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/aarch64le/native-toolchain-1.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | native-toolchain 1.0-r0 | ✅ PASS | 2026-11-11 | [log](../../tests/logs/x86_64/native-toolchain-1.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | native-toolchain 1.0-r1 | ✅ PASS | 2026-11-11 | [log](../../tests/logs/x86_64/native-toolchain-1.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | native-toolchain 1.0-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/native-toolchain-1.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | native-toolchain 1.0-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/native-toolchain-1.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6), target-sysroot | apk:local-dists | native-toolchain 1.0-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/x86_64/native-toolchain-1.0-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add native-toolchain=<version>`), sources in `ported/native-toolchain/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates native-toolchain`; port one with `scripts/port-update native-toolchain`.

<details><summary>recipe.sh</summary>

```bash
# native-toolchain: cc, c++, gcc and g++ on the target, and the configuration
# that makes the ported clang (llvm) a ready compiler for QNX programs -- as
# on QNX Everywhere's images, where cc is clang and gcc/g++ call it.
#
# clang needs QNX's headers, start files and link libraries; they are QNX's
# own files and no package carries them. scripts/target-sysroot copies them
# from the user's SDP to <prefix>/qnx-sysroot on the target, and clang.cfg /
# clang++.cfg here (read by clang from its own directory) point --sysroot
# there. C++ is libc++ on the SDP's libc++.so.2, the ABI of every C++
# component here, so programs built on the target link with them.
# This component is only the wrappers and the configuration (files/); the
# compiler (llvm), linker (binutils), make and pkg-config (a link to pkgconf)
# are the components below. cmake and ninja are packages of their own.
VERSION=1.0
# pkg-config: pkgconf installs only "pkgconf"; build systems call pkg-config.
DEPS="llvm binutils pkgconf make"
RUNTIME_DEPS="llvm binutils pkgconf make"
BUILDSYS=custom
do_fetch() { mkdir -p "$SRCROOT" && cp -a "$RECIPE_DIR/native-toolchain/files/." "$SRCROOT/"; }
do_build() { :; }
do_install() {
  local f
  for f in cc c++ gcc g++; do install -Dm755 "$S/bin/$f" "$STAGE$PREFIX/bin/$f" || return 1; done
  ln -sf pkgconf "$STAGE$PREFIX/bin/pkg-config"
  for f in clang.cfg clang++.cfg; do install -Dm644 "$S/bin/$f" "$STAGE$PREFIX/bin/$f" || return 1; done
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
