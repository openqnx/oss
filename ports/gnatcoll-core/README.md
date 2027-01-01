# gnatcoll-core 26.0.0

> GNAT Components Collection: core packages (JSON, VFS, traces, projects)

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/AdaCore/gnatcoll-core.git (tag `v26.0.0`) |
| Build system | custom (see recipe) |
| QNX patches | 1 |
| Build dependencies | [`gnat-runtime`](../gnat-runtime/) [`gprbuild`](../gprbuild/) [`xmlada`](../xmlada/) [`libgpr`](../libgpr/) |
| Run-time dependencies | [`gnat-runtime`](../gnat-runtime/) [`libgpr`](../libgpr/) [`xmlada`](../xmlada/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_gnatcoll`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `gnatcoll-core` (programs, shared libraries, run-time data) and `gnatcoll-core-dev` (headers, pkg-config/CMake files, static libraries; needs `gnatcoll-core`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`gnatcoll-core`](https://openqnx.github.io/oss/package/x86_64/gnatcoll-core.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/gnatcoll-core.html)) · [`gnatcoll-core-dev`](https://openqnx.github.io/oss/package/x86_64/gnatcoll-core-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/gnatcoll-core-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add gnatcoll-core` (dependencies come along); one version: `apk add gnatcoll-core=<version>` | `apk del gnatcoll-core` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install gnatcoll-core` (dependencies first) | `oss-get remove gnatcoll-core` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`gnatcoll-core-dev` the same way, by its own name (`apk add gnatcoll-core-dev`, `oss-get install gnatcoll-core-dev`, by hand with its own file and list `gnatcoll-core-dev.list`); remove it before `gnatcoll-core`, which it needs.

```sh
# on the QNX target, as root
apk add gnatcoll-core gnatcoll-core-dev
apk add qnx-test-gnatcoll && /usr/local/bin/qnx-port-tests/test_gnatcoll    # its on-target test, from tests-8.0.6-<arch>-g
apk del gnatcoll-core gnatcoll-core-dev qnx-test-gnatcoll
```

By hand (B-2), from the release `packages-8.0.6-<arch>-g`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-g/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/gnatcoll-core.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/gnatcoll-core.list
rm var/lib/manual/gnatcoll-core.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild gnatcoll-core` performs exactly the same steps (2–5) in one command.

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
./scripts/qnxbuild gnat-runtime gprbuild xmlada libgpr
```

### 2. Get the upstream source

```bash
git clone --depth 1 -b v26.0.0 --recurse-submodules --shallow-submodules \
    https://github.com/AdaCore/gnatcoll-core.git src/gnatcoll-core
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/gnatcoll-core < ports/gnatcoll-core/patches/0001-qnx8-os-interface.patch
```

**[`0001-qnx8-os-interface.patch`](patches/0001-qnx8-os-interface.patch)** — QNX SDP 8.0: values and calls that differ from Linux

> Why: GNATCOLL.OS and GNATCOLL.Mmap carry Linux numbers in Ada and use a few
> calls that QNX does not have.
> - open flags: the values of the QNX <fcntl.h>. With the Linux ones O_CREAT was
>   0100, which is not a create flag here.
> - mmap protection: PROT_READ is 0x100 on QNX, not 1; the C wrapper translates.
> - sendfile does not exist; the fallback to read/write is taken on EINVAL or on
>   ENOSYS with the Linux number 38 (89 on QNX), so the wrapper returns EINVAL.
> - struct dirent has d_offset and no d_type; inode 0 does not mean the end.
> - no SA_RESTART: read, write and waitpid continue after EINTR in C wrappers.
> - madvise is posix_madvise; pipe2 exists; the path of the running program is
>   the content of /proc/self/exefile; dlopen is in libc (no -ldl).
> - getRSS.c did not know QNX: the current size is reported as 0 (unknown), the
>   peak is getrusage's, as on other unix systems.
> The unix case of the project file names the QNX constants directly: the port
> builds for QNX only.

Touches: `core/gnatcoll_core.gpr`, `core/src/executable_path.c`, `core/src/gnatcoll_support.c`, `core/src/os/gnatcoll-os-fs.adb`, `core/src/os/gnatcoll-os-fs.ads`, `core/src/os/unix/gnatcoll-os-libc.ads` … · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/gnatcoll-core; B=build/$QNX_ARCH/gnatcoll-core; mkdir -p $B
```

```bash
do_patch() {
  # what upstream's gnatcoll_*.gpr.py write as the defaults before a build
  sed -i -e 's/_VERSION_DEFAULT\( *\):= "[0-9.]*"/_VERSION_DEFAULT\1:= "'$VERSION'"/' "$SRCROOT"/*/config/*_constants.gpr
}
```

```bash
do_configure() { rm -rf "$B" && cp -a "$S" "$B"; }
```

```bash
do_build() {
  ada_env || return 1; cd "$B" || return 1
  # core includes minimal, and projects core, by name: from the tree being built
  export GPR_PROJECT_PATH="$B/minimal:$B/core:$B/projects:$GPR_PROJECT_PATH"
  local k p
  for k in $ADA_KINDS; do for p in $_PARTS; do
    ada_lib_build $k $p/gnatcoll_$p.gpr || return 1; done; done
}
```

```bash
do_install() {
  ada_env || return 1; cd "$B" || return 1
  export GPR_PROJECT_PATH="$B/minimal:$B/core:$B/projects:$GPR_PROJECT_PATH"
  local k p
  for k in $ADA_KINDS; do for p in $_PARTS; do
    ada_lib_install $k $p/gnatcoll_$p.gpr --install-name=gnatcoll_$p || return 1; done; done
  # the project that names all of them ("with "gnatcoll";"), which the bindings use
  install -m644 "$S/gnatcoll.gpr" "$STAGE$PREFIX/share/gpr/gnatcoll.gpr"
  ada_shlibs_to_libdir && ada_check_installed || return 1
  install -Dm644 -t "$STAGE$PREFIX/share/doc/gnatcoll-core" "$S/COPYING3" "$S/COPYING.RUNTIME"
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- gnatcoll-core: the GNAT Components Collection, core packages: GNATCOLL.JSON, VFS, Traces, Mmap, Email, Config, Templates, Strings, Hash (BLAKE3, xxHash), OS.Process, Promises, ... (gnatcoll_minimal, gnatcoll_core) and GNATCOLL.Projects, which reads GPRbuild project files (gnatcoll_projects, uses libgpr). "with "gnatcoll";" names all of them. License: GPL-3.0-or-later with the GCC Runtime Library Exception 3.1. Every library source with a license header has the exception, and COPYING.RUNTIME comes with the release: programs that link it keep their own license. The BLAKE3 C code is CC0-1.0 or Apache-2.0, xxHash is BSD-2-Clause.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH gnatcoll-core`.

### 5. What it installs

965 files under `/usr/local`: 6 shared-library entries, 651 headers.

```
/usr/local/lib/libgnatcoll_core.so
/usr/local/lib/libgnatcoll_core.so.26.0.0
/usr/local/lib/libgnatcoll_minimal.so
/usr/local/lib/libgnatcoll_minimal.so.26.0.0
/usr/local/lib/libgnatcoll_projects.so
/usr/local/lib/libgnatcoll_projects.so.26.0.0
```

The complete list is `stage/<arch>/.manifest/gnatcoll-core` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa gnatcoll-core
ls dists/8.0/*/ | grep '^gnatcoll-core-'
```

This writes `gnatcoll-core-<ver>-r0.tar.gz` (run time) and `gnatcoll-core-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add gnatcoll-core
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/gnatcoll-core-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/gnatcoll-core-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_gnatcoll`](../../tests/src/) links gnatcoll-core the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-gnatcoll`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-g`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-gnatcoll
/usr/local/bin/qnx-port-tests/test_gnatcoll
```

```
== gnatcoll-core ==
  ok   ...
PASS gnatcoll-core
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_gnatcoll` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_gnatcoll`](../../tests/src/) -- a program linked against gnatcoll-core the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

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

This recipe builds **26.0.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add gnatcoll-core=<version>`), sources in `ported/gnatcoll-core/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates gnatcoll-core`; port one with `scripts/port-update gnatcoll-core`.

<details><summary>recipe.sh</summary>

```bash
# gnatcoll-core: the GNAT Components Collection, core packages: GNATCOLL.JSON, VFS, Traces,
# Mmap, Email, Config, Templates, Strings, Hash (BLAKE3, xxHash), OS.Process, Promises, ...
# (gnatcoll_minimal, gnatcoll_core) and GNATCOLL.Projects, which reads GPRbuild project files
# (gnatcoll_projects, uses libgpr). "with "gnatcoll";" names all of them.
#
# License: GPL-3.0-or-later with the GCC Runtime Library Exception 3.1. Every library source
# with a license header has the exception, and COPYING.RUNTIME comes with the release:
# programs that link it keep their own license. The BLAKE3 C code is CC0-1.0 or Apache-2.0,
# xxHash is BSD-2-Clause.
VERSION=26.0.0; GIT=https://github.com/AdaCore/gnatcoll-core.git; REF=v26.0.0
BUILDSYS=custom
DEPS="gnat-runtime gprbuild xmlada libgpr"
. "$WS/ports/gprbuild/files/ada-env.sh"
_PARTS="minimal core projects"
do_patch() {
  # what upstream's gnatcoll_*.gpr.py write as the defaults before a build
  sed -i -e 's/_VERSION_DEFAULT\( *\):= "[0-9.]*"/_VERSION_DEFAULT\1:= "'$VERSION'"/' "$SRCROOT"/*/config/*_constants.gpr
}
do_configure() { rm -rf "$B" && cp -a "$S" "$B"; }
do_build() {
  ada_env || return 1; cd "$B" || return 1
  # core includes minimal, and projects core, by name: from the tree being built
  export GPR_PROJECT_PATH="$B/minimal:$B/core:$B/projects:$GPR_PROJECT_PATH"
  local k p
  for k in $ADA_KINDS; do for p in $_PARTS; do
    ada_lib_build $k $p/gnatcoll_$p.gpr || return 1; done; done
}
do_install() {
  ada_env || return 1; cd "$B" || return 1
  export GPR_PROJECT_PATH="$B/minimal:$B/core:$B/projects:$GPR_PROJECT_PATH"
  local k p
  for k in $ADA_KINDS; do for p in $_PARTS; do
    ada_lib_install $k $p/gnatcoll_$p.gpr --install-name=gnatcoll_$p || return 1; done; done
  # the project that names all of them ("with "gnatcoll";"), which the bindings use
  install -m644 "$S/gnatcoll.gpr" "$STAGE$PREFIX/share/gpr/gnatcoll.gpr"
  ada_shlibs_to_libdir && ada_check_installed || return 1
  install -Dm644 -t "$STAGE$PREFIX/share/doc/gnatcoll-core" "$S/COPYING3" "$S/COPYING.RUNTIME"
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
