# gprbuild 26.0.0

> Project-file build tool for Ada and mixed-language programs

**🟡 Runtime-standalone** — Needs other components **to build** (listed below), but what it installs runs on the target **on its own**.

| | |
|---|---|
| Upstream | see recipe.sh |
| Build system | custom (see recipe) |
| QNX patches | 2 |
| Build dependencies | [`gnat-runtime`](../gnat-runtime/) |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_gprbuild`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `gprbuild` (programs, shared libraries, run-time data) and `gprbuild-dev` (headers, pkg-config/CMake files, static libraries; needs `gprbuild`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`gprbuild`](https://openqnx.github.io/oss/package/x86_64/gprbuild.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/gprbuild.html)) · [`gprbuild-dev`](https://openqnx.github.io/oss/package/x86_64/gprbuild-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/gprbuild-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add gprbuild` (dependencies come along); one version: `apk add gprbuild=<version>` | `apk del gprbuild` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install gprbuild` (dependencies first) | `oss-get remove gprbuild` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`gprbuild-dev` the same way, by its own name (`apk add gprbuild-dev`, `oss-get install gprbuild-dev`, by hand with its own file and list `gprbuild-dev.list`); remove it before `gprbuild`, which it needs.

```sh
# on the QNX target, as root
apk add gprbuild gprbuild-dev
apk add qnx-test-gprbuild && /usr/local/bin/qnx-port-tests/test_gprbuild    # its on-target test, from tests-8.0.6-<arch>-g
apk del gprbuild gprbuild-dev qnx-test-gprbuild
```

By hand (B-2), from the release `packages-8.0.6-<arch>-g`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-g/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/gprbuild.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/gprbuild.list
rm var/lib/manual/gprbuild.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild gprbuild` performs exactly the same steps (2–5) in one command.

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
./scripts/qnxbuild gnat-runtime
```

### 2. Get the upstream source

Fetched by the recipe's `do_fetch` hook:

```bash
do_fetch() {
  _clone https://github.com/AdaCore/gprbuild.git $GPR_COMMIT "$SRCROOT" \
    && _clone https://github.com/AdaCore/gprconfig_kb.git $KB_COMMIT "$SRCROOT/kb" \
    && _clone https://github.com/AdaCore/xmlada.git $XMLADA_COMMIT "$SRCROOT/xmlada"
}
```

### 3. Apply the QNX patches

2 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/gprbuild < ports/gprbuild/patches/0001-kb-qnx8-targets.patch
patch -p1 -d src/gprbuild < ports/gprbuild/patches/0002-gnat14-runtime.patch
```

**[`0001-kb-qnx8-targets.patch`](patches/0001-kb-qnx8-targets.patch)** — QNX SDP 8.0 targets in the gprconfig knowledge base

> Why: the knowledge base knows QNX only as <cpu>-nto-qnx and matches target
> names with "qnx[0-9]*$". The compilers for SDP 8.0 report
> aarch64-unknown-nto-qnx8.0.0 and x86_64-pc-nto-qnx8.0.0: none of the QNX rules
> (shared libraries, -soname, rpath, partial link, response files) matched them,
> so library projects could not be built, and x86_64 QNX had no target set.
> - the version may contain dots, and both triplets belong to a target set
>   (aarch64-qnx, x86_64-qnx);
> - FSF GCC (not only GNAT Pro) with a QNX prefix is found as C and C++ compiler;
> - ar, ranlib and nm have the prefix of the compiler: in a cross toolchain the
>   build machine's ar writes no usable archive index for QNX objects; with the
>   native compiler the prefix is empty and the plain names are used.

Touches: `kb/db/compilers.xml`, `kb/db/cross.xml`, `kb/db/gnat.xml`, `kb/db/linker.xml`, `kb/db/targetset.xml` · Upstream status: Pending

**[`0002-gnat14-runtime.patch`](patches/0002-gnat14-runtime.patch)** — Build with the run-time library of GCC 14

> Why: this release expects the GNAT run-time of a later compiler. GNAT 14 has no
> Ada.Calendar.Conversions.To_Unix_Time_64 (To_Unix_Time returns a 64-bit long on
> the 64-bit systems this is built for), and struct timeval is declared in
> GNAT.Sockets.Thin_Common or in System.C_Time, depending on the 14.x build: a
> declaration of its own does for both. The third difference,
> GNAT.Source_Info.Line as a static function (GPR.Snames), is handled in the
> recipe, which writes the numbers.

