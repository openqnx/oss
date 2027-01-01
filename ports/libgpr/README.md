# libgpr 26.0.0

> GNAT project file library

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/AdaCore/gprbuild.git (tag `v26.0.0`) |
| Build system | custom (see recipe) |
| QNX patches | 1 |
| Build dependencies | [`gnat-runtime`](../gnat-runtime/) [`gprbuild`](../gprbuild/) [`xmlada`](../xmlada/) |
| Run-time dependencies | [`gnat-runtime`](../gnat-runtime/) [`xmlada`](../xmlada/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_gnatcoll`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `libgpr` (programs, shared libraries, run-time data) and `libgpr-dev` (headers, pkg-config/CMake files, static libraries; needs `libgpr`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`libgpr`](https://openqnx.github.io/oss/package/x86_64/libgpr.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libgpr.html)) · [`libgpr-dev`](https://openqnx.github.io/oss/package/x86_64/libgpr-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libgpr-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add libgpr` (dependencies come along); one version: `apk add libgpr=<version>` | `apk del libgpr` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install libgpr` (dependencies first) | `oss-get remove libgpr` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`libgpr-dev` the same way, by its own name (`apk add libgpr-dev`, `oss-get install libgpr-dev`, by hand with its own file and list `libgpr-dev.list`); remove it before `libgpr`, which it needs.

```sh
# on the QNX target, as root
apk add libgpr libgpr-dev
apk add qnx-test-gnatcoll && /usr/local/bin/qnx-port-tests/test_gnatcoll    # its on-target test, from tests-8.0.6-<arch>-g
apk del libgpr libgpr-dev qnx-test-gnatcoll
```

By hand (B-2), from the release `packages-8.0.6-<arch>-l`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-l/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/libgpr.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/libgpr.list
rm var/lib/manual/libgpr.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild libgpr` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (3 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild gnat-runtime gprbuild xmlada
```

### 2. Get the upstream source

```bash
git clone --depth 1 -b v26.0.0 --recurse-submodules --shallow-submodules \
    https://github.com/AdaCore/gprbuild.git src/libgpr
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/libgpr < ports/libgpr/patches/0001-gnat14-runtime.patch
```

**[`0001-gnat14-runtime.patch`](patches/0001-gnat14-runtime.patch)** — Build with the run-time library of GCC 14

> Why: this release expects the GNAT run-time of a later compiler. GNAT 14 has no
> Ada.Calendar.Conversions.To_Unix_Time_64 (To_Unix_Time returns a 64-bit long on
> the 64-bit systems this is built for), and struct timeval is declared in
> GNAT.Sockets.Thin_Common or in System.C_Time, depending on the 14.x build: a
> declaration of its own does for both. The third difference,
> GNAT.Source_Info.Line as a static function (GPR.Snames), is handled in the
> recipe, which writes the numbers.

Touches: `gpr/src/gpr-compilation-protocol.adb`, `gpr/src/gpr-util-put_resource_usage__unix.adb` · Upstream status: Inappropriate [older compiler]

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/libgpr; B=build/$QNX_ARCH/libgpr; mkdir -p $B
```

```bash
do_patch() {
  gpr_src_prepare || return 1
  # The library file is libgnatprj, not libgpr: gRPC installs a libgpr.so of its own (Debian uses
  # the same name for the same reason). Projects say "with "gpr";" as everywhere else. Upstream
  # gives the shared library no version: without one every release has the same soname.
  sed -i 's/^   for Library_Name use "gpr";/   for Library_Name use "gnatprj";\n   for Library_Version use "libgnatprj.so.'$VERSION'";/' "$SRCROOT/gpr/gpr.gpr"
  grep -q 'libgnatprj.so.'$VERSION "$SRCROOT/gpr/gpr.gpr"
}
```

```bash
do_configure() { rm -rf "$B" && cp -a "$S/gpr" "$B"; }
```

```bash
do_build() {
  ada_env || return 1; cd "$B" || return 1
  local k; for k in $ADA_KINDS; do ada_lib_build $k gpr.gpr -XBUILD=production || return 1; done
}
```

```bash
do_install() {
  ada_env || return 1; cd "$B" || return 1
  local k; for k in $ADA_KINDS; do
    ada_lib_install $k gpr.gpr -XBUILD=production --build-var=GPR_BUILD --install-name=gpr || return 1; done
  ada_shlibs_to_libdir && ada_check_installed || return 1
  install -Dm644 -t "$STAGE$PREFIX/share/doc/libgpr" "$S/COPYING3" "$S/COPYING.RUNTIME"
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- libgpr: the GNAT project file library of GPRbuild ("with "gpr";"), which programs use to read .gpr files (GNATcoll projects, gnatinspect). Same source release as gprbuild. License: GPL-3.0-or-later with the GCC Runtime Library Exception 3.1 (all files in gpr/src): programs that link it keep their own license.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH libgpr`.

### 5. What it installs

384 files under `/usr/local`: 2 shared-library entries, 252 headers.

```
/usr/local/lib/libgnatprj.so
/usr/local/lib/libgnatprj.so.26.0.0
```

The complete list is `stage/<arch>/.manifest/libgpr` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa libgpr
ls dists/8.0/*/ | grep '^libgpr-'
```

This writes `libgpr-<ver>-r0.tar.gz` (run time) and `libgpr-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add libgpr
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/libgpr-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/libgpr-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_gnatcoll`](../../tests/src/) links libgpr the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-gnatcoll`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-g`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-gnatcoll
/usr/local/bin/qnx-port-tests/test_gnatcoll
```

```
== libgpr ==
  ok   ...
PASS libgpr
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_gnatcoll` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_gnatcoll`](../../tests/src/) -- a program linked against libgpr the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - …: … checks

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gnatcoll-bindings 26.0.0-r0 | ❌ FAIL | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/gnatcoll-bindings-26.0.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gnatcoll-bindings 26.0.0-r1 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/gnatcoll-bindings-26.0.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gnatcoll-core 26.0.0-r0 | ❌ FAIL | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/gnatcoll-core-26.0.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gnatcoll-core 26.0.0-r1 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/gnatcoll-core-26.0.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libgpr 26.0.0-r0 | ❌ FAIL | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/libgpr-26.0.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libgpr 26.0.0-r1 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/libgpr-26.0.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gnatcoll-bindings 26.0.0-r2 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/gnatcoll-bindings-26.0.0-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gnatcoll-core 26.0.0-r2 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/gnatcoll-core-26.0.0-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libgpr 26.0.0-r2 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/libgpr-26.0.0-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gnatcoll-bindings 26.0.0-r0 | ❌ FAIL | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/gnatcoll-bindings-26.0.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gnatcoll-bindings 26.0.0-r1 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/gnatcoll-bindings-26.0.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gnatcoll-core 26.0.0-r0 | ❌ FAIL | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/gnatcoll-core-26.0.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gnatcoll-core 26.0.0-r1 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/gnatcoll-core-26.0.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libgpr 26.0.0-r0 | ❌ FAIL | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/libgpr-26.0.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libgpr 26.0.0-r1 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/libgpr-26.0.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gnatcoll-bindings 26.0.0-r2 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/gnatcoll-bindings-26.0.0-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gnatcoll-core 26.0.0-r2 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/gnatcoll-core-26.0.0-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libgpr 26.0.0-r2 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/libgpr-26.0.0-r2.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **26.0.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add libgpr=<version>`), sources in `ported/libgpr/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates libgpr`; port one with `scripts/port-update libgpr`.

<details><summary>recipe.sh</summary>

```bash
# libgpr: the GNAT project file library of GPRbuild ("with "gpr";"), which programs use to
# read .gpr files (GNATcoll projects, gnatinspect). Same source release as gprbuild.
#
# License: GPL-3.0-or-later with the GCC Runtime Library Exception 3.1 (all files in
# gpr/src): programs that link it keep their own license.
VERSION=26.0.0; GIT=https://github.com/AdaCore/gprbuild.git; REF=v26.0.0
BUILDSYS=custom
DEPS="gnat-runtime gprbuild xmlada"
. "$WS/ports/gprbuild/files/ada-env.sh"
do_patch() {
  gpr_src_prepare || return 1
  # The library file is libgnatprj, not libgpr: gRPC installs a libgpr.so of its own (Debian uses
  # the same name for the same reason). Projects say "with "gpr";" as everywhere else. Upstream
  # gives the shared library no version: without one every release has the same soname.
  sed -i 's/^   for Library_Name use "gpr";/   for Library_Name use "gnatprj";\n   for Library_Version use "libgnatprj.so.'$VERSION'";/' "$SRCROOT/gpr/gpr.gpr"
  grep -q 'libgnatprj.so.'$VERSION "$SRCROOT/gpr/gpr.gpr"
}
do_configure() { rm -rf "$B" && cp -a "$S/gpr" "$B"; }
do_build() {
  ada_env || return 1; cd "$B" || return 1
  local k; for k in $ADA_KINDS; do ada_lib_build $k gpr.gpr -XBUILD=production || return 1; done
}
do_install() {
  ada_env || return 1; cd "$B" || return 1
  local k; for k in $ADA_KINDS; do
    ada_lib_install $k gpr.gpr -XBUILD=production --build-var=GPR_BUILD --install-name=gpr || return 1; done
  ada_shlibs_to_libdir && ada_check_installed || return 1
  install -Dm644 -t "$STAGE$PREFIX/share/doc/libgpr" "$S/COPYING3" "$S/COPYING.RUNTIME"
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
