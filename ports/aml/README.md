# aml 1.0.0

> Event loop library for C: fd handlers, timers, signals, thread pool

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://github.com/any1/aml.git (tag `v1.0.0`) |
| Build system | Meson |
| QNX patches | 0 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_aml`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `aml` (programs, shared libraries, run-time data) and `aml-dev` (headers, pkg-config/CMake files, static libraries; needs `aml`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`aml`](https://openqnx.github.io/oss/package/x86_64/aml.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/aml.html)) · [`aml-dev`](https://openqnx.github.io/oss/package/x86_64/aml-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/aml-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add aml` (dependencies come along); one version: `apk add aml=<version>` | `apk del aml` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install aml` (dependencies first) | `oss-get remove aml` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`aml-dev` the same way, by its own name (`apk add aml-dev`, `oss-get install aml-dev`, by hand with its own file and list `aml-dev.list`); remove it before `aml`, which it needs.

```sh
# on the QNX target, as root
apk add aml aml-dev
apk add qnx-test-aml && /usr/local/bin/qnx-port-tests/test_aml    # its on-target test, from tests-8.0.6-<arch>
apk del aml aml-dev qnx-test-aml
```

By hand (B-2), from the release `packages-8.0.6-<arch>`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/aml.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/aml.list
rm var/lib/manual/aml.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild aml` performs exactly the same steps (2–5) in one command.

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
git clone --depth 1 -b v1.0.0 --recurse-submodules --shallow-submodules \
    https://github.com/any1/aml.git src/aml
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

```bash
meson setup build/$QNX_ARCH/aml src/aml \
      --cross-file $QNX_MESON_DIR/meson-$QNX_ARCH.ini \
      --native-file $QNX_MESON_DIR/meson-native.ini \
      --prefix=/usr/local --buildtype=release --default-library=both \
      -Dexamples=false
ninja -C build/$QNX_ARCH/aml
DESTDIR=$STAGE ninja -C build/$QNX_ARCH/aml install
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- aml: "another main loop", a small event loop library for C: file descriptor handlers, timers, tickers, signals, idle callbacks and a thread pool for deferred work. neatvnc and wayvnc are built on it.
- Builds unchanged: of upstream's two backends (epoll, kqueue) the epoll one is chosen, on the SDP's epoll, timerfd and signalfd libraries.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH aml`.

### 5. What it installs

6 files under `/usr/local`: 3 shared-library entries, 1 headers.

```
/usr/local/lib/libaml.so
/usr/local/lib/libaml.so.1
/usr/local/lib/libaml.so.1.0.0
```

The complete list is `stage/<arch>/.manifest/aml` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa aml
ls dists/8.0/*/ | grep '^aml-'
```

This writes `aml-<ver>-r0.tar.gz` (run time) and `aml-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add aml
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/aml-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/aml-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_aml`](../../tests/src/) links aml the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-aml`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-aml
/usr/local/bin/qnx-port-tests/test_aml
```

```
== aml ==
  ok   ...
PASS aml
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_aml` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_aml`](../../tests/src/) -- a program linked against aml the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - aml_new
   - default loop
   - thread pool with 2 workers
   - pipe
   - objects created
   - objects started
   - ticker reported as started
   - aml_run returned after aml_exit
   - loop ran until the 600 ms timer
   - one-shot timer fired once
   - timer fired near 100 ms
   - 50 ms ticker repeated
   - fd handler read what was written to the pipe
   - SIGUSR1 delivered as a loop event
   - work ran once in a pool thread
   - work completion ran in the loop thread
   - idle callback ran
   - ticker stopped
   - no tick after stop

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | aml 1.0.0-r0 | ✅ PASS | 2026-12-02 | [log](../../tests/logs/8.0.6/aarch64le/aml-1.0.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | aml 1.0.0-r0 | ✅ PASS | 2026-12-02 | [log](../../tests/logs/8.0.6/x86_64/aml-1.0.0-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.0.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add aml=<version>`), sources in `ported/aml/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates aml`; port one with `scripts/port-update aml`.

<details><summary>recipe.sh</summary>

```bash
# aml: "another main loop", a small event loop library for C: file descriptor
# handlers, timers, tickers, signals, idle callbacks and a thread pool for
# deferred work. neatvnc and wayvnc are built on it.
VERSION=1.0.0; GIT=https://github.com/any1/aml.git; REF=v1.0.0
DEPS=""
BUILDSYS=meson
# Builds unchanged: of upstream's two backends (epoll, kqueue) the epoll one
# is chosen, on the SDP's epoll, timerfd and signalfd libraries.
MESON_ARGS_EXTRA=( -Dexamples=false )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
