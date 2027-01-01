# gnat-runtime 14.3.0

> GNAT Ada run-time shared libraries (libgnat, libgnarl) from GCC 14.3.0

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | see recipe.sh |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_gnat_runtime`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `gnat-runtime`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`gnat-runtime`](https://openqnx.github.io/oss/package/x86_64/gnat-runtime.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/gnat-runtime.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add gnat-runtime` (dependencies come along); one version: `apk add gnat-runtime=<version>` | `apk del gnat-runtime` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install gnat-runtime` (dependencies first) | `oss-get remove gnat-runtime` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-gnat-runtime && /usr/local/bin/qnx-port-tests/test_gnat_runtime    # its on-target test, from tests-8.0.6-<arch>-g
apk del gnat-runtime qnx-test-gnat-runtime
```

By hand (B-2), from the release `packages-8.0.6-<arch>-g`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-g/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/gnat-runtime.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/gnat-runtime.list
rm var/lib/manual/gnat-runtime.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild gnat-runtime` performs exactly the same steps (2–5) in one command.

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

Fetched by the recipe's `do_fetch` hook:

```bash
do_fetch() {
  _gnat_toolchain || return 1
  [ -f "$(_gnat_adalib)/libgnat-14.so" ] || { echo "!! no libgnat-14.so in $(_gnat_adalib)"; return 1; }
  # no source of its own: a note of where the libraries come from (an empty tree is a failed fetch)
  mkdir -p "$SRCROOT" && echo "libgnat-14.so, libgnarl-14.so from the gnat-cross toolchain $VERSION" > "$SRCROOT/SOURCE"
}
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/gnat-runtime; B=build/$QNX_ARCH/gnat-runtime; mkdir -p $B
```

```bash
do_build() { _gnat_toolchain; }
```

```bash
do_install() {
  local L; L=$(_gnat_adalib)
  install -Dm755 "$L/libgnat-14.so" "$STAGE$PREFIX/lib/libgnat-14.so" || return 1
  install -Dm755 "$L/libgnarl-14.so" "$STAGE$PREFIX/lib/libgnarl-14.so" || return 1
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- gnat-runtime: the shared GNAT Ada run-time, libgnat-14.so and libgnarl-14.so (tasking), for Ada programs built with the gnat-cross toolchain and "gnatmake -R ... -bargs -shared". The libraries are taken from that toolchain (built together with it from the same patched GCC 14.3.0, see ports/gnat-cross), not built again here. libgcc_s.so.1 is not in this package: QNX ships that soname in /lib, and the run-time links against QNX's (the toolchain's own libgcc_s, built without symbol versions as QNX's is, is removed from the toolchain). The toolchain is hosttools/gnat-qnx; when it is not there, the build unpacks the gnat-cross release file (GNAT_TARBALL, checked against GNAT_SHA256) from dist/ and points it at this SDP with its setup.sh.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH gnat-runtime`.

### 5. What it installs

2 files under `/usr/local`: 2 shared-library entries.

```
/usr/local/lib/libgnarl-14.so
/usr/local/lib/libgnat-14.so
```

The complete list is `stage/<arch>/.manifest/gnat-runtime` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa gnat-runtime
ls dists/8.0/*/ | grep '^gnat-runtime-'
```

This writes `gnat-runtime-<ver>-r0.tar.gz` (run time), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add gnat-runtime
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/gnat-runtime-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/gnat-runtime-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_gnat_runtime`](../../tests/src/) links gnat-runtime the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-gnat-runtime`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-g`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-gnat-runtime
/usr/local/bin/qnx-port-tests/test_gnat_runtime
```

```
== gnat-runtime ==
  ok   ...
PASS gnat-runtime
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_gnat_runtime` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_gnat_runtime`](../../tests/src/) -- a program linked against gnat-runtime the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - ada_suite […]: … checks PASS
   - ada_suite_sh loads …

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gnat-runtime 14.3.0-r0 | ✅ PASS | 2026-12-22 | [log](../../tests/logs/8.0.6/aarch64le/gnat-runtime-14.3.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gnat-runtime 14.3.0-r1 | ❌ FAIL | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/gnat-runtime-14.3.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gnat-runtime 14.3.0-r2 | ✅ PASS | 2026-12-30 | [log](../../tests/logs/8.0.6/aarch64le/gnat-runtime-14.3.0-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gnat-runtime 14.3.0-r3 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/gnat-runtime-14.3.0-r3.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gnat-runtime 14.3.0-r0 | ✅ PASS | 2026-12-22 | [log](../../tests/logs/8.0.6/x86_64/gnat-runtime-14.3.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gnat-runtime 14.3.0-r1 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/gnat-runtime-14.3.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gnat-runtime 14.3.0-r2 | ✅ PASS | 2026-12-30 | [log](../../tests/logs/8.0.6/x86_64/gnat-runtime-14.3.0-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gnat-runtime 14.3.0-r3 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/gnat-runtime-14.3.0-r3.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **14.3.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add gnat-runtime=<version>`), sources in `ported/gnat-runtime/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates gnat-runtime`; port one with `scripts/port-update gnat-runtime`.

<details><summary>recipe.sh</summary>

```bash
# gnat-runtime: the shared GNAT Ada run-time, libgnat-14.so and libgnarl-14.so (tasking),
# for Ada programs built with the gnat-cross toolchain and "gnatmake -R ... -bargs -shared".
# The libraries are taken from that toolchain (built together with it from the same patched
# GCC 14.3.0, see ports/gnat-cross), not built again here.
# libgcc_s.so.1 is not in this package: QNX ships that soname in /lib, and the run-time
# links against QNX's (the toolchain's own libgcc_s, built without symbol versions as
# QNX's is, is removed from the toolchain).
# The toolchain is hosttools/gnat-qnx; when it is not there, the build unpacks the
# gnat-cross release file (GNAT_TARBALL, checked against GNAT_SHA256) from dist/ and
# points it at this SDP with its setup.sh.
VERSION=14.3.0
BUILDSYS=custom
GNAT_TARBALL=gnat-qnx-14.3.0-r2-linux-x86_64.tar.xz
GNAT_SHA256=e15c2b74e11ac0cb5e51a232ba5d27446b5f6104e17511ad1a836b6ed5e78acd
_gnat_adalib() {
  echo "$WS/hosttools/gnat-qnx/lib/gcc/$QNX_TRIPLE/$VERSION/adalib"
}
_gnat_toolchain() {
  local H="$WS/hosttools" t="$WS/dist/$GNAT_TARBALL"
  if [ ! -x "$H/gnat-qnx/bin/$QNX_TRIPLE-gnatmake" ]; then
    [ -f "$t" ] || { echo "!! no GNAT cross toolchain: hosttools/gnat-qnx, or dist/$GNAT_TARBALL (ports/gnat-cross)"; return 1; }
    echo "$GNAT_SHA256  $t" | sha256sum -c --quiet || { echo "!! $GNAT_TARBALL: wrong SHA-256"; return 1; }
    mkdir -p "$H" && rm -rf "$H/gnat-qnx" && tar xJf "$t" -C "$H" || return 1
  fi
  # the binutils links and sysroots must name this machine's SDP
  "$H/gnat-qnx/setup.sh" "$QNX_SDP_ROOT" >/dev/null
}
do_fetch() {
  _gnat_toolchain || return 1
  [ -f "$(_gnat_adalib)/libgnat-14.so" ] || { echo "!! no libgnat-14.so in $(_gnat_adalib)"; return 1; }
  # no source of its own: a note of where the libraries come from (an empty tree is a failed fetch)
  mkdir -p "$SRCROOT" && echo "libgnat-14.so, libgnarl-14.so from the gnat-cross toolchain $VERSION" > "$SRCROOT/SOURCE"
}
do_build() { _gnat_toolchain; }
do_install() {
  local L; L=$(_gnat_adalib)
  install -Dm755 "$L/libgnat-14.so" "$STAGE$PREFIX/lib/libgnat-14.so" || return 1
  install -Dm755 "$L/libgnarl-14.so" "$STAGE$PREFIX/lib/libgnarl-14.so" || return 1
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
