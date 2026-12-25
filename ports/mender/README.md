# mender 5.2.1

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/mendersoftware/mender.git (tag `5.2.1`) |
| Build system | CMake |
| QNX patches | 1 |
| Build dependencies | [`boost`](../boost/) [`dbus`](../dbus/) [`libarchive`](../libarchive/) [`lmdb`](../lmdb/) [`openssl`](../openssl/) |
| Run-time dependencies | [`boost`](../boost/) [`dbus`](../dbus/) [`libarchive`](../libarchive/) [`lmdb`](../lmdb/) [`openssl`](../openssl/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_mender`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `mender` (programs, shared libraries, run-time data) and `mender-dev` (headers, pkg-config/CMake files, static libraries; needs `mender`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`mender`](https://openqnx.github.io/oss/package/x86_64/mender.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/mender.html)) · [`mender-dev`](https://openqnx.github.io/oss/package/x86_64/mender-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/mender-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add mender` (dependencies come along); one version: `apk add mender=<version>` | `apk del mender` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install mender` (dependencies first) | `oss-get remove mender` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`mender-dev` the same way, by its own name (`apk add mender-dev`, `oss-get install mender-dev`, by hand with its own file and list `mender-dev.list`); remove it before `mender`, which it needs.

```sh
# on the QNX target, as root
apk add mender mender-dev
apk add qnx-test-mender && /usr/local/bin/qnx-port-tests/test_mender    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del mender mender-dev qnx-test-mender
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/mender.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/mender.list
rm var/lib/manual/mender.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild mender` performs exactly the same steps (2–5) in one command.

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
./scripts/qnxbuild boost dbus libarchive lmdb openssl
```

<details><summary>Full build chain (21)</summary>

[`boost`](../boost/) [`bzip2`](../bzip2/) [`dbus`](../dbus/) [`expat`](../expat/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`libarchive`](../libarchive/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libunistring`](../libunistring/) [`libxml2`](../libxml2/) [`lmdb`](../lmdb/) [`lz4`](../lz4/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`python3`](../python3/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b 5.2.1 --recurse-submodules --shallow-submodules \
    https://github.com/mendersoftware/mender.git src/mender
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/mender < ports/mender/patches/0001-qnx-prefix-paths.patch
```

**[`0001-qnx-prefix-paths.patch`](patches/0001-qnx-prefix-paths.patch)** — QNX: the default configuration directory and the data directory (update modules, identity and inventory scripts) under the install prefix -- <prefix>/etc/mender and <prefix>/share/mender -- instead of /etc/mender and /usr/share/mender: a QNX image's root file system is read-only, and the package installs its modules under the prefix. The data store stays /var/lib/mender (writable). Only when CMAKE_SYSTEM_NAME is QNX.

Touches: `CMakeLists.txt`, `src/client_shared/conf.hpp` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/mender; B=build/$QNX_ARCH/mender; mkdir -p $B
```

```bash
do_install() {
  DESTDIR="$STAGE" cmake --install "$B"
  rm -rf "$STAGE/lib/systemd"; rmdir "$STAGE/lib" 2>/dev/null || true
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- mender: the Mender over-the-air update client (mender-update, mender-auth), from the oss.qnx.com list. Ported by request; see ports/mender/README.md. The configuration and the update modules live under the install prefix (patch 0001: a QNX image's root is read-only); the data store stays /var/lib/mender. The upstream unit tests are not built (they need GTest and a Linux system).
- -Wno-error=array-bounds: GCC 12 warns falsely inside Boost.Beast (buffers_prefix.hpp), and mender builds with -Werror.
- The systemd units (mender-authd/-updated.service, /lib/systemd/system) are left out: QNX has no systemd.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH mender`.

### 5. What it installs

19 files under `/usr/local`, 2 programs.

```
/usr/local/bin/mender-auth
/usr/local/bin/mender-update
```

The complete list is `stage/<arch>/.manifest/mender` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa mender
ls dists/8.0/*/ | grep '^mender-'
```

This writes `mender-<ver>-r0.tar.gz` (run time) and `mender-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add mender
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/mender-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/mender-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_mender`](../../tests/src/) links mender the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-mender`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-mender
/usr/local/bin/qnx-port-tests/test_mender
```

```
== mender ==
  ok   ...
PASS mender
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_mender` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_mender`](../../tests/src/) -- a program linked against mender the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`.

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mender 5.2.1-r0 | ✅ PASS | 2026-12-07 | [log](../../tests/logs/8.0.6/aarch64le/mender-5.2.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mender 5.2.1-r1 | ✅ PASS | 2026-12-08 | [log](../../tests/logs/8.0.6/aarch64le/mender-5.2.1-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mender 5.2.1-r2 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/mender-5.2.1-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mender 5.2.1-r3 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/aarch64le/mender-5.2.1-r3.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mender 5.2.1-r0 | ✅ PASS | 2026-12-07 | [log](../../tests/logs/8.0.6/x86_64/mender-5.2.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mender 5.2.1-r1 | ✅ PASS | 2026-12-08 | [log](../../tests/logs/8.0.6/x86_64/mender-5.2.1-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mender 5.2.1-r2 | ✅ PASS | 2026-12-23 | [log](../../tests/logs/8.0.6/x86_64/mender-5.2.1-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mender 5.2.1-r3 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/x86_64/mender-5.2.1-r3.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **5.2.1**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add mender=<version>`), sources in `ported/mender/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates mender`; port one with `scripts/port-update mender`.

<details><summary>recipe.sh</summary>

```bash
# mender: the Mender over-the-air update client (mender-update, mender-auth),
# from the oss.qnx.com list. Ported by request; see ports/mender/README.md.
# The configuration and the update modules live under the install prefix
# (patch 0001: a QNX image's root is read-only); the data store stays
# /var/lib/mender. The upstream unit tests are not built (they need GTest and
# a Linux system).
VERSION=5.2.1; GIT=https://github.com/mendersoftware/mender.git; REF=5.2.1
DEPS="boost dbus libarchive lmdb openssl"
BUILDSYS=cmake
# -Wno-error=array-bounds: GCC 12 warns falsely inside Boost.Beast
# (buffers_prefix.hpp), and mender builds with -Werror.
CMAKE_ARGS_EXTRA=( -DBUILD_TESTS=OFF -DBUILD_TESTING=OFF "-DCMAKE_CXX_FLAGS_RELEASE=-O3 -DNDEBUG -Wno-error=array-bounds" )
# The systemd units (mender-authd/-updated.service, /lib/systemd/system) are
# left out: QNX has no systemd.
do_install() {
  DESTDIR="$STAGE" cmake --install "$B"
  rm -rf "$STAGE/lib/systemd"; rmdir "$STAGE/lib" 2>/dev/null || true
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
