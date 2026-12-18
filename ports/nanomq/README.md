# nanomq 0.25.7

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://github.com/nanomq/nanomq.git (tag `0.25.7`) |
| Build system | CMake |
| QNX patches | 2 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_nanomq`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `nanomq`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`nanomq`](https://openqnx.github.io/oss/package/x86_64/nanomq.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/nanomq.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add nanomq` (dependencies come along); one version: `apk add nanomq=<version>` | `apk del nanomq` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install nanomq` (dependencies first) | `oss-get remove nanomq` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-nanomq && /usr/local/bin/qnx-port-tests/test_nanomq    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del nanomq qnx-test-nanomq
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/nanomq.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/nanomq.list
rm var/lib/manual/nanomq.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild nanomq` performs exactly the same steps (2–5) in one command.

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
git clone --depth 1 -b 0.25.7 --recurse-submodules --shallow-submodules \
    https://github.com/nanomq/nanomq.git src/nanomq
```

### 3. Apply the QNX patches

2 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/nanomq < ports/nanomq/patches/0001-qnx-no-ptrace-header.patch
patch -p1 -d src/nanomq < ports/nanomq/patches/0002-qnx-printf-null-conf-path.patch
```

**[`0001-qnx-no-ptrace-header.patch`](patches/0001-qnx-no-ptrace-header.patch)** — QNX has no <sys/ptrace.h> (it debugs through procfs); the header is only used by check_trace(), which is compiled out unless DEBUG_TRACE is set, as on Zephyr.

Touches: `nanomq/nanomq.c` · Upstream status: QNX-specific

**[`0002-qnx-printf-null-conf-path.patch`](patches/0002-qnx-printf-null-conf-path.patch)** — Do not pass a NULL configuration path to printf %s: glibc prints (null), QNX's printf crashes, so nanomq start died with SIGSEGV.

> read_env_conf() always prints the configuration path it took from the
> environment, also when NANOMQ_CONF_PATH is not set and the path is NULL.
> glibc prints "(null)" for a NULL %s argument; QNX's printf dereferences it,
> so "nanomq start" crashed (SIGSEGV in strlen) before the broker started.
> A NULL path is printed as "(null)", as on Linux.

Touches: `nng/src/supplemental/nanolib/env.c` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/nanomq; B=build/$QNX_ARCH/nanomq; mkdir -p $B
```

```bash
do_install() {
  DESTDIR="$STAGE" cmake --install "$B"
  rm -rf "$STAGE$PREFIX/include" "$STAGE$PREFIX/lib/libnng.a" "$STAGE$PREFIX/lib/cmake" "$STAGE$PREFIX/share/nanomq/cmake"
  rmdir "$STAGE$PREFIX/share/nanomq" "$STAGE$PREFIX/lib" 2>/dev/null || true
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- nanomq: MQTT broker for edge devices (MQTT 3.1.1 and 5.0, built on NNG). Ported by request; see ports/nanomq/README.md. NNG_HAVE_EPOLL=OFF: QNX's epoll has no EPOLLONESHOT, which NNG's epoll poller needs, so NNG uses its poll() poller instead.
- nanomq links its own NNG fork (NanoNNG) statically. Its development files (include/nng, libnng.a, cmake/nng) would replace those of the nng component, and nanomq's own headers serve only its build, so only the broker, the command-line tool and the sample configurations go in.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH nanomq`.

### 5. What it installs

11 files under `/usr/local`, 2 programs.

```
/usr/local/bin/nanomq
/usr/local/bin/nanomq_cli
```

The complete list is `stage/<arch>/.manifest/nanomq` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa nanomq
ls dists/8.0/*/ | grep '^nanomq-'
```

This writes `nanomq-<ver>-r0.tar.gz` (run time) and `nanomq-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add nanomq
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/nanomq-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/nanomq-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_nanomq`](../../tests/src/) links nanomq the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-nanomq`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-nanomq
/usr/local/bin/qnx-port-tests/test_nanomq
```

```
== nanomq ==
  ok   ...
PASS nanomq
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_nanomq` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_nanomq`](../../tests/src/) -- a program linked against nanomq the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - broker running
   - subscriber received qnx/test: hello-qnx
   - payload hex dump

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | nanomq 0.25.7-r0 | ❌ FAIL | 2026-12-07 | [log](../../tests/logs/8.0.6/aarch64le/nanomq-0.25.7-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | nanomq 0.25.7-r1 | ✅ PASS | 2026-12-07 | [log](../../tests/logs/8.0.6/aarch64le/nanomq-0.25.7-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | nanomq 0.25.7-r0 | ❌ FAIL | 2026-12-07 | [log](../../tests/logs/8.0.6/x86_64/nanomq-0.25.7-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | nanomq 0.25.7-r1 | ✅ PASS | 2026-12-07 | [log](../../tests/logs/8.0.6/x86_64/nanomq-0.25.7-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **0.25.7**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add nanomq=<version>`), sources in `ported/nanomq/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates nanomq`; port one with `scripts/port-update nanomq`.

<details><summary>recipe.sh</summary>

```bash
# nanomq: MQTT broker for edge devices (MQTT 3.1.1 and 5.0, built on NNG). Ported by request; see ports/nanomq/README.md.
# NNG_HAVE_EPOLL=OFF: QNX's epoll has no EPOLLONESHOT, which NNG's epoll poller needs, so NNG
# uses its poll() poller instead.
VERSION=0.25.7; GIT=https://github.com/nanomq/nanomq.git; REF=0.25.7
DEPS=""            # components it needs first (ports/<name>), space separated
BUILDSYS=cmake
CMAKE_ARGS_EXTRA=( -DBUILD_TESTING=OFF -DNNG_TESTS=OFF -DNNG_HAVE_EPOLL=OFF -DNNG_HAVE_EPOLL_CREATE1=OFF )
# nanomq links its own NNG fork (NanoNNG) statically. Its development files (include/nng,
# libnng.a, cmake/nng) would replace those of the nng component, and nanomq's own headers serve
# only its build, so only the broker, the command-line tool and the sample configurations go in.
do_install() {
  DESTDIR="$STAGE" cmake --install "$B"
  rm -rf "$STAGE$PREFIX/include" "$STAGE$PREFIX/lib/libnng.a" "$STAGE$PREFIX/lib/cmake" "$STAGE$PREFIX/share/nanomq/cmake"
  rmdir "$STAGE$PREFIX/share/nanomq" "$STAGE$PREFIX/lib" 2>/dev/null || true
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
