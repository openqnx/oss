# xcb-imdkit 1.0.11

> XIM (X Input Method) protocol library on XCB, server and client side; used by fcitx5

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/fcitx/xcb-imdkit.git (tag `1.0.11`) |
| Build system | CMake |
| QNX patches | 0 |
| Build dependencies | [`libxcb`](../libxcb/) [`xcb-util`](../xcb-util/) [`xcb-util-keysyms`](../xcb-util-keysyms/) [`extra-cmake-modules`](../extra-cmake-modules/) |
| Run-time dependencies | [`libxcb`](../libxcb/) [`xcb-util`](../xcb-util/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_xcb_imdkit`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `xcb-imdkit` (programs, shared libraries, run-time data) and `xcb-imdkit-dev` (headers, pkg-config/CMake files, static libraries; needs `xcb-imdkit`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`xcb-imdkit`](https://openqnx.github.io/oss/package/x86_64/xcb-imdkit.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/xcb-imdkit.html)) · [`xcb-imdkit-dev`](https://openqnx.github.io/oss/package/x86_64/xcb-imdkit-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/xcb-imdkit-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add xcb-imdkit` (dependencies come along); one version: `apk add xcb-imdkit=<version>` | `apk del xcb-imdkit` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install xcb-imdkit` (dependencies first) | `oss-get remove xcb-imdkit` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`xcb-imdkit-dev` the same way, by its own name (`apk add xcb-imdkit-dev`, `oss-get install xcb-imdkit-dev`, by hand with its own file and list `xcb-imdkit-dev.list`); remove it before `xcb-imdkit`, which it needs.

```sh
# on the QNX target, as root
apk add xcb-imdkit xcb-imdkit-dev
apk add qnx-test-xcb-imdkit && /usr/local/bin/qnx-port-tests/test_xcb_imdkit    # its on-target test, from tests-8.0.6-<arch>-s-z
apk del xcb-imdkit xcb-imdkit-dev qnx-test-xcb-imdkit
```

By hand (B-2), from the release `packages-8.0.6-<arch>-s-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-s-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/xcb-imdkit.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/xcb-imdkit.list
rm var/lib/manual/xcb-imdkit.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild xcb-imdkit` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (10 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild libxcb xcb-util xcb-util-keysyms extra-cmake-modules
```

<details><summary>Full build chain (10)</summary>

[`extra-cmake-modules`](../extra-cmake-modules/) [`libxau`](../libxau/) [`libxcb`](../libxcb/) [`libxdmcp`](../libxdmcp/) [`pthread-stubs`](../pthread-stubs/) [`xcb-proto`](../xcb-proto/) [`xcb-util`](../xcb-util/) [`xcb-util-keysyms`](../xcb-util-keysyms/) [`xorgproto`](../xorgproto/) [`xtrans`](../xtrans/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b 1.0.11 --recurse-submodules --shallow-submodules \
    https://github.com/fcitx/xcb-imdkit.git src/xcb-imdkit
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/xcb-imdkit -B build/$QNX_ARCH/xcb-imdkit -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DENABLE_TEST=OFF \
      -DUSE_SYSTEM_UTHASH=OFF
cmake --build build/$QNX_ARCH/xcb-imdkit -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/xcb-imdkit
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- xcb-imdkit: the XIM protocol (X Input Method) on XCB -- the server side that fcitx5's XIM front end is built on (X11 programs that type through XIM find the input method with XMODIFIERS=@im=fcitx), and a client side. The text conversions (compound text <-> UTF-8) come from Xlib's sources, inside it.
- extra-cmake-modules: build time only (find_package(ECM): FindXCB, ECMSetupVersion).
- Its tests are build-tree programs (two of them need an X server); the hash table header is the copy in the source (uthash is not a component here).

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH xcb-imdkit`.

### 5. What it installs

15 files under `/usr/local`: 3 shared-library entries, 7 headers.

```
/usr/local/lib/libxcb-imdkit.so
/usr/local/lib/libxcb-imdkit.so.1
/usr/local/lib/libxcb-imdkit.so.1.0.11
```

The complete list is `stage/<arch>/.manifest/xcb-imdkit` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa xcb-imdkit
ls dists/8.0/*/ | grep '^xcb-imdkit-'
```

This writes `xcb-imdkit-<ver>-r0.tar.gz` (run time) and `xcb-imdkit-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add xcb-imdkit
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/xcb-imdkit-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/xcb-imdkit-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_xcb_imdkit`](../../tests/src/) links xcb-imdkit the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-xcb-imdkit`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-s-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-xcb-imdkit
/usr/local/bin/qnx-port-tests/test_xcb_imdkit
```

```
== xcb-imdkit ==
  ok   ...
PASS xcb-imdkit
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_xcb_imdkit` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_xcb_imdkit`](../../tests/src/) -- a program linked against xcb-imdkit the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - UTF-8 goes out as an ESC % G ... ESC % @ segment
   - ASCII round trip
   - Hangul (U+D55C U+AE00) round trip
   - mixed Latin-1 / Hangul / Kanji round trip
   - a Hangul syllable is sent the same way
   - Compound Text in KS C 5601 decodes to U+D55C U+AE00
   - a cut UTF-8 sequence is refused
   - xcb_connect to a display without a server gives an error connection
   - xcb_im_create makes a server object

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | xcb-imdkit 1.0.11-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/xcb-imdkit-1.0.11-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | xcb-imdkit 1.0.11-r1 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/xcb-imdkit-1.0.11-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | xcb-imdkit 1.0.11-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/xcb-imdkit-1.0.11-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | xcb-imdkit 1.0.11-r1 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/xcb-imdkit-1.0.11-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.0.11**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add xcb-imdkit=<version>`), sources in `ported/xcb-imdkit/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates xcb-imdkit`; port one with `scripts/port-update xcb-imdkit`.

<details><summary>recipe.sh</summary>

```bash
# xcb-imdkit: the XIM protocol (X Input Method) on XCB -- the server side that
# fcitx5's XIM front end is built on (X11 programs that type through XIM find
# the input method with XMODIFIERS=@im=fcitx), and a client side. The text
# conversions (compound text <-> UTF-8) come from Xlib's sources, inside it.
VERSION=1.0.11; GIT=https://github.com/fcitx/xcb-imdkit.git; REF=1.0.11
# extra-cmake-modules: build time only (find_package(ECM): FindXCB, ECMSetupVersion).
DEPS="libxcb xcb-util xcb-util-keysyms extra-cmake-modules"
BUILDSYS=cmake
# Its tests are build-tree programs (two of them need an X server); the hash
# table header is the copy in the source (uthash is not a component here).
CMAKE_ARGS_EXTRA=( -DENABLE_TEST=OFF -DUSE_SYSTEM_UTHASH=OFF )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
