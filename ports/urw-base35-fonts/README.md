# urw-base35-fonts 20200910

> URW++ base 35 PostScript standard fonts (OpenType) with fontconfig aliases

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://github.com/ArtifexSoftware/urw-base35-fonts/archive/refs/tags/20200910.tar.gz |
| SHA-256 | `e0d9b7f11885fdfdc4987f06b2aa0565ad2a4af52b22e5ebf79e1a98abd0ae2f` |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_urw_base35_fonts`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `urw-base35-fonts`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`urw-base35-fonts`](https://openqnx.github.io/oss/package/x86_64/urw-base35-fonts.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/urw-base35-fonts.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add urw-base35-fonts` (dependencies come along); one version: `apk add urw-base35-fonts=<version>` | `apk del urw-base35-fonts` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install urw-base35-fonts` (dependencies first) | `oss-get remove urw-base35-fonts` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-urw-base35-fonts && /usr/local/bin/qnx-port-tests/test_urw_base35_fonts    # its on-target test, from tests-8.0.6-<arch>-s-z
apk del urw-base35-fonts qnx-test-urw-base35-fonts
```

By hand (B-2), from the release `packages-8.0.6-<arch>-s-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-s-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/urw-base35-fonts.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/urw-base35-fonts.list
rm var/lib/manual/urw-base35-fonts.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild urw-base35-fonts` performs exactly the same steps (2–5) in one command.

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

```bash
URL=https://github.com/ArtifexSoftware/urw-base35-fonts/archive/refs/tags/20200910.tar.gz
mkdir -p dist src/urw-base35-fonts
curl -fL -o dist/$(basename $URL) $URL
echo "e0d9b7f11885fdfdc4987f06b2aa0565ad2a4af52b22e5ebf79e1a98abd0ae2f  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/urw-base35-fonts --strip-components=1
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/urw-base35-fonts; B=build/$QNX_ARCH/urw-base35-fonts; mkdir -p $B
```

```bash
do_build() { :; }
```

```bash
do_install() {
  FONT_FILTER='*/fonts/*.otf' qnx_fonts_install urw-base35 || return 1
  local a="$STAGE$PREFIX/share/fontconfig/conf.avail" d="$STAGE$PREFIX/etc/fonts/conf.d" f
  mkdir -p "$a" "$d"
  for f in "$S"/urw-base35-fonts-*/fontconfig/*.conf; do
    install -m644 "$f" "$a/61-$(basename "$f")"
    ln -sf "../../../share/fontconfig/conf.avail/61-$(basename "$f")" "$d/61-$(basename "$f")"
  done
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- URW++ base 35 fonts: the 35 standard PostScript fonts (metric-compatible with Times, Helvetica, Helvetica Narrow, Courier, Palatino, New Century Schoolbook, Bookman, Avant Garde, Zapf Chancery, Symbol, Zapf Dingbats) as OpenType files for every program, with the fontconfig rules that map the PostScript family names (and the generic sans/serif/monospace fallbacks) onto them. Ghostscript carries its own Type 1 copies of the same fonts inside its binary; this component is for the rest of the desktop and for documents (PDF/PostScript printed or viewed through cairo/poppler) that name the standard fonts without embedding them.
- The OpenType files (the archive also has the same fonts as .t1/.afm, which only the X core font system wants) to share/fonts/urw-base35; the fontconfig rules to share/fontconfig/conf.avail, enabled through links in etc/fonts/conf.d at priority 61 as Fedora and Debian do (after the 60-latin defaults, before the 65 fonts-persian/69 unifont/80 local rules).

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH urw-base35-fonts`.

### 5. What it installs

61 files under `/usr/local`.

The complete list is `stage/<arch>/.manifest/urw-base35-fonts` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa urw-base35-fonts
ls dists/8.0/*/ | grep '^urw-base35-fonts-'
```

This writes `urw-base35-fonts-<ver>-r0.tar.gz` (run time), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add urw-base35-fonts
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/urw-base35-fonts-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/urw-base35-fonts-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_urw_base35_fonts`](../../tests/src/) links urw-base35-fonts the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-urw-base35-fonts`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-s-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-urw-base35-fonts
/usr/local/bin/qnx-port-tests/test_urw_base35_fonts
```

```
== urw-base35-fonts ==
  ok   ...
PASS urw-base35-fonts
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_urw_base35_fonts` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_urw_base35_fonts`](../../tests/src/) -- a program linked against urw-base35-fonts the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - 35 OpenType files in share/fonts/urw-base35
   - … fontconfig rules enabled (etc/fonts/conf.d/61-urw-*.conf)
   - fc-list: 35 faces from urw-base35
   - fc-query NimbusSans-Regular.otf: …
   - fc-match \
   - Helvetica:bold -> NimbusSans-Bold.otf

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | urw-base35-fonts 20200910-r0 | ✅ PASS | 2026-12-22 | [log](../../tests/logs/8.0.6/aarch64le/urw-base35-fonts-20200910-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | urw-base35-fonts 20200910-r1 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/urw-base35-fonts-20200910-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | urw-base35-fonts 20200910-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/x86_64/urw-base35-fonts-20200910-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | urw-base35-fonts 20200910-r1 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/urw-base35-fonts-20200910-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **20200910**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add urw-base35-fonts=<version>`), sources in `ported/urw-base35-fonts/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates urw-base35-fonts`; port one with `scripts/port-update urw-base35-fonts`.

<details><summary>recipe.sh</summary>

```bash
# URW++ base 35 fonts: the 35 standard PostScript fonts (metric-compatible
# with Times, Helvetica, Helvetica Narrow, Courier, Palatino, New Century
# Schoolbook, Bookman, Avant Garde, Zapf Chancery, Symbol, Zapf Dingbats) as
# OpenType files for every program, with the fontconfig rules that map the
# PostScript family names (and the generic sans/serif/monospace fallbacks)
# onto them. Ghostscript carries its own Type 1 copies of the same fonts
# inside its binary; this component is for the rest of the desktop and for
# documents (PDF/PostScript printed or viewed through cairo/poppler) that
# name the standard fonts without embedding them.
VERSION=20200910
TARBALL=https://github.com/ArtifexSoftware/urw-base35-fonts/archive/refs/tags/20200910.tar.gz
FETCH_NAME=urw-base35-fonts-20200910.tar.gz
SHA256=e0d9b7f11885fdfdc4987f06b2aa0565ad2a4af52b22e5ebf79e1a98abd0ae2f
BUILDSYS=custom
source "$WS/scripts/lib/fonts.sh"
do_fetch() { qnx_data_fetch; }
do_build() { :; }
# The OpenType files (the archive also has the same fonts as .t1/.afm, which
# only the X core font system wants) to share/fonts/urw-base35; the
# fontconfig rules to share/fontconfig/conf.avail, enabled through links in
# etc/fonts/conf.d at priority 61 as Fedora and Debian do (after the
# 60-latin defaults, before the 65 fonts-persian/69 unifont/80 local rules).
do_install() {
  FONT_FILTER='*/fonts/*.otf' qnx_fonts_install urw-base35 || return 1
  local a="$STAGE$PREFIX/share/fontconfig/conf.avail" d="$STAGE$PREFIX/etc/fonts/conf.d" f
  mkdir -p "$a" "$d"
  for f in "$S"/urw-base35-fonts-*/fontconfig/*.conf; do
    install -m644 "$f" "$a/61-$(basename "$f")"
    ln -sf "../../../share/fontconfig/conf.avail/61-$(basename "$f")" "$d/61-$(basename "$f")"
  done
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
