# qnx-resmon 1.0

> CPU and memory monitor for QNX: total, per core, per process and per thread, live, as text or JSON

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | see recipe.sh |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_qnx_resmon`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `qnx-resmon`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`qnx-resmon`](https://openqnx.github.io/oss/package/x86_64/qnx-resmon.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/qnx-resmon.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add qnx-resmon` (dependencies come along); one version: `apk add qnx-resmon=<version>` | `apk del qnx-resmon` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install qnx-resmon` (dependencies first) | `oss-get remove qnx-resmon` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-qnx-resmon && /usr/local/bin/qnx-port-tests/test_qnx_resmon    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del qnx-resmon qnx-test-qnx-resmon
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/qnx-resmon.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/qnx-resmon.list
rm var/lib/manual/qnx-resmon.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild qnx-resmon` performs exactly the same steps (2–5) in one command.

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

Fetched by the recipe's `do_fetch` hook:

```bash
do_fetch() { mkdir -p "$SRCROOT" && cp -a "$RECIPE_DIR/qnx-resmon/files/." "$SRCROOT/"; }
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/qnx-resmon; B=build/$QNX_ARCH/qnx-resmon; mkdir -p $B
```

```bash
do_build() {
  mkdir -p "$B" &&
  "$QNX_HOST/usr/bin/qcc" -V"$QCC_TARGET" -D_QNX_SOURCE -O2 -Wall -o "$B/qnx-resmon" "$S/src/qnx-resmon.c"
}
```

```bash
do_install() { install -Dm755 "$B/qnx-resmon" "$STAGE$PREFIX/bin/qnx-resmon"; }
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- qnx-resmon: CPU and memory use of a QNX 8.0 system, in one small program without libraries. Written for this tree (files/src/, C). CPU      the whole system, each core, each process, each thread memory   total, used and free, the kernel's part and the file cache; for each process resident and private memory; for each thread its stack, in use and reserved (threads share all other memory) On a terminal it is a live view (keys: t threads, a all threads, c/m/p sort, q quit); -b prints text and -j JSON, for scripts and logging. qnx-resmon [-t] [-a] [-p pid] [-s c|m|p] [-d seconds] [-n count] [-b] [-j] All of it is read from the process manager (/proc); nothing is changed. Stack use and names of other users' processes need root.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH qnx-resmon`.

### 5. What it installs

1 files under `/usr/local`, 1 programs.

```
/usr/local/bin/qnx-resmon
```

The complete list is `stage/<arch>/.manifest/qnx-resmon` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa qnx-resmon
ls dists/8.0/*/ | grep '^qnx-resmon-'
```

This writes `qnx-resmon-<ver>-r0.tar.gz` (run time), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add qnx-resmon
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/qnx-resmon-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/qnx-resmon-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_qnx_resmon`](../../tests/src/) links qnx-resmon the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-qnx-resmon`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-qnx-resmon
/usr/local/bin/qnx-port-tests/test_qnx_resmon
```

```
== qnx-resmon ==
  ok   ...
PASS qnx-resmon
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_qnx_resmon` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_qnx_resmon`](../../tests/src/) -- a program linked against qnx-resmon the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - --help
   - total CPU line
   - … cores
   - memory line
   - sorted by CPU
   - its thread: CPU, stack, state
   - -p: that process only
   - -j -n 2: two lines
   - free … of … bytes
   - -j -t: threads
   - RSS … MB, not below private
   - two threads
   - stack in use and reserved of each thread
   - -p of no process fails
   - -d x fails

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | qnx-resmon 1.0-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/qnx-resmon-1.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | qnx-resmon 1.0-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/qnx-resmon-1.0-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add qnx-resmon=<version>`), sources in `ported/qnx-resmon/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates qnx-resmon`; port one with `scripts/port-update qnx-resmon`.

<details><summary>recipe.sh</summary>

```bash
# qnx-resmon: CPU and memory use of a QNX 8.0 system, in one small program
# without libraries. Written for this tree (files/src/, C).
#
#   CPU      the whole system, each core, each process, each thread
#   memory   total, used and free, the kernel's part and the file cache; for
#            each process resident and private memory; for each thread its
#            stack, in use and reserved (threads share all other memory)
#
# On a terminal it is a live view (keys: t threads, a all threads, c/m/p sort,
# q quit); -b prints text and -j JSON, for scripts and logging.
#
#   qnx-resmon [-t] [-a] [-p pid] [-s c|m|p] [-d seconds] [-n count] [-b] [-j]
#
# All of it is read from the process manager (/proc); nothing is changed.
# Stack use and names of other users' processes need root.
VERSION=1.0
BUILDSYS=custom
do_fetch() { mkdir -p "$SRCROOT" && cp -a "$RECIPE_DIR/qnx-resmon/files/." "$SRCROOT/"; }
do_build() {
  mkdir -p "$B" &&
  "$QNX_HOST/usr/bin/qcc" -V"$QCC_TARGET" -D_QNX_SOURCE -O2 -Wall -o "$B/qnx-resmon" "$S/src/qnx-resmon.c"
}
do_install() { install -Dm755 "$B/qnx-resmon" "$STAGE$PREFIX/bin/qnx-resmon"; }
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