Touches: `gpr/src/gpr-compilation-protocol.adb`, `gpr/src/gpr-util-put_resource_usage__unix.adb` · Upstream status: Inappropriate [older compiler]

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/gprbuild; B=build/$QNX_ARCH/gprbuild; mkdir -p $B
```

```bash
do_patch() { gpr_src_prepare; }
```

```bash
do_build() {
  local key="$VERSION $(cat "$WS/ports/gprbuild/patches/"*.patch "$WS/ports/gprbuild/recipe.sh" | sha256sum | cut -c1-16)"
  rm -rf "$B/host" "$B/target" && cp -a "$S" "$B/target" || return 1
  if [ "$(cat "$ADA_GPR/.version" 2>/dev/null)" != "$key" ]; then
    echo "-- GPRbuild for the build machine -> hosttools/gprbuild"
    cp -a "$S" "$B/host" || return 1
    ( ada_host_env "$B/hostbin" || exit 1
      export CC=gcc GNATMAKE=gnatmake CFLAGS="-O2" GNATMAKEFLAGS="-j$(nproc) -bargs -static -largs -static-libgcc -s"
      _bootstrap "$B/host" --prefix="$B/hostinst" ) || return 1
    "$B/hostinst/bin/gprbuild" --version || return 1
    echo "$key" > "$B/hostinst/.version"
    rm -rf "$ADA_GPR.new" && cp -a "$B/hostinst" "$ADA_GPR.new" && rm -rf "$ADA_GPR" && mv "$ADA_GPR.new" "$ADA_GPR" || return 1
  fi
  # static Ada run-time, as upstream builds its tools (-R: no RPATH into the toolchain)
  ( ada_env nogpr || exit 1
    export CC=$QNX_TRIPLE-gcc GNATMAKE="$QNX_TRIPLE-gnatmake -R" CFLAGS="$(ada_cflags)" \
      GNATMAKEFLAGS="-j$(nproc) -bargs -static -Es -largs -static-libgcc -s"
    _bootstrap "$B/target" --prefix="$PREFIX" --build )
}
```

```bash
do_install() {
  DESTDIR="$STAGE" _bootstrap "$B/target" --prefix="$PREFIX" --install || return 1
  # what gprbuild and gprconfig take as the default target
  echo "$QNX_TRIPLE" > "$STAGE$PREFIX/share/gprconfig/default_target"
  install -Dm644 "$S/COPYING3" "$STAGE$PREFIX/share/doc/gprbuild/COPYING3"
  install -m644 "$S/COPYING.RUNTIME" "$STAGE$PREFIX/share/doc/gprbuild/COPYING.RUNTIME"
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- gprbuild: GPRbuild, the project-file build tool for Ada and mixed-language programs (gprbuild, gprconfig, gprclean, gprinstall, gprls, gprname), running on QNX. On the target it drives the compiler of the gnat component (Ada, C) and the assembler and linker of binutils. License: the programs are GPL-3.0-or-later (no run-time exception). They are tools; what they build is not affected. The library part is a component of its own (libgpr). The same source is built twice: first for the build machine, into hosttools/gprbuild -- every other Ada component is built with that one -- and then for the target. Both use upstream's bootstrap.sh (gnatmake only; the XML/Ada sources are compiled in), because GPRbuild and XML/Ada need each other. The build machine needs GNAT 14 for the first step (package gnat-14, see files/ada-env.sh).
- _bootstrap <dir> <options of bootstrap.sh>: in a copy, it writes into the source tree

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH gprbuild`.

### 5. What it installs

82 files under `/usr/local`, 6 programs.

```
/usr/local/bin/gprbuild
/usr/local/bin/gprclean
/usr/local/bin/gprconfig
/usr/local/bin/gprinstall
/usr/local/bin/gprls
/usr/local/bin/gprname
```

The complete list is `stage/<arch>/.manifest/gprbuild` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa gprbuild
ls dists/8.0/*/ | grep '^gprbuild-'
```

This writes `gprbuild-<ver>-r0.tar.gz` (run time) and `gprbuild-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add gprbuild
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/gprbuild-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/gprbuild-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_gprbuild`](../../tests/src/) links gprbuild the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-gprbuild`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-g`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-gprbuild
/usr/local/bin/qnx-port-tests/test_gprbuild
```

```
== gprbuild ==
  ok   ...
