# radare2 6.2.6

> Reverse engineering framework: disassembler, analysis, binary inspection and patching (r2, rabin2, rasm2, rax2, ...)

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/radareorg/radare2/releases/download/6.2.6/radare2-6.2.6.tar.xz |
| SHA-256 | `1a0e09c0f781337ae8cd3f4a1d295ac64344d0b019031f75755dbc8e246b9f8a` |
| Build system | Meson |
| QNX patches | 1 |
| Build dependencies | [`zlib`](../zlib/) [`lz4`](../lz4/) [`xxhash`](../xxhash/) |
| Run-time dependencies | [`lz4`](../lz4/) [`xxhash`](../xxhash/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_radare2`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `radare2` (programs, shared libraries, run-time data) and `radare2-dev` (headers, pkg-config/CMake files, static libraries; needs `radare2`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`radare2`](https://openqnx.github.io/oss/package/x86_64/radare2.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/radare2.html)) · [`radare2-dev`](https://openqnx.github.io/oss/package/x86_64/radare2-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/radare2-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add radare2` (dependencies come along); one version: `apk add radare2=<version>` | `apk del radare2` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install radare2` (dependencies first) | `oss-get remove radare2` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`radare2-dev` the same way, by its own name (`apk add radare2-dev`, `oss-get install radare2-dev`, by hand with its own file and list `radare2-dev.list`); remove it before `radare2`, which it needs.

```sh
# on the QNX target, as root
apk add radare2 radare2-dev
apk add qnx-test-radare2 && /usr/local/bin/qnx-port-tests/test_radare2    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del radare2 radare2-dev qnx-test-radare2
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/radare2.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/radare2.list
rm var/lib/manual/radare2.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild radare2` performs exactly the same steps (2–5) in one command.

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
./scripts/qnxbuild zlib lz4 xxhash
```

### 2. Get the upstream source

```bash
URL=https://github.com/radareorg/radare2/releases/download/6.2.6/radare2-6.2.6.tar.xz
mkdir -p dist src/radare2
curl -fL -o dist/$(basename $URL) $URL
echo "1a0e09c0f781337ae8cd3f4a1d295ac64344d0b019031f75755dbc8e246b9f8a  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/radare2 --strip-components=1
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/radare2 < ports/radare2/patches/0001-cross-build-sdb-tool.patch
```

**[`0001-cross-build-sdb-tool.patch`](patches/0001-cross-build-sdb-tool.patch)** — Generate the sdb databases with a build-machine sdb in cross builds.

> The databases radare2 installs (syscall tables, C types, opcode and
> format descriptions, Windows DLL ordinals) are generated while building
> by running sdb: custom_target commands name sdb_exe, the sdb executable
> of the sdb subproject. In a cross build that executable is built for the
> host machine (QNX), so Meson cannot run it ("an exe_wrapper is needed").
> The sdb subproject's own "sdb_native" executable does not help: it is
> not declared native and links the cross-built library. Upstream's
> Makefile build makes a separate build-machine sdb for this (shlr/Makefile,
> sdb-host). Do the same here: in a cross build the generators take an sdb
> for the build machine from the native file or PATH (sdb_tool); sdb_exe
> itself is still what is installed as bin/r2sdb. Native builds and the
> UEFI build (which generates no databases) are unchanged.
>
> ---

Touches: `libr/anal/d/meson.build`, `libr/asm/d/meson.build`, `libr/bin/d/dll/meson.build`, `libr/bin/d/meson.build`, `libr/fs/d/meson.build`, `libr/syscall/d/meson.build` … · Upstream status: Pending

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/radare2; B=build/$QNX_ARCH/radare2; mkdir -p $B
```

```bash
do_configure() {
  local n="$B/qnx-native"
  # sdb for the build machine, from a copy of the subproject (the source
  # tree is shared by both architectures' builds); plain host compiler.
  rm -rf "$n" && mkdir -p "$n/bin" && cp -a "$S/subprojects/sdb" "$n/sdb" || return 1
  env -u CC -u CXX -u CFLAGS -u CXXFLAGS -u LDFLAGS -u CPPFLAGS -u AR -u RANLIB \
    make -C "$n/sdb/src" CC=gcc AR=ar RANLIB=ranlib CFLAGS="-O2 -DUSE_MMAN=0" bin || return 1
  cp "$n/sdb/src/sdb" "$n/bin/sdb" || return 1
  PATH="$n/bin:$PATH" \
  meson setup "$B" "$S" --cross-file "$QNX_MESON_DIR/meson-$arch.ini" \
    --native-file "$QNX_MESON_DIR/meson-native.ini" \
    --prefix="$PREFIX" --buildtype=release --default-library=both "${MESON_ARGS_EXTRA[@]}"
}
```

```bash
do_install() {
  DESTDIR="$STAGE" ninja -C "$B" install || return 1
  ln -sf radare2 "$STAGE$PREFIX/bin/r2"
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- radare2: reverse engineering framework -- radare2 (r2) with analysis, disassembly and assembly for x86, Arm/AArch64, RISC-V, MIPS, PowerPC and more, ESIL emulation, binary formats (ELF, PE, Mach-O, DEX, wasm, QNX LMF, ...), hashing, searching and patching; the tools rabin2, rasm2, rax2, rahash2, radiff2, rafind2, ragg2, rarun2, rasign2, rafs2, ravc2, rapatch2, r2agent, r2pm, r2r, and the libr_* libraries (libr_core, libr_anal, libr_bin, ...) with their pkg-config files. The release archive (radare2-6.2.6.tar.xz) carries the Meson subprojects (sdb, capstone-v5 with radare2's capstone fixes, zydis, quickjs-ng): no download while building. GitHub's tag archive does not, and Meson would git clone them. Capstone is radare2's own copy (5.0.9 plus five fixes of its x86, Arm and SuperH decoders that the release of the capstone component lacks), linked into libr_arch: ports/capstone (libcapstone.so.5) is not used, so both can be installed (-Duse_sys_capstone=true would switch). zlib, lz4 and xxHash are the components' libraries, not the bundled ones. No native debugger: QNX has no ptrace() (<sys/ptrace.h>); debugging goes through /proc and devctl, which radare2 does not implement, and its meson.build would otherwise turn HAVE_PTRACE on for "qnx". The remote debug plugins (gdb://, QNX pdebug qnx://, ...) do not depend on it and stay. -Ddebugger=false is what the other platforms without ptrace get. The version: radare2 asks git (rev-list, describe, rev-parse) in its source directory, and src/radare2 is inside this workspace's repository, so it would report this repository's commit: the values are given. Cross build: radare2 generates its sdb databases by running sdb while building; patches/0001 makes Meson run a build-machine sdb, which do_configure builds from the bundled sdb subproject with the host compiler (as upstream's Makefile build does, shlr/Makefile sdb-host). Shared libraries only (the plugins are linked into them).
- The Makefile build links r2 to radare2; the Meson build does not.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH radare2`.

### 5. What it installs

751 files under `/usr/local`: 47 shared-library entries, 18 programs, 182 headers.

```
/usr/local/lib/libr_anal.so
/usr/local/lib/libr_anal.so.6.2.6
/usr/local/lib/libr_arch.so
/usr/local/lib/libr_arch.so.6.2.6
/usr/local/lib/libr_asm.so
/usr/local/lib/libr_asm.so.6.2.6
/usr/local/lib/libr_bin.so
/usr/local/lib/libr_bin.so.6.2.6
/usr/local/lib/libr_bp.so
/usr/local/lib/libr_bp.so.6.2.6
/usr/local/lib/libr_config.so
/usr/local/lib/libr_config.so.6.2.6
/usr/local/lib/libr_cons.so
/usr/local/lib/libr_cons.so.6.2.6
/usr/local/lib/libr_core.so
/usr/local/lib/libr_core.so.6.2.6
...
```

The complete list is `stage/<arch>/.manifest/radare2` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa radare2
ls dists/8.0/*/ | grep '^radare2-'
```

This writes `radare2-<ver>-r0.tar.gz` (run time) and `radare2-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add radare2
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/radare2-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/radare2-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_radare2`](../../tests/src/) links radare2 the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-radare2`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-radare2
/usr/local/bin/qnx-port-tests/test_radare2
```

```
== radare2 ==
  ok   ...
PASS radare2
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_radare2` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_radare2`](../../tests/src/) -- a program linked against radare2 the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`.

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | radare2 6.2.6-r0 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/radare2-6.2.6-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | radare2 6.2.6-r1 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/radare2-6.2.6-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | radare2 6.2.6-r0 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/radare2-6.2.6-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | radare2 6.2.6-r1 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/radare2-6.2.6-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **6.2.6**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add radare2=<version>`), sources in `ported/radare2/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates radare2`; port one with `scripts/port-update radare2`.

<details><summary>recipe.sh</summary>

```bash
# radare2: reverse engineering framework -- radare2 (r2) with analysis,
# disassembly and assembly for x86, Arm/AArch64, RISC-V, MIPS, PowerPC and
# more, ESIL emulation, binary formats (ELF, PE, Mach-O, DEX, wasm, QNX
# LMF, ...), hashing, searching and patching; the tools rabin2, rasm2,
# rax2, rahash2, radiff2, rafind2, ragg2, rarun2, rasign2, rafs2, ravc2,
# rapatch2, r2agent, r2pm, r2r, and the libr_* libraries (libr_core,
# libr_anal, libr_bin, ...) with their pkg-config files.
# The release archive (radare2-6.2.6.tar.xz) carries the Meson subprojects
# (sdb, capstone-v5 with radare2's capstone fixes, zydis, quickjs-ng): no
# download while building. GitHub's tag archive does not, and Meson would
# git clone them.
# Capstone is radare2's own copy (5.0.9 plus five fixes of its x86, Arm and
# SuperH decoders that the release of the capstone component lacks),
# linked into libr_arch: ports/capstone (libcapstone.so.5) is not used, so
# both can be installed (-Duse_sys_capstone=true would switch).
# zlib, lz4 and xxHash are the components' libraries, not the bundled ones.
# No native debugger: QNX has no ptrace() (<sys/ptrace.h>); debugging goes
# through /proc and devctl, which radare2 does not implement, and its
# meson.build would otherwise turn HAVE_PTRACE on for "qnx". The remote
# debug plugins (gdb://, QNX pdebug qnx://, ...) do not depend on it and
# stay. -Ddebugger=false is what the other platforms without ptrace get.
# The version: radare2 asks git (rev-list, describe, rev-parse) in its
# source directory, and src/radare2 is inside this workspace's repository,
# so it would report this repository's commit: the values are given.
# Cross build: radare2 generates its sdb databases by running sdb while
# building; patches/0001 makes Meson run a build-machine sdb, which
# do_configure builds from the bundled sdb subproject with the host
# compiler (as upstream's Makefile build does, shlr/Makefile sdb-host).
# Shared libraries only (the plugins are linked into them).
VERSION=6.2.6
TARBALL=https://github.com/radareorg/radare2/releases/download/6.2.6/radare2-6.2.6.tar.xz
SHA256=1a0e09c0f781337ae8cd3f4a1d295ac64344d0b019031f75755dbc8e246b9f8a
DEPS="zlib lz4 xxhash"
BUILDSYS=meson
MESON_ARGS_EXTRA=( --default-library=shared -Ddebugger=false -Dwant_ptrace_wrap=false
                   -Duse_sys_zlib=true -Duse_sys_lz4=true -Duse_sys_xxhash=true -Duse_sys_capstone=false
                   -Dr2_version_commit=0 -Dr2_gittap=$VERSION -Dr2_gittip=$VERSION )
do_configure() {
  local n="$B/qnx-native"
  # sdb for the build machine, from a copy of the subproject (the source
  # tree is shared by both architectures' builds); plain host compiler.
  rm -rf "$n" && mkdir -p "$n/bin" && cp -a "$S/subprojects/sdb" "$n/sdb" || return 1
  env -u CC -u CXX -u CFLAGS -u CXXFLAGS -u LDFLAGS -u CPPFLAGS -u AR -u RANLIB \
    make -C "$n/sdb/src" CC=gcc AR=ar RANLIB=ranlib CFLAGS="-O2 -DUSE_MMAN=0" bin || return 1
  cp "$n/sdb/src/sdb" "$n/bin/sdb" || return 1
  PATH="$n/bin:$PATH" \
  meson setup "$B" "$S" --cross-file "$QNX_MESON_DIR/meson-$arch.ini" \
    --native-file "$QNX_MESON_DIR/meson-native.ini" \
    --prefix="$PREFIX" --buildtype=release --default-library=both "${MESON_ARGS_EXTRA[@]}"
}
# The Makefile build links r2 to radare2; the Meson build does not.
do_install() {
  DESTDIR="$STAGE" ninja -C "$B" install || return 1
  ln -sf radare2 "$STAGE$PREFIX/bin/r2"
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
