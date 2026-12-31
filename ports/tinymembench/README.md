# tinymembench 0.4

> Memory bandwidth and latency benchmark

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://github.com/ssvb/tinymembench.git (tag `v0.4`) |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_tinymembench`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `tinymembench`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`tinymembench`](https://openqnx.github.io/oss/package/x86_64/tinymembench.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/tinymembench.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add tinymembench` (dependencies come along); one version: `apk add tinymembench=<version>` | `apk del tinymembench` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install tinymembench` (dependencies first) | `oss-get remove tinymembench` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-tinymembench && /usr/local/bin/qnx-port-tests/test_tinymembench    # its on-target test, from tests-8.0.6-<arch>-s-z
apk del tinymembench qnx-test-tinymembench
```

By hand (B-2), from the release `packages-8.0.6-<arch>-s-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-s-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/tinymembench.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/tinymembench.list
rm var/lib/manual/tinymembench.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild tinymembench` performs exactly the same steps (2–5) in one command.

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
git clone --depth 1 -b v0.4 --recurse-submodules --shallow-submodules \
    https://github.com/ssvb/tinymembench.git src/tinymembench
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/tinymembench; B=build/$QNX_ARCH/tinymembench; mkdir -p $B
```

```bash
do_build() {
  cp -a "$S/." "$B/" && make -C "$B" CC="$QNX_HOST/usr/bin/qcc -V$QCC_TARGET" CFLAGS="-D_QNX_SOURCE $QNX_PREFIX_MAP_FLAGS"
}
```

```bash
do_install() { install -Dm755 "$B/tinymembench" "$STAGE$PREFIX/bin/tinymembench"; }
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- tinymembench: memory bandwidth of plain C, SSE2/AVX or NEON copy and fill loops and of the C library, and the latency of random reads for growing block sizes. The frame buffer part is for Linux's /dev/fb0 only.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH tinymembench`.

### 5. What it installs

1 files under `/usr/local`, 1 programs.

```
/usr/local/bin/tinymembench
```

The complete list is `stage/<arch>/.manifest/tinymembench` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa tinymembench
ls dists/8.0/*/ | grep '^tinymembench-'
```

This writes `tinymembench-<ver>-r0.tar.gz` (run time), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add tinymembench
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/tinymembench-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/tinymembench-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_tinymembench`](../../tests/src/) links tinymembench the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-tinymembench`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-s-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-tinymembench
/usr/local/bin/qnx-port-tests/test_tinymembench
```

```
== tinymembench ==
  ok   ...
PASS tinymembench
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_tinymembench` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_tinymembench`](../../tests/src/) -- a program linked against tinymembench the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - version
   - … bandwidth results
   - values between 20 MB/s and 2 TB/s

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | tinymembench 0.4-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/tinymembench-0.4-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | tinymembench 0.4-r1 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/tinymembench-0.4-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | tinymembench 0.4-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/tinymembench-0.4-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | tinymembench 0.4-r1 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/tinymembench-0.4-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **0.4**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add tinymembench=<version>`), sources in `ported/tinymembench/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates tinymembench`; port one with `scripts/port-update tinymembench`.

<details><summary>recipe.sh</summary>

```bash
# tinymembench: memory bandwidth of plain C, SSE2/AVX or NEON copy and fill
# loops and of the C library, and the latency of random reads for growing
# block sizes. The frame buffer part is for Linux's /dev/fb0 only.
VERSION=0.4; GIT=https://github.com/ssvb/tinymembench.git; REF=v0.4
BUILDSYS=custom
do_build() {
  cp -a "$S/." "$B/" && make -C "$B" CC="$QNX_HOST/usr/bin/qcc -V$QCC_TARGET" CFLAGS="-D_QNX_SOURCE $QNX_PREFIX_MAP_FLAGS"
}
do_install() { install -Dm755 "$B/tinymembench" "$STAGE$PREFIX/bin/tinymembench"; }
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
