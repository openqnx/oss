# xcb-util-keysyms 0.4.1

> XCB utility library for X11 keysyms: keyboard mapping table, key code and keysym lookups

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://xorg.freedesktop.org/releases/individual/xcb/xcb-util-keysyms-0.4.1.tar.xz |
| SHA-256 | `7c260a5294412aed429df1da2f8afd3bd07b7cba3fec772fba15a613a6d5c638` |
| Build system | GNU Autotools |
| QNX patches | 0 |
| Build dependencies | [`libxcb`](../libxcb/) [`xorgproto`](../xorgproto/) |
| Run-time dependencies | [`libxcb`](../libxcb/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_xcb_util_keysyms`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `xcb-util-keysyms` (programs, shared libraries, run-time data) and `xcb-util-keysyms-dev` (headers, pkg-config/CMake files, static libraries; needs `xcb-util-keysyms`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`xcb-util-keysyms`](https://openqnx.github.io/oss/package/x86_64/xcb-util-keysyms.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/xcb-util-keysyms.html)) · [`xcb-util-keysyms-dev`](https://openqnx.github.io/oss/package/x86_64/xcb-util-keysyms-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/xcb-util-keysyms-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add xcb-util-keysyms` (dependencies come along); one version: `apk add xcb-util-keysyms=<version>` | `apk del xcb-util-keysyms` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install xcb-util-keysyms` (dependencies first) | `oss-get remove xcb-util-keysyms` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`xcb-util-keysyms-dev` the same way, by its own name (`apk add xcb-util-keysyms-dev`, `oss-get install xcb-util-keysyms-dev`, by hand with its own file and list `xcb-util-keysyms-dev.list`); remove it before `xcb-util-keysyms`, which it needs.

```sh
# on the QNX target, as root
apk add xcb-util-keysyms xcb-util-keysyms-dev
apk add qnx-test-xcb-util-keysyms && /usr/local/bin/qnx-port-tests/test_xcb_util_keysyms    # its on-target test, from tests-8.0.6-<arch>-s-z
apk del xcb-util-keysyms xcb-util-keysyms-dev qnx-test-xcb-util-keysyms
```

By hand (B-2), from the release `packages-8.0.6-<arch>-s-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-s-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/xcb-util-keysyms.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/xcb-util-keysyms.list
rm var/lib/manual/xcb-util-keysyms.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild xcb-util-keysyms` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (7 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild libxcb xorgproto
```

<details><summary>Full build chain (7)</summary>

[`libxau`](../libxau/) [`libxcb`](../libxcb/) [`libxdmcp`](../libxdmcp/) [`pthread-stubs`](../pthread-stubs/) [`xcb-proto`](../xcb-proto/) [`xorgproto`](../xorgproto/) [`xtrans`](../xtrans/)
</details>

### 2. Get the upstream source

```bash
URL=https://xorg.freedesktop.org/releases/individual/xcb/xcb-util-keysyms-0.4.1.tar.xz
mkdir -p dist src/xcb-util-keysyms
curl -fL -o dist/$(basename $URL) $URL
echo "7c260a5294412aed429df1da2f8afd3bd07b7cba3fec772fba15a613a6d5c638  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/xcb-util-keysyms --strip-components=1
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

```bash
mkdir -p build/$QNX_ARCH/xcb-util-keysyms && cd build/$QNX_ARCH/xcb-util-keysyms
CC="qcc -V$QCC_TARGET -D_QNX_SOURCE" CXX="q++ -V${QCC_TARGET}_cxx -D_QNX_SOURCE" \
CPP="$QNX_HOST/usr/bin/$QNX_TRIPLE-gcc -E" \
CPPFLAGS="-D_QNX_SOURCE -I$STAGE/usr/local/include -I$QNX_TARGET/usr/include" \
CFLAGS="$CPPFLAGS" CXXFLAGS="$CPPFLAGS" \
LDFLAGS="-L$STAGE/usr/local/lib -Wl,-rpath-link,$STAGE/usr/local/lib \
         -lsocket -lm -leventfd -lepoll -lsignalfd -ltimerfd -lfsnotify" \
$OLDPWD/src/xcb-util-keysyms/configure --host=$QNX_TRIPLE --prefix=/usr/local \
    --enable-shared \
    --disable-static
make -j$(nproc)
make DESTDIR=$STAGE install
cd -
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- xcb-util-keysyms: XCB's keysym helpers (libxcb-keysyms) -- the keyboard mapping of an X display as a table, and key code <-> keysym lookups on it. xcb-imdkit (the XIM protocol library of fcitx5) and fcitx5's X11 support use it.
- xorgproto: <X11/keysymdef.h> and the xproto pkg-config file configure asks for.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH xcb-util-keysyms`.

### 5. What it installs

4 files under `/usr/local`: 2 shared-library entries, 1 headers.

```
/usr/local/lib/libxcb-keysyms.so
/usr/local/lib/libxcb-keysyms.so.1
```

The complete list is `stage/<arch>/.manifest/xcb-util-keysyms` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa xcb-util-keysyms
ls dists/8.0/*/ | grep '^xcb-util-keysyms-'
```

This writes `xcb-util-keysyms-<ver>-r0.tar.gz` (run time) and `xcb-util-keysyms-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add xcb-util-keysyms
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/xcb-util-keysyms-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/xcb-util-keysyms-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_xcb_util_keysyms`](../../tests/src/) links xcb-util-keysyms the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-xcb-util-keysyms`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-s-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-xcb-util-keysyms
/usr/local/bin/qnx-port-tests/test_xcb_util_keysyms
```

```
== xcb-util-keysyms ==
  ok   ...
PASS xcb-util-keysyms
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_xcb_util_keysyms` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_xcb_util_keysyms`](../../tests/src/) -- a program linked against xcb-util-keysyms the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - keypad: KP_5 and KP_Enter, not the digit 5
   - cursor: Left and End, not Return
   - function: F1 and F12, not a
   - PF: KP_F1, not F1
   - misc function: Insert and Menu, not Left
   - modifier: Shift_L, Control_L, Alt_L, Mode_switch
   - the Hangul key and space are not modifiers
   - private keypad range
   - no server on display 97: an error connection
   - no symbol table for a connection in the error state

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | xcb-util-keysyms 0.4.1-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/xcb-util-keysyms-0.4.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | xcb-util-keysyms 0.4.1-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/xcb-util-keysyms-0.4.1-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **0.4.1**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add xcb-util-keysyms=<version>`), sources in `ported/xcb-util-keysyms/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates xcb-util-keysyms`; port one with `scripts/port-update xcb-util-keysyms`.

<details><summary>recipe.sh</summary>

```bash
# xcb-util-keysyms: XCB's keysym helpers (libxcb-keysyms) -- the keyboard
# mapping of an X display as a table, and key code <-> keysym lookups on it.
# xcb-imdkit (the XIM protocol library of fcitx5) and fcitx5's X11 support use it.
VERSION=0.4.1
TARBALL=https://xorg.freedesktop.org/releases/individual/xcb/xcb-util-keysyms-0.4.1.tar.xz
SHA256=7c260a5294412aed429df1da2f8afd3bd07b7cba3fec772fba15a613a6d5c638
# xorgproto: <X11/keysymdef.h> and the xproto pkg-config file configure asks for.
DEPS="libxcb xorgproto"
BUILDSYS=autotools
CONF_ARGS_EXTRA=( --enable-shared --disable-static )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
