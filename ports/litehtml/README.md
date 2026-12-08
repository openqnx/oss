# litehtml 0.10

> Fast and lightweight HTML/CSS rendering engine

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/litehtml/litehtml.git (tag `v0.10`) |
| Build system | CMake |
| QNX patches | 0 |
| Build dependencies | [`gumbo-parser`](../gumbo-parser/) |
| Run-time dependencies | [`gumbo-parser`](../gumbo-parser/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_litehtml`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `litehtml` (programs, shared libraries, run-time data) and `litehtml-dev` (headers, pkg-config/CMake files, static libraries; needs `litehtml`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`litehtml`](https://openqnx.github.io/oss/package/x86_64/litehtml.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/litehtml.html)) · [`litehtml-dev`](https://openqnx.github.io/oss/package/x86_64/litehtml-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/litehtml-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add litehtml` (dependencies come along); one version: `apk add litehtml=<version>` | `apk del litehtml` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install litehtml` (dependencies first) | `oss-get remove litehtml` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`litehtml-dev` the same way, by its own name (`apk add litehtml-dev`, `oss-get install litehtml-dev`, by hand with its own file and list `litehtml-dev.list`); remove it before `litehtml`, which it needs.

```sh
# on the QNX target, as root
apk add litehtml litehtml-dev
apk add qnx-test-litehtml && /usr/local/bin/qnx-port-tests/test_litehtml    # its on-target test, from tests-8.0.6-<arch>-l
apk del litehtml litehtml-dev qnx-test-litehtml
```

By hand (B-2), from the release `packages-8.0.6-<arch>-l`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-l/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/litehtml.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/litehtml.list
rm var/lib/manual/litehtml.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild litehtml` performs exactly the same steps (2–5) in one command.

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
./scripts/qnxbuild gumbo-parser
```

### 2. Get the upstream source

```bash
git clone --depth 1 -b v0.10 --recurse-submodules --shallow-submodules \
    https://github.com/litehtml/litehtml.git src/litehtml
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/litehtml -B build/$QNX_ARCH/litehtml -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DBUILD_SHARED_LIBS=ON \
      -DEXTERNAL_GUMBO=ON \
      -DLITEHTML_BUILD_TESTING=OFF \
      -DBUILD_TESTING=OFF
cmake --build build/$QNX_ARCH/litehtml -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/litehtml
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- litehtml: a lightweight HTML/CSS rendering engine (layout of HTML 4/5 and CSS 2.1 with parts of CSS3); the application supplies drawing and fonts through a document_container. Used by Qt Creator's help viewer, Notepad++ plugins, the Haiku/Gemini browsers ...
- The staged gumbo-parser instead of the bundled copy (one HTML5 parser on the target); a shared library; no tests (they download GoogleTest).

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH litehtml`.

### 5. What it installs

74 files under `/usr/local`: 3 shared-library entries, 68 headers.

```
/usr/local/lib/liblitehtml.so
/usr/local/lib/liblitehtml.so.0
/usr/local/lib/liblitehtml.so.0.0.0
```

The complete list is `stage/<arch>/.manifest/litehtml` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa litehtml
ls dists/8.0/*/ | grep '^litehtml-'
```

This writes `litehtml-<ver>-r0.tar.gz` (run time) and `litehtml-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add litehtml
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/litehtml-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/litehtml-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_litehtml`](../../tests/src/) links litehtml the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-litehtml`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-l`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-litehtml
/usr/local/bin/qnx-port-tests/test_litehtml
```

```
== litehtml ==
  ok   ...
PASS litehtml
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_litehtml` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_litehtml`](../../tests/src/) -- a program linked against litehtml the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - document parsed (gumbo) and styled
   - #a: 200x50 at (0,0)
   - #f floats right: x 300, below #a
   - the paragraph starts at y 50, one 20 px line
   - 'aaaa bbbb cccc dddd' in 100 px wraps to two lines (40 px)
   - table cells 60 px wide, side by side
   - select_all('li'): 3 items
   - the <title> becomes the caption
   - 'hello' drawn on the paragraph's line
   - 'world' drawn upper-cased, blue, after 'hello ' (x 48)
   - #a's red background drawn

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | litehtml 0.9-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/aarch64le/litehtml-0.9-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | litehtml 0.9-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/aarch64le/litehtml-0.9-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | litehtml 0.9-r1 | ✅ PASS | 2026-11-22 | [log](../../tests/logs/8.0.6/aarch64le/litehtml-0.9-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | litehtml 0.10-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/aarch64le/litehtml-0.10-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | litehtml 0.10-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/aarch64le/litehtml-0.10-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | litehtml 0.9-r0 | ✅ PASS | 2026-11-04 | [log](../../tests/logs/x86_64/litehtml-0.9-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | litehtml 0.9-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/x86_64/litehtml-0.9-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | litehtml 0.9-r1 | ✅ PASS | 2026-11-22 | [log](../../tests/logs/8.0.6/x86_64/litehtml-0.9-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | litehtml 0.10-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/litehtml-0.10-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | litehtml 0.10-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/litehtml-0.10-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **0.10**. Kept from earlier: `0.9` ([recipe and patches](versions/0.9/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add litehtml=<version>`), sources in `ported/litehtml/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates litehtml`; port one with `scripts/port-update litehtml`.

<details><summary>recipe.sh</summary>

```bash
# litehtml: a lightweight HTML/CSS rendering engine (layout of HTML 4/5 and
# CSS 2.1 with parts of CSS3); the application supplies drawing and fonts
# through a document_container. Used by Qt Creator's help viewer, Notepad++
# plugins, the Haiku/Gemini browsers ...
VERSION=0.10; GIT=https://github.com/litehtml/litehtml.git; REF=v0.10
DEPS="gumbo-parser"
BUILDSYS=cmake
# The staged gumbo-parser instead of the bundled copy (one HTML5 parser on
# the target); a shared library; no tests (they download GoogleTest).
CMAKE_ARGS_EXTRA=( -DBUILD_SHARED_LIBS=ON -DEXTERNAL_GUMBO=ON -DLITEHTML_BUILD_TESTING=OFF -DBUILD_TESTING=OFF )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
