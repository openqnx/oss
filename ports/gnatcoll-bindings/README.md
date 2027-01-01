# gnatcoll-bindings 26.0.0

> GNAT Components Collection: bindings to GMP, iconv, Python, zlib and others

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/AdaCore/gnatcoll-bindings.git (tag `v26.0.0`) |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | [`gnat-runtime`](../gnat-runtime/) [`gprbuild`](../gprbuild/) [`xmlada`](../xmlada/) [`libgpr`](../libgpr/) [`gnatcoll-core`](../gnatcoll-core/) [`gmp`](../gmp/) [`libiconv`](../libiconv/) [`python3`](../python3/) [`readline`](../readline/) [`ncurses`](../ncurses/) [`zlib`](../zlib/) [`xz`](../xz/) [`zstd`](../zstd/) |
| Run-time dependencies | [`gmp`](../gmp/) [`gnat-runtime`](../gnat-runtime/) [`gnatcoll-core`](../gnatcoll-core/) [`libiconv`](../libiconv/) [`python3`](../python3/) [`readline`](../readline/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_gnatcoll`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `gnatcoll-bindings` (programs, shared libraries, run-time data) and `gnatcoll-bindings-dev` (headers, pkg-config/CMake files, static libraries; needs `gnatcoll-bindings`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`gnatcoll-bindings`](https://openqnx.github.io/oss/package/x86_64/gnatcoll-bindings.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/gnatcoll-bindings.html)) · [`gnatcoll-bindings-dev`](https://openqnx.github.io/oss/package/x86_64/gnatcoll-bindings-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/gnatcoll-bindings-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add gnatcoll-bindings` (dependencies come along); one version: `apk add gnatcoll-bindings=<version>` | `apk del gnatcoll-bindings` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install gnatcoll-bindings` (dependencies first) | `oss-get remove gnatcoll-bindings` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`gnatcoll-bindings-dev` the same way, by its own name (`apk add gnatcoll-bindings-dev`, `oss-get install gnatcoll-bindings-dev`, by hand with its own file and list `gnatcoll-bindings-dev.list`); remove it before `gnatcoll-bindings`, which it needs.

```sh
# on the QNX target, as root
apk add gnatcoll-bindings gnatcoll-bindings-dev
apk add qnx-test-gnatcoll && /usr/local/bin/qnx-port-tests/test_gnatcoll    # its on-target test, from tests-8.0.6-<arch>-g
apk del gnatcoll-bindings gnatcoll-bindings-dev qnx-test-gnatcoll
```

By hand (B-2), from the release `packages-8.0.6-<arch>-g`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-g/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/gnatcoll-bindings.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/gnatcoll-bindings.list
rm var/lib/manual/gnatcoll-bindings.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild gnatcoll-bindings` performs exactly the same steps (2–5) in one command.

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
./scripts/qnxbuild gnat-runtime gprbuild xmlada libgpr gnatcoll-core gmp libiconv python3 readline ncurses zlib xz zstd
```

<details><summary>Full build chain (21)</summary>

[`bzip2`](../bzip2/) [`expat`](../expat/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`gmp`](../gmp/) [`gnat-runtime`](../gnat-runtime/) [`gnatcoll-core`](../gnatcoll-core/) [`gprbuild`](../gprbuild/) [`libffi`](../libffi/) [`libgpr`](../libgpr/) [`libiconv`](../libiconv/) [`libunistring`](../libunistring/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`python3`](../python3/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`xmlada`](../xmlada/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b v26.0.0 --recurse-submodules --shallow-submodules \
    https://github.com/AdaCore/gnatcoll-bindings.git src/gnatcoll-bindings
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/gnatcoll-bindings; B=build/$QNX_ARCH/gnatcoll-bindings; mkdir -p $B
```

```bash
do_patch() {
  sed -i 's/_VERSION_DEFAULT\( *\):= "[0-9.]*"/_VERSION_DEFAULT\1:= "'$VERSION'"/' "$SRCROOT/zstd/config/"*.gpr
  # GNATCOLL.ZSTD.Controlled uses GNATCOLL.OS, which is in gnatcoll_core, not in gnatcoll_minimal
  sed -i 's/^with "gnatcoll_minimal";/with "gnatcoll_core";/' "$SRCROOT/zstd/gnatcoll_zstd.gpr"
  grep -q '^with "gnatcoll_core"' "$SRCROOT/zstd/gnatcoll_zstd.gpr"
}
```

```bash
do_configure() { rm -rf "$B" && cp -a "$S" "$B" && rm -rf "$B/python" && mv "$B/python3" "$B/python"; }
```

```bash
do_build() {
  ada_env || return 1; cd "$B" || return 1
  local k p
  for k in $ADA_KINDS; do for p in $_PARTS; do
    ada_lib_build $k $p/gnatcoll_$p.gpr "${_OPTS[@]}" \
      -cargs:C "-I$STAGE_SYSROOT$PREFIX/include/python3.14" || return 1; done; done
}
```

```bash
do_install() {
  ada_env || return 1; cd "$B" || return 1
  local k p
  for k in $ADA_KINDS; do for p in $_PARTS; do
    ada_lib_install $k $p/gnatcoll_$p.gpr "${_OPTS[@]}" --install-name=gnatcoll_$p \
      --sources-subdir=include/gnatcoll_$p || return 1; done; done
  ada_shlibs_to_libdir && ada_check_installed || return 1
  install -Dm644 -t "$STAGE$PREFIX/share/doc/gnatcoll-bindings" "$S/COPYING3" "$S/COPYING.RUNTIME"
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- gnatcoll-bindings: GNATcoll packages over C libraries: GNATCOLL.GMP, Iconv, Python (3.14), Readline, Traces.Syslog, Coders.ZLib, Coders.LZMA, Coders.ZSTD. One project each: with "gnatcoll_gmp"; "gnatcoll_iconv"; "gnatcoll_python"; "gnatcoll_readline"; "gnatcoll_syslog"; "gnatcoll_zlib"; "gnatcoll_lzma"; "gnatcoll_zstd". License: the Ada sources are GPL-3.0-or-later with the GCC Runtime Library Exception 3.1 (the C part of gnatcoll_gmp: GPL-2.0-or-later header, the release's COPYING.RUNTIME). The C libraries keep their own terms: GNU Readline is GPL-3.0-or-later without an exception, so a program that links gnatcoll_readline is under the GPL; GMP and libiconv are LGPL. Not built: cpp (GNATCOLL.CPP.Strings maps libstdc++'s std::string; QNX has libc++, and the GNAT cross toolchain has no C++ compiler) and omp (GCC's libgomp, not built for QNX).
- what the setup.py of each binding passes. The Python include directory is given to the compiler only (below): the projects would write it into the installed files.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH gnatcoll-bindings`.

### 5. What it installs

220 files under `/usr/local`: 16 shared-library entries, 63 headers.

```
/usr/local/lib/libgnatcoll_gmp.so
/usr/local/lib/libgnatcoll_gmp.so.26.0.0
/usr/local/lib/libgnatcoll_iconv.so
/usr/local/lib/libgnatcoll_iconv.so.26.0.0
/usr/local/lib/libgnatcoll_lzma.so
/usr/local/lib/libgnatcoll_lzma.so.26.0.0
/usr/local/lib/libgnatcoll_python3.so
/usr/local/lib/libgnatcoll_python3.so.26.0.0
/usr/local/lib/libgnatcoll_readline.so
/usr/local/lib/libgnatcoll_readline.so.26.0.0
/usr/local/lib/libgnatcoll_syslog.so
/usr/local/lib/libgnatcoll_syslog.so.26.0.0
/usr/local/lib/libgnatcoll_zlib.so
/usr/local/lib/libgnatcoll_zlib.so.26.0.0
/usr/local/lib/libgnatcoll_zstd.so
/usr/local/lib/libgnatcoll_zstd.so.26.0.0
```

The complete list is `stage/<arch>/.manifest/gnatcoll-bindings` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa gnatcoll-bindings
ls dists/8.0/*/ | grep '^gnatcoll-bindings-'
```

This writes `gnatcoll-bindings-<ver>-r0.tar.gz` (run time) and `gnatcoll-bindings-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add gnatcoll-bindings
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/gnatcoll-bindings-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/gnatcoll-bindings-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_gnatcoll`](../../tests/src/) links gnatcoll-bindings the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-gnatcoll`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-g`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-gnatcoll
/usr/local/bin/qnx-port-tests/test_gnatcoll
```

```
== gnatcoll-bindings ==
  ok   ...
PASS gnatcoll-bindings
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_gnatcoll` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_gnatcoll`](../../tests/src/) -- a program linked against gnatcoll-bindings the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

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

This recipe builds **26.0.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add gnatcoll-bindings=<version>`), sources in `ported/gnatcoll-bindings/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates gnatcoll-bindings`; port one with `scripts/port-update gnatcoll-bindings`.

<details><summary>recipe.sh</summary>

```bash
# gnatcoll-bindings: GNATcoll packages over C libraries: GNATCOLL.GMP, Iconv, Python (3.14),
# Readline, Traces.Syslog, Coders.ZLib, Coders.LZMA, Coders.ZSTD. One project each:
# with "gnatcoll_gmp"; "gnatcoll_iconv"; "gnatcoll_python"; "gnatcoll_readline";
# "gnatcoll_syslog"; "gnatcoll_zlib"; "gnatcoll_lzma"; "gnatcoll_zstd".
#
# License: the Ada sources are GPL-3.0-or-later with the GCC Runtime Library Exception 3.1
# (the C part of gnatcoll_gmp: GPL-2.0-or-later header, the release's COPYING.RUNTIME). The C
# libraries keep their own terms: GNU Readline is GPL-3.0-or-later without an exception, so a
# program that links gnatcoll_readline is under the GPL; GMP and libiconv are LGPL.
#
# Not built: cpp (GNATCOLL.CPP.Strings maps libstdc++'s std::string; QNX has libc++, and the
# GNAT cross toolchain has no C++ compiler) and omp (GCC's libgomp, not built for QNX).
VERSION=26.0.0; GIT=https://github.com/AdaCore/gnatcoll-bindings.git; REF=v26.0.0
BUILDSYS=custom
DEPS="gnat-runtime gprbuild xmlada libgpr gnatcoll-core gmp libiconv python3 readline ncurses zlib xz zstd"
. "$WS/ports/gprbuild/files/ada-env.sh"
_PARTS="gmp iconv python readline syslog zlib lzma zstd"
do_patch() {
  sed -i 's/_VERSION_DEFAULT\( *\):= "[0-9.]*"/_VERSION_DEFAULT\1:= "'$VERSION'"/' "$SRCROOT/zstd/config/"*.gpr
  # GNATCOLL.ZSTD.Controlled uses GNATCOLL.OS, which is in gnatcoll_core, not in gnatcoll_minimal
  sed -i 's/^with "gnatcoll_minimal";/with "gnatcoll_core";/' "$SRCROOT/zstd/gnatcoll_zstd.gpr"
  grep -q '^with "gnatcoll_core"' "$SRCROOT/zstd/gnatcoll_zstd.gpr"
}
do_configure() { rm -rf "$B" && cp -a "$S" "$B" && rm -rf "$B/python" && mv "$B/python3" "$B/python"; }
# what the setup.py of each binding passes. The Python include directory is given to the
# compiler only (below): the projects would write it into the installed files.
_OPTS=( -XGNATCOLL_VERSION=$VERSION -XGNATCOLL_ICONV_OPT=-liconv
        -XGNATCOLL_PYTHON_LIBS=-lpython3.14 -XGNATCOLL_LIBPYTHON_KIND=shared )
do_build() {
  ada_env || return 1; cd "$B" || return 1
  local k p
  for k in $ADA_KINDS; do for p in $_PARTS; do
    ada_lib_build $k $p/gnatcoll_$p.gpr "${_OPTS[@]}" \
      -cargs:C "-I$STAGE_SYSROOT$PREFIX/include/python3.14" || return 1; done; done
}
do_install() {
  ada_env || return 1; cd "$B" || return 1
  local k p
  for k in $ADA_KINDS; do for p in $_PARTS; do
    ada_lib_install $k $p/gnatcoll_$p.gpr "${_OPTS[@]}" --install-name=gnatcoll_$p \
      --sources-subdir=include/gnatcoll_$p || return 1; done; done
  ada_shlibs_to_libdir && ada_check_installed || return 1
  install -Dm644 -t "$STAGE$PREFIX/share/doc/gnatcoll-bindings" "$S/COPYING3" "$S/COPYING.RUNTIME"
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
