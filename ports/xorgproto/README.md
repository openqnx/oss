# xorgproto 2026.2

> X Window System core and extension protocol headers

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://gitlab.freedesktop.org/xorg/proto/xorgproto.git (tag `xorgproto-2026.2`) |
| Build system | Meson |
| QNX patches | 0 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_xorgproto`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `xorgproto-dev` -- header-only: there is no run-time package, the -dev package is the whole component (headers, pkg-config/CMake files).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`xorgproto-dev`](https://openqnx.github.io/oss/package/x86_64/xorgproto-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/xorgproto-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add xorgproto-dev` (dependencies come along); one version: `apk add xorgproto-dev=<version>` | `apk del xorgproto-dev` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install xorgproto-dev` (dependencies first) | `oss-get remove xorgproto-dev` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-xorgproto && /usr/local/bin/qnx-port-tests/test_xorgproto    # its on-target test, from tests-8.0.6-<arch>-s-z
apk del xorgproto-dev qnx-test-xorgproto
```

By hand (B-2), from the release `packages-8.0.6-<arch>-s-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-s-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/xorgproto-dev.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/xorgproto-dev.list
rm var/lib/manual/xorgproto-dev.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild xorgproto` performs exactly the same steps (2–5) in one command.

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
git clone --depth 1 -b xorgproto-2026.2 --recurse-submodules --shallow-submodules \
    https://gitlab.freedesktop.org/xorg/proto/xorgproto.git src/xorgproto
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

```bash
meson setup build/$QNX_ARCH/xorgproto src/xorgproto \
      --cross-file $QNX_MESON_DIR/meson-$QNX_ARCH.ini \
      --native-file $QNX_MESON_DIR/meson-native.ini \
      --prefix=/usr/local --buildtype=release --default-library=both \
      -Dlegacy=false
ninja -C build/$QNX_ARCH/xorgproto
DESTDIR=$STAGE ninja -C build/$QNX_ARCH/xorgproto install
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- Headers only (2024.1 kept in versions/). 2026.1 adds _X_FALLTHROUGH (Xfuncproto.h) and keysyms, includes <poll.h> instead of <sys/poll.h> in Xpoll.h (QNX has both), and widens one pad field in xf86vmproto.h to match its sz_ constant -- only the X server side (xwayland) reads it.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH xorgproto`.

### 5. What it installs

169 files under `/usr/local`, 129 headers.

The complete list is `stage/<arch>/.manifest/xorgproto` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa xorgproto
ls dists/8.0/*/ | grep '^xorgproto-'
```

This writes `xorgproto-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add xorgproto
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/xorgproto-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/xorgproto-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_xorgproto`](../../tests/src/) links xorgproto the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-xorgproto`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-s-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-xorgproto
/usr/local/bin/qnx-port-tests/test_xorgproto
```

```
== xorgproto ==
  ok   ...
PASS xorgproto
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_xorgproto` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_xorgproto`](../../tests/src/) -- a program linked against xorgproto the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - X protocol 11.0
   - request opcodes
   - xReq 4 bytes, xCreateWindowReq 32 = sz_xCreateWindowReq
   - events and errors are 32 bytes, connection prefix
   - InternAtom request, GetProperty reply
   - event codes
   - event masks
   - core keysyms
   - Latin-1, Greek, Euro keysyms
   - XF86 media keysyms
   - XKB constants
   - RandR rotations
   - Render ops and picture types
   - XInput 2 events
   - Shape kinds
   - _X_FALLTHROUGH marks a fallthrough (2026.1 Xfuncproto.h)
   - _X_FALLTHROUGH defined (2026.1 Xfuncproto.h)
   - dead_apostrophe 0xfe8e; Mode_switch is an alias of ISO_Group_Shift
   - Unicode keysyms: U+1E9E capital sharp s, U+2039
   - XF86XK_MediaSelectCD: new alias of XF86XK_CD (0x1008ff53)
   - CreateWindow request: opcode byte 1, length 8 words

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | xorgproto 2024.1-r0 | ✅ PASS | 2026-10-31 | [log](../../tests/logs/aarch64le/xorgproto-2024.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | xorgproto 2024.1-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/xorgproto-2024.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | xorgproto 2024.1-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/aarch64le/xorgproto-2024.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | xorgproto 2024.1-r1 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/xorgproto-2024.1-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | xorgproto 2026.1-r0 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/xorgproto-2026.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | xorgproto 2026.2-r0 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/xorgproto-2026.2-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | xorgproto 2024.1-r0 | ✅ PASS | 2026-10-31 | [log](../../tests/logs/x86_64/xorgproto-2024.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | xorgproto 2024.1-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/xorgproto-2024.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | xorgproto 2024.1-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/x86_64/xorgproto-2024.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | xorgproto 2024.1-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/xorgproto-2024.1-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | xorgproto 2026.1-r0 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/xorgproto-2026.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | xorgproto 2026.2-r0 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/xorgproto-2026.2-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **2026.2**. Kept from earlier: `2024.1` ([recipe and patches](versions/2024.1/)), `2026.1` ([recipe and patches](versions/2026.1/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add xorgproto=<version>`), sources in `ported/xorgproto/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates xorgproto`; port one with `scripts/port-update xorgproto`.

<details><summary>recipe.sh</summary>

```bash
VERSION=2026.2; GIT=https://gitlab.freedesktop.org/xorg/proto/xorgproto.git; REF=xorgproto-2026.2
# Headers only (2024.1 kept in versions/). 2026.1 adds _X_FALLTHROUGH
# (Xfuncproto.h) and keysyms, includes <poll.h> instead of <sys/poll.h> in
# Xpoll.h (QNX has both), and widens one pad field in xf86vmproto.h to
# match its sz_ constant -- only the X server side (xwayland) reads it.
BUILDSYS=meson
MESON_ARGS_EXTRA=( -Dlegacy=false )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