PASS gprbuild
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_gprbuild` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_gprbuild`](../../tests/src/) -- a program linked against gprbuild the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - a broken project is refused
   - gprbuild compiles, binds, links; the program runs
   - gprclean

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gprbuild 26.0.0-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/gprbuild-26.0.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gprbuild 26.0.0-r1 | ✅ PASS | 2026-12-30 | [log](../../tests/logs/8.0.6/aarch64le/gprbuild-26.0.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gprbuild 26.0.0-r2 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/gprbuild-26.0.0-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gprbuild 26.0.0-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/gprbuild-26.0.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gprbuild 26.0.0-r1 | ✅ PASS | 2026-12-30 | [log](../../tests/logs/8.0.6/x86_64/gprbuild-26.0.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gprbuild 26.0.0-r2 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/gprbuild-26.0.0-r2.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **26.0.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add gprbuild=<version>`), sources in `ported/gprbuild/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates gprbuild`; port one with `scripts/port-update gprbuild`.

<details><summary>recipe.sh</summary>

```bash
# gprbuild: GPRbuild, the project-file build tool for Ada and mixed-language programs
# (gprbuild, gprconfig, gprclean, gprinstall, gprls, gprname), running on QNX.
# On the target it drives the compiler of the gnat component (Ada, C) and the assembler and
# linker of binutils.
#
# License: the programs are GPL-3.0-or-later (no run-time exception). They are tools; what
# they build is not affected. The library part is a component of its own (libgpr).
#
# The same source is built twice: first for the build machine, into hosttools/gprbuild --
# every other Ada component is built with that one -- and then for the target. Both use
# upstream's bootstrap.sh (gnatmake only; the XML/Ada sources are compiled in), because
# GPRbuild and XML/Ada need each other.
# The build machine needs GNAT 14 for the first step (package gnat-14, see files/ada-env.sh).
VERSION=26.0.0
BUILDSYS=custom
DEPS="gnat-runtime"
GPR_COMMIT=bdfb879cf03643ec8e48a09ce07b08c4a6ff0263     # gprbuild v26.0.0
KB_COMMIT=72c8aca4324a736a434d985ba1d02f5665e33355      # gprconfig_kb v26.0.0
XMLADA_COMMIT=5e5b761eb827f458efd2043a5e9ab03e1a614720  # xmlada v26.0.0
. "$WS/ports/gprbuild/files/ada-env.sh"
_clone() { # <url> <commit> <dir>
  git init -q "$3" && git -C "$3" remote add origin "$1" \
    && git -C "$3" fetch -q --depth 1 origin "$2" \
    && git -C "$3" -c advice.detachedHead=false checkout -q FETCH_HEAD || { rm -rf "$SRCROOT"; return 1; }
}
do_fetch() {
  _clone https://github.com/AdaCore/gprbuild.git $GPR_COMMIT "$SRCROOT" \
    && _clone https://github.com/AdaCore/gprconfig_kb.git $KB_COMMIT "$SRCROOT/kb" \
    && _clone https://github.com/AdaCore/xmlada.git $XMLADA_COMMIT "$SRCROOT/xmlada"
}
do_patch() { gpr_src_prepare; }
# _bootstrap <dir> <options of bootstrap.sh>: in a copy, it writes into the source tree
_bootstrap() {
  local d=$1; shift
  ( cd "$d" && sh ./bootstrap.sh --with-xmlada="$d/xmlada" --with-kb="$d/kb" "$@" )
}
do_build() {
  local key="$VERSION $(cat "$WS/ports/gprbuild/patches/"*.patch "$WS/ports/gprbuild/recipe.sh" | sha256sum | cut -c1-16)"
  rm -rf "$B/host" "$B/target" && cp -a "$S" "$B/target" || return 1
  if [ "$(cat "$ADA_GPR/.version" 2>/dev/null)" != "$key" ]; then
    echo "-- GPRbuild for the build machine -> hosttools/gprbuild"
    cp -a "$S" "$B/host" || return 1
    ( ada_host_env "$B/hostbin" || exit 1
      export CC=gcc GNATMAKE=gnatmake CFLAGS="-O2" GNATMAKEFLAGS="-j$(nproc) -bargs -static -largs -static-libgcc -s"
      _bootstrap "$B/host" --prefix="$B/hostinst" ) || return 1
    "$B/hostinst/bin/gprbuild" --version || return 1
    echo "$key" > "$B/hostinst/.version"
    rm -rf "$ADA_GPR.new" && cp -a "$B/hostinst" "$ADA_GPR.new" && rm -rf "$ADA_GPR" && mv "$ADA_GPR.new" "$ADA_GPR" || return 1
  fi
  # static Ada run-time, as upstream builds its tools (-R: no RPATH into the toolchain)
  ( ada_env nogpr || exit 1
    export CC=$QNX_TRIPLE-gcc GNATMAKE="$QNX_TRIPLE-gnatmake -R" CFLAGS="$(ada_cflags)" \
      GNATMAKEFLAGS="-j$(nproc) -bargs -static -Es -largs -static-libgcc -s"
    _bootstrap "$B/target" --prefix="$PREFIX" --build )
}
do_install() {
  DESTDIR="$STAGE" _bootstrap "$B/target" --prefix="$PREFIX" --install || return 1
  # what gprbuild and gprconfig take as the default target
  echo "$QNX_TRIPLE" > "$STAGE$PREFIX/share/gprconfig/default_target"
  install -Dm644 "$S/COPYING3" "$STAGE$PREFIX/share/doc/gprbuild/COPYING3"
  install -m644 "$S/COPYING.RUNTIME" "$STAGE$PREFIX/share/doc/gprbuild/COPYING.RUNTIME"
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
