# font-noto-emoji 2.051

> Noto Color Emoji font

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://github.com/googlefonts/noto-emoji/archive/refs/tags/v2.051.tar.gz |
| SHA-256 | `04f3d1e5605edebebac00a7a0becb390a4a3ead015066905b27935b30c18e745` |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_font_noto_emoji`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `font-noto-emoji`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`font-noto-emoji`](https://openqnx.github.io/oss/package/x86_64/font-noto-emoji.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/font-noto-emoji.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add font-noto-emoji` (dependencies come along); one version: `apk add font-noto-emoji=<version>` | `apk del font-noto-emoji` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install font-noto-emoji` (dependencies first) | `oss-get remove font-noto-emoji` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-font-noto-emoji && /usr/local/bin/qnx-port-tests/test_font_noto_emoji    # its on-target test, from tests-8.0.6-<arch>
apk del font-noto-emoji qnx-test-font-noto-emoji
```

By hand (B-2), from the release `packages-8.0.6-<arch>`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/font-noto-emoji.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/font-noto-emoji.list
rm var/lib/manual/font-noto-emoji.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild font-noto-emoji` performs exactly the same steps (2–5) in one command.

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
URL=https://github.com/googlefonts/noto-emoji/archive/refs/tags/v2.051.tar.gz
mkdir -p dist src/font-noto-emoji
curl -fL -o dist/$(basename $URL) $URL
echo "04f3d1e5605edebebac00a7a0becb390a4a3ead015066905b27935b30c18e745  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/font-noto-emoji --strip-components=1
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/font-noto-emoji; B=build/$QNX_ARCH/font-noto-emoji; mkdir -p $B
```

```bash
do_build() { :; }
```

```bash
do_install() { qnx_fonts_install font-noto-emoji; }
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- Noto Color Emoji. Font files only. Version as in the QNX Everywhere 8.0.4r1 image.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH font-noto-emoji`.

### 5. What it installs

1 files under `/usr/local`.

The complete list is `stage/<arch>/.manifest/font-noto-emoji` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa font-noto-emoji
ls dists/8.0/*/ | grep '^font-noto-emoji-'
```

This writes `font-noto-emoji-<ver>-r0.tar.gz` (run time), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add font-noto-emoji
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/font-noto-emoji-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/font-noto-emoji-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_font_noto_emoji`](../../tests/src/) links font-noto-emoji the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-font-noto-emoji`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-font-noto-emoji
/usr/local/bin/qnx-port-tests/test_font_noto_emoji
```

```
== font-noto-emoji ==
  ok   ...
PASS font-noto-emoji
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_font_noto_emoji` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_font_noto_emoji`](../../tests/src/) -- a program linked against font-noto-emoji the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`.

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | font-noto-emoji 2.048-r0 | ✅ PASS | 2026-10-31 | [log](../../tests/logs/aarch64le/font-noto-emoji-2.048-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | font-noto-emoji 2.048-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/font-noto-emoji-2.048-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | font-noto-emoji 2.048-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/aarch64le/font-noto-emoji-2.048-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | font-noto-emoji 2.051-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/aarch64le/font-noto-emoji-2.051-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | font-noto-emoji 2.051-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/aarch64le/font-noto-emoji-2.051-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | font-noto-emoji 2.051-r2 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/font-noto-emoji-2.051-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | font-noto-emoji 2.048-r0 | ✅ PASS | 2026-10-31 | [log](../../tests/logs/x86_64/font-noto-emoji-2.048-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | font-noto-emoji 2.048-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/font-noto-emoji-2.048-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | font-noto-emoji 2.048-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/x86_64/font-noto-emoji-2.048-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | font-noto-emoji 2.051-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/font-noto-emoji-2.051-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | font-noto-emoji 2.051-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/font-noto-emoji-2.051-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | font-noto-emoji 2.051-r2 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/font-noto-emoji-2.051-r2.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **2.051**. Kept from earlier: `2.048` ([recipe and patches](versions/2.048/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add font-noto-emoji=<version>`), sources in `ported/font-noto-emoji/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates font-noto-emoji`; port one with `scripts/port-update font-noto-emoji`.

<details><summary>recipe.sh</summary>

```bash
# Noto Color Emoji. Font files only. Version as in the QNX Everywhere 8.0.4r1 image.
VERSION=2.051
TARBALL=https://github.com/googlefonts/noto-emoji/archive/refs/tags/v2.051.tar.gz
SHA256=04f3d1e5605edebebac00a7a0becb390a4a3ead015066905b27935b30c18e745
FETCH_NAME=noto-emoji-$VERSION.tar.gz
FONT_FILTER='*/fonts/NotoColorEmoji.ttf'
BUILDSYS=custom
source "$WS/scripts/lib/fonts.sh"
do_fetch() { qnx_data_fetch; }
do_build() { :; }
do_install() { qnx_fonts_install font-noto-emoji; }
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
