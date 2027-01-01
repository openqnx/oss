# xfce4-dev-tools 4.21.4

> Xfce build tools: XDT autoconf macros, xdt-autogen, xdt-csource

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://archive.xfce.org/src/xfce/xfce4-dev-tools/4.21/xfce4-dev-tools-4.21.4.tar.xz |
| SHA-256 | `1c203e28dc1e48f9a9e299a221a23d9fa9f345a8da2541d2f380934b905b4fee` |
| Build system | Meson |
| QNX patches | 1 |
| Build dependencies | [`glib`](../glib/) |
| Run-time dependencies | [`glib`](../glib/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_xfce4_dev_tools`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `xfce4-dev-tools` (programs, shared libraries, run-time data) and `xfce4-dev-tools-dev` (headers, pkg-config/CMake files, static libraries; needs `xfce4-dev-tools`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`xfce4-dev-tools`](https://openqnx.github.io/oss/package/x86_64/xfce4-dev-tools.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/xfce4-dev-tools.html)) · [`xfce4-dev-tools-dev`](https://openqnx.github.io/oss/package/x86_64/xfce4-dev-tools-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/xfce4-dev-tools-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add xfce4-dev-tools` (dependencies come along); one version: `apk add xfce4-dev-tools=<version>` | `apk del xfce4-dev-tools` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install xfce4-dev-tools` (dependencies first) | `oss-get remove xfce4-dev-tools` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`xfce4-dev-tools-dev` the same way, by its own name (`apk add xfce4-dev-tools-dev`, `oss-get install xfce4-dev-tools-dev`, by hand with its own file and list `xfce4-dev-tools-dev.list`); remove it before `xfce4-dev-tools`, which it needs.

```sh
# on the QNX target, as root
apk add xfce4-dev-tools xfce4-dev-tools-dev
apk add qnx-test-xfce4-dev-tools && /usr/local/bin/qnx-port-tests/test_xfce4_dev_tools    # its on-target test, from tests-8.0.6-<arch>-s-z
apk del xfce4-dev-tools xfce4-dev-tools-dev qnx-test-xfce4-dev-tools
```

By hand (B-2), from the release `packages-8.0.6-<arch>-s-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-s-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/xfce4-dev-tools.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/xfce4-dev-tools.list
rm var/lib/manual/xfce4-dev-tools.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild xfce4-dev-tools` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (9 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild glib
```

<details><summary>Full build chain (9)</summary>

[`bzip2`](../bzip2/) [`gettext`](../gettext/) [`glib`](../glib/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libunistring`](../libunistring/) [`ncurses`](../ncurses/) [`pcre2`](../pcre2/) [`zlib`](../zlib/)
</details>

### 2. Get the upstream source

```bash
URL=https://archive.xfce.org/src/xfce/xfce4-dev-tools/4.21/xfce4-dev-tools-4.21.4.tar.xz
mkdir -p dist src/xfce4-dev-tools
curl -fL -o dist/$(basename $URL) $URL
echo "1c203e28dc1e48f9a9e299a221a23d9fa9f345a8da2541d2f380934b905b4fee  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/xfce4-dev-tools --strip-components=1
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/xfce4-dev-tools < ports/xfce4-dev-tools/patches/0001-meson-cross-build-for-qnx.patch
```

**[`0001-meson-cross-build-for-qnx.patch`](patches/0001-meson-cross-build-for-qnx.patch)** — meson: cross build for QNX (GNU tool names, tests, xfce-do-release paths)

> 4.21.3 replaced the autotools build with Meson. Three parts of it assume the
> program is built for the machine it is built on:
>
> - sed and make are looked for as "sed"/"make" only when host_machine is
>   Linux, otherwise as "gsed"/"gmake" (BSD build hosts). Both are run on the
>   build machine (the cppcheck config is made with sed at configure time), so
>   the build machine's system is what matters; with host_machine "qnx" the
>   configure step stopped on a missing gsed.
> - tests/ makes its data by running the freshly built xdt-csource, a QNX
>   program the build machine cannot run. The autotools recipe skipped tests/
>   for the same reason; it is now built only when Meson can run host binaries.
> - xfce-do-release gets the full paths of sed, make and meson on the build
>   machine, which do not exist on the target (and would carry build paths into
>   the package). In a cross build it gets the bare command names, which is
>   what the autotools build installed (SED=${SED:-sed} ...).

Touches: `helpers/meson.build`, `meson.build` · Upstream status: Pending

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/xfce4-dev-tools; B=build/$QNX_ARCH/xfce4-dev-tools; mkdir -p $B
```

```bash
do_install() {
  DESTDIR="$STAGE" ninja -C "$B" install
  sed -i "1s|^#!/bin/bash|#!$PREFIX/bin/bash|" "$STAGE$PREFIX/bin/xdt-check-abi" "$STAGE$PREFIX/bin/xfce-build"
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- xfce4-dev-tools: what Xfce modules bootstrap and build with -- the XDT_* autoconf macros (XDT_CHECK_PACKAGE, XDT_FEATURE_DEBUG, XDT_I18N, ...), xdt-autogen (the autogen.sh of every Xfce module), xdt-csource (data to C arrays, GLib), xdt-gen-visibility and xdt-check-abi (Python). Version as in QNX's own package list.
- 4.21.3 is released as .tar.xz (4.21.2 and before: .tar.bz2).
- glib: xdt-csource.
- xdt-autogen requires make and runs autoreconf/aclocal/automake (and intltoolize, glib-gettextize or gtkdocize when a project uses them); xdt-gen-visibility and xdt-check-abi are Python scripts.
- 4.21.3 dropped the autotools build for Meson. The XDT_* macros and xdt-autogen are still installed for the modules that use autotools. patches/0001: the Meson build assumed a native build (GNU tool names by the target's system, tests that run xdt-csource, build-machine paths written into xfce-do-release). The man page xdt-csource.1 is now made with xsltproc and the DocBook stylesheets (docbook-xsl, in the build image) instead of being shipped in the tarball.
- xdt-check-abi and xfce-build start with #!/bin/bash (the others with #!/usr/bin/env bash / python3 or #!/bin/sh): a QNX target's bash is the bash port's.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH xfce4-dev-tools`.

### 5. What it installs

15 files under `/usr/local`, 9 programs.

```
/usr/local/bin/xdt-autogen
/usr/local/bin/xdt-check-abi
/usr/local/bin/xdt-csource
/usr/local/bin/xdt-gen-visibility
/usr/local/bin/xfce-build
/usr/local/bin/xfce-do-release
/usr/local/bin/xfce-get-release-notes
/usr/local/bin/xfce-get-translations
/usr/local/bin/xfce-update-news
```

The complete list is `stage/<arch>/.manifest/xfce4-dev-tools` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa xfce4-dev-tools
ls dists/8.0/*/ | grep '^xfce4-dev-tools-'
```

This writes `xfce4-dev-tools-<ver>-r0.tar.gz` (run time) and `xfce4-dev-tools-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add xfce4-dev-tools
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/xfce4-dev-tools-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/xfce4-dev-tools-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_xfce4_dev_tools`](../../tests/src/) links xfce4-dev-tools the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-xfce4-dev-tools`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-s-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-xfce4-dev-tools
/usr/local/bin/qnx-port-tests/test_xfce4_dev_tools
```

```
== xfce4-dev-tools ==
  ok   ...
PASS xfce4-dev-tools
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_xfce4_dev_tools` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_xfce4_dev_tools`](../../tests/src/) -- a program linked against xfce4-dev-tools the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - xdt-csource --static: the array, escaped quotes/tab/newline, qnx_data_length = 17u
   - aclocal copied XDT_* macros from share/aclocal/xdt-*.m4
   - autoconf: XDT_VERSION_INIT and XDT_CHECK_PACKAGE expanded
   - XDT_CHECK_PACKAGE: glib-2.0 … found by pkgconf
   - XDT_VERSION_INIT: version 4.21.7, minor 21 (m4 esyscmd through the target's sh)
   - a missing package: configure stops naming no-such-package-qnx (exit …)
   - xdt-autogen: configure and Makefile.in generated

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | xfce4-dev-tools 4.21.0-r1 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/aarch64le/xfce4-dev-tools-4.21.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | xfce4-dev-tools 4.21.0-r0 | ✅ PASS | 2026-11-22 | [log](../../tests/logs/8.0.6/aarch64le/xfce4-dev-tools-4.21.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | xfce4-dev-tools 4.21.2-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/xfce4-dev-tools-4.21.2-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | xfce4-dev-tools 4.21.2-r1 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/xfce4-dev-tools-4.21.2-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | xfce4-dev-tools 4.21.2-r2 | ❌ FAIL | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/xfce4-dev-tools-4.21.2-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | xfce4-dev-tools 4.21.3-r0 | ✅ PASS | 2026-12-13 | [log](../../tests/logs/8.0.6/aarch64le/xfce4-dev-tools-4.21.3-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | xfce4-dev-tools 4.21.4-r0 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/xfce4-dev-tools-4.21.4-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | xfce4-dev-tools 4.21.4-r1 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/xfce4-dev-tools-4.21.4-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | xfce4-dev-tools 4.21.0-r1 | ✅ PASS | 2026-11-04 | [log](../../tests/logs/x86_64/xfce4-dev-tools-4.21.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | xfce4-dev-tools 4.21.0-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/x86_64/xfce4-dev-tools-4.21.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | xfce4-dev-tools 4.21.2-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/x86_64/xfce4-dev-tools-4.21.2-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | xfce4-dev-tools 4.21.2-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/xfce4-dev-tools-4.21.2-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | xfce4-dev-tools 4.21.2-r2 | ❌ FAIL | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/xfce4-dev-tools-4.21.2-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | xfce4-dev-tools 4.21.3-r0 | ✅ PASS | 2026-12-13 | [log](../../tests/logs/8.0.6/x86_64/xfce4-dev-tools-4.21.3-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | xfce4-dev-tools 4.21.4-r0 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/x86_64/xfce4-dev-tools-4.21.4-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | xfce4-dev-tools 4.21.4-r1 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/xfce4-dev-tools-4.21.4-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **4.21.4**. Kept from earlier: `4.21.0` ([recipe and patches](versions/4.21.0/)), `4.21.2` ([recipe and patches](versions/4.21.2/)), `4.21.3` ([recipe and patches](versions/4.21.3/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add xfce4-dev-tools=<version>`), sources in `ported/xfce4-dev-tools/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates xfce4-dev-tools`; port one with `scripts/port-update xfce4-dev-tools`.

<details><summary>recipe.sh</summary>

```bash
# xfce4-dev-tools: what Xfce modules bootstrap and build with -- the XDT_*
# autoconf macros (XDT_CHECK_PACKAGE, XDT_FEATURE_DEBUG, XDT_I18N, ...),
# xdt-autogen (the autogen.sh of every Xfce module), xdt-csource (data to
# C arrays, GLib), xdt-gen-visibility and xdt-check-abi (Python). Version
# as in QNX's own package list.
VERSION=4.21.4
# 4.21.3 is released as .tar.xz (4.21.2 and before: .tar.bz2).
TARBALL=https://archive.xfce.org/src/xfce/xfce4-dev-tools/4.21/xfce4-dev-tools-4.21.4.tar.xz
SHA256=1c203e28dc1e48f9a9e299a221a23d9fa9f345a8da2541d2f380934b905b4fee
# glib: xdt-csource.
DEPS="glib"
# xdt-autogen requires make and runs autoreconf/aclocal/automake (and
# intltoolize, glib-gettextize or gtkdocize when a project uses them);
# xdt-gen-visibility and xdt-check-abi are Python scripts.
RUNTIME_DEPS="autoconf automake make python3"
# 4.21.3 dropped the autotools build for Meson. The XDT_* macros and
# xdt-autogen are still installed for the modules that use autotools.
# patches/0001: the Meson build assumed a native build (GNU tool names by the
# target's system, tests that run xdt-csource, build-machine paths written
# into xfce-do-release). The man page xdt-csource.1 is now made with xsltproc
# and the DocBook stylesheets (docbook-xsl, in the build image) instead of
# being shipped in the tarball.
BUILDSYS=meson
# xdt-check-abi and xfce-build start with #!/bin/bash (the others with
# #!/usr/bin/env bash / python3 or #!/bin/sh): a QNX target's bash is the
# bash port's.
do_install() {
  DESTDIR="$STAGE" ninja -C "$B" install
  sed -i "1s|^#!/bin/bash|#!$PREFIX/bin/bash|" "$STAGE$PREFIX/bin/xdt-check-abi" "$STAGE$PREFIX/bin/xfce-build"
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
