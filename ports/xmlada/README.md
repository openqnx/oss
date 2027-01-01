# xmlada 26.0.0

> XML/Ada: Unicode, SAX, DOM and XML Schema for Ada

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/AdaCore/xmlada.git (tag `v26.0.0`) |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | [`gnat-runtime`](../gnat-runtime/) [`gprbuild`](../gprbuild/) |
| Run-time dependencies | [`gnat-runtime`](../gnat-runtime/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_xmlada`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `xmlada` (programs, shared libraries, run-time data) and `xmlada-dev` (headers, pkg-config/CMake files, static libraries; needs `xmlada`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`xmlada`](https://openqnx.github.io/oss/package/x86_64/xmlada.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/xmlada.html)) · [`xmlada-dev`](https://openqnx.github.io/oss/package/x86_64/xmlada-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/xmlada-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add xmlada` (dependencies come along); one version: `apk add xmlada=<version>` | `apk del xmlada` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install xmlada` (dependencies first) | `oss-get remove xmlada` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`xmlada-dev` the same way, by its own name (`apk add xmlada-dev`, `oss-get install xmlada-dev`, by hand with its own file and list `xmlada-dev.list`); remove it before `xmlada`, which it needs.

```sh
# on the QNX target, as root
apk add xmlada xmlada-dev
apk add qnx-test-xmlada && /usr/local/bin/qnx-port-tests/test_xmlada    # its on-target test, from tests-8.0.6-<arch>-s-z
apk del xmlada xmlada-dev qnx-test-xmlada
```

By hand (B-2), from the release `packages-8.0.6-<arch>-s-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-s-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/xmlada.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/xmlada.list
rm var/lib/manual/xmlada.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild xmlada` performs exactly the same steps (2–5) in one command.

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
git clone --depth 1 -b v26.0.0 --recurse-submodules --shallow-submodules \
    https://github.com/AdaCore/xmlada.git src/xmlada
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/xmlada; B=build/$QNX_ARCH/xmlada; mkdir -p $B
```

```bash
do_configure() {
  rm -rf "$B" && cp -a "$S" "$B" || return 1
  # configure only fills in these four values (the version upstream is a placeholder)
  sed -e "s/@PACKAGE_VERSION@/$VERSION/" -e 's/@DEFAULT_LIBRARY_TYPE@/static/' \
      -e 's/@BUILD_TYPE@/Production/' -e 's/@SO_EXT@/.so/' "$S/xmlada_shared.gpr.in" > "$B/xmlada_shared.gpr"
}
```

```bash
do_build() {
  ada_env || return 1; cd "$B" || return 1
  local k p
  # one after the other: gprinstall and the shared kind need the closed library directories
  for k in $ADA_KINDS; do for p in $_PARTS; do ada_lib_build $k $p.gpr || return 1; done; done
}
```

```bash
do_install() {
  ada_env || return 1; cd "$B" || return 1
  local k p
  for k in $ADA_KINDS; do for p in $_PARTS; do
    ada_lib_install $k $p.gpr --build-var=XMLADA_BUILD --install-name=xmlada || return 1; done; done
  ada_shlibs_to_libdir && ada_check_installed || return 1
  install -Dm644 -t "$STAGE$PREFIX/share/doc/xmlada" "$S/COPYING3" "$S/COPYING.RUNTIME" "$S/README.md"
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- xmlada: XML/Ada, an XML suite for Ada (Unicode, input sources, SAX, DOM, XML Schema). Use it with GPRbuild: with "xmlada"; (or xmlada_dom, xmlada_sax ... for a part of it). Shared libraries: -XLIBRARY_TYPE=relocatable; they need gnat-runtime on the target. License: GPL-3.0-or-later with the GCC Runtime Library Exception 3.1 (all library sources): programs that link it keep their own license.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH xmlada`.

### 5. What it installs

2056 files under `/usr/local`: 10 shared-library entries, 1068 headers.

```
/usr/local/lib/libxmlada_dom.so
/usr/local/lib/libxmlada_dom.so.26.0.0
/usr/local/lib/libxmlada_input_sources.so
/usr/local/lib/libxmlada_input_sources.so.26.0.0
/usr/local/lib/libxmlada_sax.so
/usr/local/lib/libxmlada_sax.so.26.0.0
/usr/local/lib/libxmlada_schema.so
/usr/local/lib/libxmlada_schema.so.26.0.0
/usr/local/lib/libxmlada_unicode.so
/usr/local/lib/libxmlada_unicode.so.26.0.0
```

The complete list is `stage/<arch>/.manifest/xmlada` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa xmlada
ls dists/8.0/*/ | grep '^xmlada-'
```

This writes `xmlada-<ver>-r0.tar.gz` (run time) and `xmlada-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add xmlada
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/xmlada-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/xmlada-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_xmlada`](../../tests/src/) links xmlada the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-xmlada`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-s-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-xmlada
/usr/local/bin/qnx-port-tests/test_xmlada
```

```
== xmlada ==
  ok   ...
PASS xmlada
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_xmlada` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_xmlada`](../../tests/src/) -- a program linked against xmlada the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - …: … checks

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | xmlada 26.0.0-r0 | ❌ FAIL | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/xmlada-26.0.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | xmlada 26.0.0-r1 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/xmlada-26.0.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | xmlada 26.0.0-r2 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/xmlada-26.0.0-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | xmlada 26.0.0-r0 | ❌ FAIL | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/xmlada-26.0.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | xmlada 26.0.0-r1 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/xmlada-26.0.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | xmlada 26.0.0-r2 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/xmlada-26.0.0-r2.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **26.0.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add xmlada=<version>`), sources in `ported/xmlada/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates xmlada`; port one with `scripts/port-update xmlada`.

<details><summary>recipe.sh</summary>

```bash
# xmlada: XML/Ada, an XML suite for Ada (Unicode, input sources, SAX, DOM, XML Schema).
# Use it with GPRbuild: with "xmlada"; (or xmlada_dom, xmlada_sax ... for a part of it).
# Shared libraries: -XLIBRARY_TYPE=relocatable; they need gnat-runtime on the target.
#
# License: GPL-3.0-or-later with the GCC Runtime Library Exception 3.1 (all library
# sources): programs that link it keep their own license.
VERSION=26.0.0; GIT=https://github.com/AdaCore/xmlada.git; REF=v26.0.0
BUILDSYS=custom
DEPS="gnat-runtime gprbuild"
. "$WS/ports/gprbuild/files/ada-env.sh"
_PARTS="unicode/xmlada_unicode input_sources/xmlada_input sax/xmlada_sax dom/xmlada_dom schema/xmlada_schema"
do_configure() {
  rm -rf "$B" && cp -a "$S" "$B" || return 1
  # configure only fills in these four values (the version upstream is a placeholder)
  sed -e "s/@PACKAGE_VERSION@/$VERSION/" -e 's/@DEFAULT_LIBRARY_TYPE@/static/' \
      -e 's/@BUILD_TYPE@/Production/' -e 's/@SO_EXT@/.so/' "$S/xmlada_shared.gpr.in" > "$B/xmlada_shared.gpr"
}
do_build() {
  ada_env || return 1; cd "$B" || return 1
  local k p
  # one after the other: gprinstall and the shared kind need the closed library directories
  for k in $ADA_KINDS; do for p in $_PARTS; do ada_lib_build $k $p.gpr || return 1; done; done
}
do_install() {
  ada_env || return 1; cd "$B" || return 1
  local k p
  for k in $ADA_KINDS; do for p in $_PARTS; do
    ada_lib_install $k $p.gpr --build-var=XMLADA_BUILD --install-name=xmlada || return 1; done; done
  ada_shlibs_to_libdir && ada_check_installed || return 1
  install -Dm644 -t "$STAGE$PREFIX/share/doc/xmlada" "$S/COPYING3" "$S/COPYING.RUNTIME" "$S/README.md"
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
