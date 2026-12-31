# alire 2.1.1

> alr, the Ada package manager: fetch, build and manage Ada crates and toolchains

**🟡 Runtime-standalone** — Needs other components **to build** (listed below), but what it installs runs on the target **on its own**.

| | |
|---|---|
| Upstream | https://github.com/alire-project/alire.git (tag `v2.1.1`) |
| Build system | custom (see recipe) |
| QNX patches | 5 |
| Build dependencies | [`gnat-runtime`](../gnat-runtime/) [`gprbuild`](../gprbuild/) |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_alire`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `alire` (programs, shared libraries, run-time data) and `alire-dev` (headers, pkg-config/CMake files, static libraries; needs `alire`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`alire`](https://openqnx.github.io/oss/package/x86_64/alire.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/alire.html)) · [`alire-dev`](https://openqnx.github.io/oss/package/x86_64/alire-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/alire-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add alire` (dependencies come along); one version: `apk add alire=<version>` | `apk del alire` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install alire` (dependencies first) | `oss-get remove alire` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`alire-dev` the same way, by its own name (`apk add alire-dev`, `oss-get install alire-dev`, by hand with its own file and list `alire-dev.list`); remove it before `alire`, which it needs.

```sh
# on the QNX target, as root
apk add alire alire-dev
apk add qnx-test-alire && /usr/local/bin/qnx-port-tests/test_alire    # its on-target test, from tests-8.0.6-<arch>
apk del alire alire-dev qnx-test-alire
```

By hand (B-2), from the release `packages-8.0.6-<arch>`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/alire.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/alire.list
rm var/lib/manual/alire.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild alire` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (2 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild gnat-runtime gprbuild
```

### 2. Get the upstream source

```bash
git clone --depth 1 -b v2.1.1 --recurse-submodules --shallow-submodules \
    https://github.com/alire-project/alire.git src/alire
```

### 3. Apply the QNX patches

5 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/alire < ports/alire/patches/0001-qnx-operating-system.patch
patch -p1 -d src/alire < ports/alire/patches/0002-host-arch-from-compiler-target.patch
patch -p1 -d src/alire < ports/alire/patches/0003-den-unix-helper-as-c.patch
patch -p1 -d src/alire < ports/alire/patches/0004-gnatcoll-getrss-qnx.patch
patch -p1 -d src/alire < ports/alire/patches/0005-toml-slicer-variables-for-in-out.patch
```

**[`0001-qnx-operating-system.patch`](patches/0001-qnx-operating-system.patch)** — QNX as an operating system of alr

> Why: alr is built for one operating system, named by ALIRE_OS, and the
> project files and Alire.Platforms know FreeBSD, OpenBSD, Linux, macOS and
> Windows only. With any other name the project files are refused.
> - "qnx" is a value of ALIRE_OS; QNX is a value of Operating_Systems, so that
>   manifests can say case(os) ... qnx, crate configurations get
>   Alire_Host_OS = "qnx" and "alr version" reports it;
> - the platform bodies are those of FreeBSD/OpenBSD (no distribution, no
>   system package manager, XDG folders), with one addition: the GNAT package
>   for QNX lives in /usr/local/gnat/bin, a directory that is not in the
>   default PATH (its gcc must not hide another C compiler). When the PATH has
>   no gnat, alr puts that directory in front of the PATH of its own process
>   and of the build environment (alr printenv, alr exec), so that the index's
>   gnat_external definition detects the compiler and gprbuild finds it.

Touches: `alire.gpr`, `alire.toml`, `alire_common.gpr`, `alr.gpr`, `alr_env.gpr`, `dev/functions.sh` … · Upstream status: QNX-specific

**[`0002-host-arch-from-compiler-target.patch`](patches/0002-host-arch-from-compiler-target.patch)** — Host architecture: fall back to what alr was compiled for

> Why: the host architecture is the answer of "uname -m", taken as one of the
> names alr knows (x86_64, aarch64, ...). On QNX "uname -m" names the board
> (x86pc, for example), not the processor, so the architecture was unknown:
> case(host-arch) expressions of manifests chose nothing and crate
> configurations got Alire_Host_Arch = "architecture_unknown". When uname gives
> no known name, the processor part of the compiler's target name is used
> (Standard'Target_Name): alr is a native program, it runs on the architecture
> it was built for.

Touches: `src/alire/alire-platforms-common.adb` · Upstream status: Pending

**[`0003-den-unix-helper-as-c.patch`](patches/0003-den-unix-helper-as-c.patch)** — den: build the Unix helper as C

> Why: den's helper for symbolic links (realpath, lstat, readlink, symlink) is a
> C++ source, although it uses nothing of C++ but extern "C" and the <c...>
> header names. The GNAT toolchain for QNX has compilers for Ada and C only, so
> the project could not be built, neither here nor with alr on the target. The
> Unix file becomes a C source (the Windows one stays C++), the header serves
> both languages, and QNX is accepted next to __unix__ (not every compiler for
> QNX defines that macro).

Touches: `deps/den/den.gpr`, `deps/den/src/denc.h`, `deps/den/src/unix/denc__unix.c` · Upstream status: Pending

**[`0004-gnatcoll-getrss-qnx.patch`](patches/0004-gnatcoll-getrss-qnx.patch)** — gnatcoll: getRSS.c knows QNX

> Why: the file stops with "#error ... unknown OS" unless __unix__, __unix or
> unix is defined, and the GNAT C compiler for QNX defines none of them (only
> __QNX__ and __QNXNTO__). QNX has getrusage, which is what the Unix branch
> uses for the peak size; the current size stays "unknown" (0) as on the BSDs.

Touches: `deps/gnatcoll-slim/src/getRSS.c` · Upstream status: QNX-specific

**[`0005-toml-slicer-variables-for-in-out.patch`](patches/0005-toml-slicer-variables-for-in-out.patch)** — toml_slicer: objects passed as "in out" are variables

> Why: Remove_Array and Remove_Line_From_Array declare the file replacer and
> the loaded text file as constants and then pass them to subprograms whose
> parameter is "in out" (AAA.Filesystem.Replace, AAA.Text_IO.Lines). GNAT 14
> refuses that ("actual for "This" must be a variable"), so alr could not be
> built with the compiler of the gnat component. They are declared as
> variables, as every other user of these two types does.

Touches: `deps/toml_slicer/src/toml_slicer.adb` · Upstream status: Pending

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/alire; B=build/$QNX_ARCH/alire; mkdir -p $B
```

```bash
do_patch() {
  # the tag must still be the commit that "alr version" will report
  if [ -e "$SRCROOT/.git" ]; then
    [ "$(git -C "$SRCROOT" rev-parse HEAD)" = "$_ALR_COMMIT" ] || { echo "!! $REF is not $_ALR_COMMIT"; return 1; }
  fi
  # den's own test material has symbolic links that point to themselves and to parent
  # directories; nothing of it is built, and tools that follow links never come back
  find "$SRCROOT/deps/den" -type l -delete || return 1
  # What upstream's scripts/version-patcher.sh writes before a build (it needs git and a
  # GNAT for the build machine): the commit, and whether the tree had changes.
  sed -i -e 's/\(Commit  : constant String := \)"unknown"/\1"'$_ALR_COMMIT'"/' \
         -e 's/\(Changes : constant String := \)"unknown"/\1"QNX patches"/' "$SRCROOT/src/alire/alire-meta.ads" \
    && grep -q "\"$_ALR_COMMIT\"" "$SRCROOT/src/alire/alire-meta.ads" \
    && grep -q '"QNX patches"' "$SRCROOT/src/alire/alire-meta.ads"
}
```

```bash
do_configure() { rm -rf "$B" && cp -a "$S" "$B"; }
```

```bash
do_build() {
  ada_env || return 1; cd "$B" || return 1
  # every project alr needs is in this tree (alr_env.gpr names the directories); nothing
  # of the same name in staging (gnatcoll) may be taken instead
  unset GPR_PROJECT_PATH GPR_PROJECT_PATH_FILE
  # ALIRE_OS=qnx: patch 0001. Release mode as upstream's releases; its style checks are for
  # development (they make every warning an error). BUILD=PROD: the same for GNATCOLL.
  # GNATCOLL_MMAP=no: GNATCOLL.Mmap passes the Linux numbers of PROT_READ/PROT_WRITE to
  #   mmap and calls madvise, which QNX names posix_madvise; without mmap it reads files.
  # -gnatwn: some dependencies ask for warnings as errors in their own switches (den); a
  #   compiler of another version than theirs must not stop on a new warning.
  # -static-libgcc and no run path (-R): alr needs nothing but QNX's own libraries.
  # stack-size: the solver recurses deeply, and a QNX program gets a small main stack
  #   unless the link asks for more (8 MiB, the default on Linux). With that request the
  #   linker writes a stack header, which for x86_64 would say "executable" unless told
  #   otherwise; nothing needs that (GNAT passes nested subprograms by descriptor).
  env -u CFLAGS -u CPPFLAGS -u LDFLAGS -u ADAFLAGS \
    gprbuild -p -R -j"$(nproc)" --target="$QNX_TRIPLE" -Palr_env.gpr \
      -XALIRE_OS=qnx -XALIRE_BUILD_MODE=release -XALIRE_STYLE_CHECK_MODE=disabled \
      -XBUILD=PROD -XGNATCOLL_MMAP=no \
      -cargs $QNX_PREFIX_MAP_FLAGS -cargs:Ada -gnatwn \
      -largs -static-libgcc -Wl,-z,stack-size=8388608 -Wl,-z,noexecstack
}
```

```bash
do_install() {
  ada_env nogpr || return 1
  local D="$STAGE$PREFIX" T="$STAGE$PREFIX/share/alire/toolchain-index" F="$S/testsuite/fixtures/system_toolchain_ubuntu" d f
  install -Dm755 "$B/bin/alr" "$D/bin/alr" || return 1
  # no debug sections, as every other package
  "$QNX_TRIPLE-strip" "$D/bin/alr" || return 1
  # no path of the build machine in the program
  if grep -qF -e "$WS" -e "$ADA_CROSS" "$D/bin/alr"; then echo "!! build paths in bin/alr"; return 1; fi
  # upstream's bash completion, to be sourced by who wants it: it runs alr and changes a
  # setting for a moment, which is not for a file that bash loads by itself
  install -Dm644 "$S/scripts/alr-completion.bash" "$D/share/alire/alr-completion.bash" || return 1
  # The index for use without the community index (see above): upstream's own copies of
  # the two definitions (its test suite keeps them), under the index version of this alr.
  install -Dm644 "$F/gn/gnat_external/gnat_external-external.toml" "$T/gn/gnat_external/gnat_external-external.toml" \
    && install -Dm644 "$F/gp/gprbuild/gprbuild-external.toml" "$T/gp/gprbuild/gprbuild-external.toml" || return 1
  f=$(sed -n 's/^ *Community_Branch : constant String := "stable-\([0-9.]*\)";.*/\1/p' "$S/src/alire/alire-index.ads")
  [ -n "$f" ] || { echo "!! no index version in alire-index.ads"; return 1; }
  echo "version = \"$f\"" > "$T/index.toml"
  install -Dm644 "$S/LICENSE.txt" "$D/share/doc/alire/LICENSE.txt" || return 1
  # the licenses of the libraries linked into alr
  for d in "$S"/deps/*/; do
    for f in "$d"LICENSE "$d"COPYING3 "$d"COPYING.RUNTIME; do
      [ -f "$f" ] && { install -Dm644 "$f" "$D/share/doc/alire/deps/$(basename "$d")/$(basename "$f")" || return 1; }
    done
  done
  return 0
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- alire: alr, the command-line tool of Alire, the source package manager for Ada and SPARK (crates from the community index or from private indexes, dependency solving, builds with GPRbuild), running on QNX. alr itself has no compiler: on the target it drives the gnat and gprbuild components as "external" tools, the way it does on FreeBSD and OpenBSD (the compilers that the community index offers for download are Linux, macOS and Windows programs). - gprbuild is in /usr/local/bin. GNAT lives in /usr/local/gnat/bin, which is not in the default PATH; when the PATH has no gnat, alr puts that directory in front of the PATH of its own process and of the builds it starts (patch 0001), so nothing has to be set up. As for GNAT itself, QNX's headers and link libraries must be in /usr/local/qnx-sysroot (scripts/target-sysroot, see the gnat component). - The index says how to detect them (crates gnat_external and gprbuild). With network access alr fetches the community index with git on first use, and "alr toolchain --select" then offers gnat_external and gprbuild as found. - Without network access: alr settings --global --set index.auto_community false alr index --add /usr/local/share/alire/toolchain-index --name toolchain adds a small index with just these two definitions (the ones of the community index); private indexes with crates can be added next to it the same way. The operating system of manifests (case(os)) and of crate configurations (Alire_Host_OS) is "qnx"; host-arch is x86_64 or aarch64. Programs alr runs by name: gprbuild and gnat (builds), git (indexes, crates kept in git), curl (crates published as archives), tar and unzip (unpacking them; GNU tar finds the compression by itself), uname. License: GPL-3.0-only. LICENSE.txt is the text of version 3; no source file has a license header and the manifest (alire.toml) names no license, so nothing says "or any later version". The libraries linked into alr (the 23 repositories under deps/, pinned by the release) are LGPL-3.0, MIT, MIT or Apache-2.0 with the LLVM exception, GPL-3.0-or-later with the GCC Runtime Library Exception (GNATCOLL, part of CLIC), GPL-2.0-or-later with a linking exception (XML EZ Out), BSD-3-Clause (ada-toml) and WTFPL (si_units); their license files are installed in share/doc/alire/deps. Three of them carry a license file that is not the license their manifest names: diskflags (file: AGPL-3.0, manifest: MIT), semantic_versioning (file: GPL-3.0, manifest: LGPL-3.0-only), cstrings (file: LGPL-3.0, manifest: MIT or Apache-2.0 with the LLVM exception). All of these can be combined into a GPL-3.0 program. den, lml, umwi, xmlezout and yeison have no license file; the license is in their manifest or source headers. Built with upstream's project file for a build without alr (alr_env.gpr), in release mode, by the GPRbuild of the build machine and the GNAT cross compiler (ada-env.sh of the gprbuild component).
- run by name, never linked
- gprbuild writes its object directories into the source tree: build in a copy

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH alire`.

### 5. What it installs

25 files under `/usr/local`, 1 programs.

```
/usr/local/bin/alr
```

The complete list is `stage/<arch>/.manifest/alire` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa alire
ls dists/8.0/*/ | grep '^alire-'
```

This writes `alire-<ver>-r0.tar.gz` (run time) and `alire-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add alire
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/alire-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/alire-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_alire`](../../tests/src/) links alire the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-alire`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-alire
/usr/local/bin/qnx-port-tests/test_alire
```

```
== alire ==
  ok   ...
PASS alire
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_alire` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_alire`](../../tests/src/) -- a program linked against alire the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - alr --version: …
   - settings --set index.auto_community false
   - toolchain --disable-assistant
   - settings --get gives the value back
   - settings --list: the values set, as key=value
   - settings --unset: the key is gone
   - a text for an integer setting is refused
   - settings --builtins-doc lists the built-in settings
   - ALIRE_SETTINGS_DIR is where the settings are
   - version: alr 2.1.1
   - version: the commit of the release
   - version: os is QNX
   - version: host-arch is …
   - version: no distribution
   - version: 64 bits
   - version: the settings folder
   - the toolchain index is installed
   - index --add: the toolchain index
   - index --add: a local index
   - index --list: both indexes
   - a missing index directory is refused
   - search --crates finds the crate of the local index
   - show: qgreet=1.2.0
   - show of an unknown crate fails
   - get: the crate is copied from its directory origin
   - ... and 23 more

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | alire 2.1.1-r0 | ✅ PASS | 2026-12-30 | [log](../../tests/logs/8.0.6/aarch64le/alire-2.1.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | alire 2.1.1-r0 | ✅ PASS | 2026-12-30 | [log](../../tests/logs/8.0.6/x86_64/alire-2.1.1-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **2.1.1**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add alire=<version>`), sources in `ported/alire/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates alire`; port one with `scripts/port-update alire`.

<details><summary>recipe.sh</summary>

```bash
# alire: alr, the command-line tool of Alire, the source package manager for Ada and SPARK
# (crates from the community index or from private indexes, dependency solving, builds
# with GPRbuild), running on QNX.
#
# alr itself has no compiler: on the target it drives the gnat and gprbuild components as
# "external" tools, the way it does on FreeBSD and OpenBSD (the compilers that the
# community index offers for download are Linux, macOS and Windows programs).
#   - gprbuild is in /usr/local/bin. GNAT lives in /usr/local/gnat/bin, which is not in
#     the default PATH; when the PATH has no gnat, alr puts that directory in front of the
#     PATH of its own process and of the builds it starts (patch 0001), so nothing has to be
#     set up. As for GNAT itself, QNX's headers and link libraries must be in
#     /usr/local/qnx-sysroot (scripts/target-sysroot, see the gnat component).
#   - The index says how to detect them (crates gnat_external and gprbuild). With network
#     access alr fetches the community index with git on first use, and
#     "alr toolchain --select" then offers gnat_external and gprbuild as found.
#   - Without network access:
#       alr settings --global --set index.auto_community false
#       alr index --add /usr/local/share/alire/toolchain-index --name toolchain
#     adds a small index with just these two definitions (the ones of the community
#     index); private indexes with crates can be added next to it the same way.
# The operating system of manifests (case(os)) and of crate configurations
# (Alire_Host_OS) is "qnx"; host-arch is x86_64 or aarch64.
#
# Programs alr runs by name: gprbuild and gnat (builds), git (indexes, crates kept in git),
# curl (crates published as archives), tar and unzip (unpacking them; GNU tar finds the
# compression by itself), uname.
#
# License: GPL-3.0-only. LICENSE.txt is the text of version 3; no source file has a
# license header and the manifest (alire.toml) names no license, so nothing says
# "or any later version".
# The libraries linked into alr (the 23 repositories
# under deps/, pinned by the release) are LGPL-3.0, MIT, MIT or Apache-2.0 with the LLVM
# exception, GPL-3.0-or-later with the GCC Runtime Library Exception (GNATCOLL, part of
# CLIC), GPL-2.0-or-later with a linking exception (XML EZ Out), BSD-3-Clause (ada-toml)
# and WTFPL (si_units); their license files are installed in share/doc/alire/deps.
# Three of them carry a license file that is not the license their manifest names:
# diskflags (file: AGPL-3.0, manifest: MIT), semantic_versioning (file: GPL-3.0, manifest:
# LGPL-3.0-only), cstrings (file: LGPL-3.0, manifest: MIT or Apache-2.0 with the LLVM
# exception). All of these can be combined into a GPL-3.0 program. den, lml, umwi, xmlezout
# and yeison have no license file; the license is in their manifest or source headers.
#
# Built with upstream's project file for a build without alr (alr_env.gpr), in release
# mode, by the GPRbuild of the build machine and the GNAT cross compiler (ada-env.sh of
# the gprbuild component).
VERSION=2.1.1; GIT=https://github.com/alire-project/alire.git; REF=v2.1.1
BUILDSYS=custom
DEPS="gnat-runtime gprbuild"
# run by name, never linked
RUNTIME_DEPS="gnat gprbuild git curl tar unzip"
. "$WS/ports/gprbuild/files/ada-env.sh"
_ALR_COMMIT=fa9a1a9971d159f8cb2b8007dbb73e9e029fc109   # v2.1.1

do_patch() {
  # the tag must still be the commit that "alr version" will report
  if [ -e "$SRCROOT/.git" ]; then
    [ "$(git -C "$SRCROOT" rev-parse HEAD)" = "$_ALR_COMMIT" ] || { echo "!! $REF is not $_ALR_COMMIT"; return 1; }
  fi
  # den's own test material has symbolic links that point to themselves and to parent
  # directories; nothing of it is built, and tools that follow links never come back
  find "$SRCROOT/deps/den" -type l -delete || return 1
  # What upstream's scripts/version-patcher.sh writes before a build (it needs git and a
  # GNAT for the build machine): the commit, and whether the tree had changes.
  sed -i -e 's/\(Commit  : constant String := \)"unknown"/\1"'$_ALR_COMMIT'"/' \
         -e 's/\(Changes : constant String := \)"unknown"/\1"QNX patches"/' "$SRCROOT/src/alire/alire-meta.ads" \
    && grep -q "\"$_ALR_COMMIT\"" "$SRCROOT/src/alire/alire-meta.ads" \
    && grep -q '"QNX patches"' "$SRCROOT/src/alire/alire-meta.ads"
}
# gprbuild writes its object directories into the source tree: build in a copy
do_configure() { rm -rf "$B" && cp -a "$S" "$B"; }
do_build() {
  ada_env || return 1; cd "$B" || return 1
  # every project alr needs is in this tree (alr_env.gpr names the directories); nothing
  # of the same name in staging (gnatcoll) may be taken instead
  unset GPR_PROJECT_PATH GPR_PROJECT_PATH_FILE
  # ALIRE_OS=qnx: patch 0001. Release mode as upstream's releases; its style checks are for
  # development (they make every warning an error). BUILD=PROD: the same for GNATCOLL.
  # GNATCOLL_MMAP=no: GNATCOLL.Mmap passes the Linux numbers of PROT_READ/PROT_WRITE to
  #   mmap and calls madvise, which QNX names posix_madvise; without mmap it reads files.
  # -gnatwn: some dependencies ask for warnings as errors in their own switches (den); a
  #   compiler of another version than theirs must not stop on a new warning.
  # -static-libgcc and no run path (-R): alr needs nothing but QNX's own libraries.
  # stack-size: the solver recurses deeply, and a QNX program gets a small main stack
  #   unless the link asks for more (8 MiB, the default on Linux). With that request the
  #   linker writes a stack header, which for x86_64 would say "executable" unless told
  #   otherwise; nothing needs that (GNAT passes nested subprograms by descriptor).
  env -u CFLAGS -u CPPFLAGS -u LDFLAGS -u ADAFLAGS \
    gprbuild -p -R -j"$(nproc)" --target="$QNX_TRIPLE" -Palr_env.gpr \
      -XALIRE_OS=qnx -XALIRE_BUILD_MODE=release -XALIRE_STYLE_CHECK_MODE=disabled \
      -XBUILD=PROD -XGNATCOLL_MMAP=no \
      -cargs $QNX_PREFIX_MAP_FLAGS -cargs:Ada -gnatwn \
      -largs -static-libgcc -Wl,-z,stack-size=8388608 -Wl,-z,noexecstack
}
do_install() {
  ada_env nogpr || return 1
  local D="$STAGE$PREFIX" T="$STAGE$PREFIX/share/alire/toolchain-index" F="$S/testsuite/fixtures/system_toolchain_ubuntu" d f
  install -Dm755 "$B/bin/alr" "$D/bin/alr" || return 1
  # no debug sections, as every other package
  "$QNX_TRIPLE-strip" "$D/bin/alr" || return 1
  # no path of the build machine in the program
  if grep -qF -e "$WS" -e "$ADA_CROSS" "$D/bin/alr"; then echo "!! build paths in bin/alr"; return 1; fi
  # upstream's bash completion, to be sourced by who wants it: it runs alr and changes a
  # setting for a moment, which is not for a file that bash loads by itself
  install -Dm644 "$S/scripts/alr-completion.bash" "$D/share/alire/alr-completion.bash" || return 1
  # The index for use without the community index (see above): upstream's own copies of
  # the two definitions (its test suite keeps them), under the index version of this alr.
  install -Dm644 "$F/gn/gnat_external/gnat_external-external.toml" "$T/gn/gnat_external/gnat_external-external.toml" \
    && install -Dm644 "$F/gp/gprbuild/gprbuild-external.toml" "$T/gp/gprbuild/gprbuild-external.toml" || return 1
  f=$(sed -n 's/^ *Community_Branch : constant String := "stable-\([0-9.]*\)";.*/\1/p' "$S/src/alire/alire-index.ads")
  [ -n "$f" ] || { echo "!! no index version in alire-index.ads"; return 1; }
  echo "version = \"$f\"" > "$T/index.toml"
  install -Dm644 "$S/LICENSE.txt" "$D/share/doc/alire/LICENSE.txt" || return 1
  # the licenses of the libraries linked into alr
  for d in "$S"/deps/*/; do
    for f in "$d"LICENSE "$d"COPYING3 "$d"COPYING.RUNTIME; do
      [ -f "$f" ] && { install -Dm644 "$f" "$D/share/doc/alire/deps/$(basename "$d")/$(basename "$f")" || return 1; }
    done
  done
  return 0
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
