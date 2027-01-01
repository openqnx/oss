# font-noto 2026.12.01

> Noto fonts for the scripts other than Latin, Greek, Cyrillic and CJK

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://github.com/notofonts/notofonts.github.io/archive/refs/tags/noto-monthly-release-2026.12.01.tar.gz |
| SHA-256 | `d3b489b0caf5d94c3321946c927ad116275a64a018a82809491f23a2b4c5c43f` |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_font_noto`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `font-noto`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`font-noto`](https://openqnx.github.io/oss/package/x86_64/font-noto.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/font-noto.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add font-noto` (dependencies come along); one version: `apk add font-noto=<version>` | `apk del font-noto` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install font-noto` (dependencies first) | `oss-get remove font-noto` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-font-noto && /usr/local/bin/qnx-port-tests/test_font_noto    # its on-target test, from tests-8.0.6-<arch>
apk del font-noto qnx-test-font-noto
```

By hand (B-2), from the release `packages-8.0.6-<arch>`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/font-noto.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/font-noto.list
rm var/lib/manual/font-noto.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild font-noto` performs exactly the same steps (2–5) in one command.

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
URL=https://github.com/notofonts/notofonts.github.io/archive/refs/tags/noto-monthly-release-2026.12.01.tar.gz
mkdir -p dist src/font-noto
curl -fL -o dist/$(basename $URL) $URL
echo "d3b489b0caf5d94c3321946c927ad116275a64a018a82809491f23a2b4c5c43f  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/font-noto --strip-components=1
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/font-noto; B=build/$QNX_ARCH/font-noto; mkdir -p $B
```

```bash
do_build() { :; }
```

```bash
do_install() {
  local d="$STAGE$PREFIX/share/fonts/font-noto" n; mkdir -p "$d"
  find "$S/fonts" -type f -path '*/hinted/ttf/*' \( -name '*-Regular.ttf' -o -name '*-Bold.ttf' \) \
    ! -path '*/NotoSans/*' ! -path '*/NotoSerif/*' ! -path '*/NotoSansMono/*' \
    ! -path '*/NotoSansTest/*' ! -path '*/NotoSerifTest/*' \
    -exec install -m644 {} "$d/" \;
  # a release that lost its hinted builds, or changed its layout, must not
  # produce a near-empty package
  n=$(ls "$d" | wc -l); echo "font-noto: $n font files"
  [ "$n" -ge 300 ]
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- Noto fonts for the scripts of the world other than Latin, Greek, Cyrillic and CJK: Arabic, Hebrew, Devanagari and the other Indic scripts, Thai, Lao, Khmer, Myanmar, Ethiopic, Armenian, Georgian, the historic scripts, and the symbol, math and music fonts -- 201 families from the Noto project's monthly release (the collection distributions package as "noto fonts"). Font files only. Ported by request (oss.qnx.com has font-noto). What is installed, and why not everything: the release holds each family five times over (hinted and unhinted TrueType, OpenType/CFF, variable, and the "full" builds with Latin merged in), 2.1 GB in all; the hinted static TrueType files alone are 2171 files, 459 MB. Installed here are the hinted TrueType Regular and Bold of every family (Regular alone where a family has no Bold): 312 files, 46.5 MB -- every script is covered, in the two weights user interfaces and documents ask for. The other weights and widths (Thin to Black, the Condensed series) are left out. Not installed because other components have them, with all their weights: Noto Sans, Noto Serif and Noto Sans Mono (font-noto-sans, font-noto-serif, font-noto-sans-mono); the CJK and emoji fonts are separate upstream projects (font-noto-sans-cjk, font-noto-serif-cjk, font-noto-emoji). NotoSansTest and NotoSerifTest are upstream's test fonts.
- The archive is 1.1 GB (2.1 GB unpacked): only the files that are installed, and the fonts' license, are unpacked.
- Flat into share/fonts/font-noto, as the other font components; the file names carry the family (NotoSansThai-Bold.ttf).

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH font-noto`.

### 5. What it installs

312 files under `/usr/local`.

The complete list is `stage/<arch>/.manifest/font-noto` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa font-noto
ls dists/8.0/*/ | grep '^font-noto-'
```

This writes `font-noto-<ver>-r0.tar.gz` (run time), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add font-noto
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/font-noto-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/font-noto-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_font_noto`](../../tests/src/) links font-noto the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-font-noto`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-font-noto
/usr/local/bin/qnx-port-tests/test_font_noto
```

```
== font-noto ==
  ok   ...
PASS font-noto
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_font_noto` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_font_noto`](../../tests/src/) -- a program linked against font-noto the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`.

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | font-noto 2026.12.01-r0 | ✅ PASS | 2026-12-10 | [log](../../tests/logs/8.0.6/aarch64le/font-noto-2026.12.01-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | font-noto 2026.12.01-r1 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/aarch64le/font-noto-2026.12.01-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | font-noto 2026.12.01-r2 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/font-noto-2026.12.01-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | font-noto 2026.12.01-r3 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/font-noto-2026.12.01-r3.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | font-noto 2026.12.01-r0 | ✅ PASS | 2026-12-10 | [log](../../tests/logs/8.0.6/x86_64/font-noto-2026.12.01-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | font-noto 2026.12.01-r1 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/font-noto-2026.12.01-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | font-noto 2026.12.01-r2 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/font-noto-2026.12.01-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | font-noto 2026.12.01-r3 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/font-noto-2026.12.01-r3.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **2026.12.01**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add font-noto=<version>`), sources in `ported/font-noto/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates font-noto`; port one with `scripts/port-update font-noto`.

<details><summary>recipe.sh</summary>

```bash
# Noto fonts for the scripts of the world other than Latin, Greek, Cyrillic
# and CJK: Arabic, Hebrew, Devanagari and the other Indic scripts, Thai, Lao,
# Khmer, Myanmar, Ethiopic, Armenian, Georgian, the historic scripts, and the
# symbol, math and music fonts -- 201 families from the Noto project's monthly
# release (the collection distributions package as "noto fonts"). Font files
# only. Ported by request (oss.qnx.com has font-noto).
#
# What is installed, and why not everything: the release holds each family
# five times over (hinted and unhinted TrueType, OpenType/CFF, variable, and
# the "full" builds with Latin merged in), 2.1 GB in all; the hinted static
# TrueType files alone are 2171 files, 459 MB. Installed here are the hinted
# TrueType Regular and Bold of every family (Regular alone where a family has
# no Bold): 312 files, 46.5 MB -- every script is covered, in the two weights
# user interfaces and documents ask for. The other weights and widths (Thin
# to Black, the Condensed series) are left out.
# Not installed because other components have them, with all their weights:
# Noto Sans, Noto Serif and Noto Sans Mono (font-noto-sans, font-noto-serif,
# font-noto-sans-mono); the CJK and emoji fonts are separate upstream projects
# (font-noto-sans-cjk, font-noto-serif-cjk, font-noto-emoji). NotoSansTest
# and NotoSerifTest are upstream's test fonts.
VERSION=2026.12.01
TARBALL=https://github.com/notofonts/notofonts.github.io/archive/refs/tags/noto-monthly-release-2026.12.01.tar.gz
SHA256=d3b489b0caf5d94c3321946c927ad116275a64a018a82809491f23a2b4c5c43f
FETCH_NAME=noto-monthly-release-2026.12.01.tar.gz
DEPS=""
BUILDSYS=custom
# The archive is 1.1 GB (2.1 GB unpacked): only the files that are installed,
# and the fonts' license, are unpacked.
do_fetch() {
  local a="$WS/dist/$FETCH_NAME"
  mkdir -p "$WS/dist" "$SRCROOT"
  [ -f "$a" ] || curl -fsSL --retry 3 -o "$a" "$TARBALL" || { rm -f "$a"; return 1; }
  echo "$SHA256  $a" | sha256sum -c --status || { echo "checksum mismatch: $a"; rm -f "$a"; return 1; }
  tar xzf "$a" -C "$SRCROOT" --strip-components=1 --wildcards \
    '*/fonts/LICENSE' '*/fonts/*/hinted/ttf/*-Regular.ttf' '*/fonts/*/hinted/ttf/*-Bold.ttf'
}
do_build() { :; }
# Flat into share/fonts/font-noto, as the other font components; the file
# names carry the family (NotoSansThai-Bold.ttf).
do_install() {
  local d="$STAGE$PREFIX/share/fonts/font-noto" n; mkdir -p "$d"
  find "$S/fonts" -type f -path '*/hinted/ttf/*' \( -name '*-Regular.ttf' -o -name '*-Bold.ttf' \) \
    ! -path '*/NotoSans/*' ! -path '*/NotoSerif/*' ! -path '*/NotoSansMono/*' \
    ! -path '*/NotoSansTest/*' ! -path '*/NotoSerifTest/*' \
    -exec install -m644 {} "$d/" \;
  # a release that lost its hinted builds, or changed its layout, must not
  # produce a near-empty package
  n=$(ls "$d" | wc -l); echo "font-noto: $n font files"
  [ "$n" -ge 300 ]
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
