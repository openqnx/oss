# python3-caio 1.0.1

> Asynchronous file I/O for asyncio (thread-pool backend)

**🟡 Runtime-standalone** — Needs other components **to build** (listed below), but what it installs runs on the target **on its own**.

| | |
|---|---|
| Upstream | https://files.pythonhosted.org/packages/01/37/18ad0f6c09e961e8f53e1f6920d1a685cbd520300793c2585a2b8ba97fdd/caio-1.0.1.tar.gz |
| SHA-256 | `7a71249332b24f2aea622739aca7a658fe21cedacfea5673bebbbd1933474758` |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | [`python3`](../python3/) [`python3-maturin`](../python3-maturin/) [`rust`](../rust/) |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_python3_caio`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `python3-caio`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`python3-caio`](https://openqnx.github.io/oss/package/x86_64/python3-caio.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/python3-caio.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add python3-caio` (dependencies come along); one version: `apk add python3-caio=<version>` | `apk del python3-caio` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install python3-caio` (dependencies first) | `oss-get remove python3-caio` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-python3-caio && /usr/local/bin/qnx-port-tests/test_python3_caio    # its on-target test, from tests-8.0.6-<arch>-p
apk del python3-caio qnx-test-python3-caio
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/python3-caio.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/python3-caio.list
rm var/lib/manual/python3-caio.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild python3-caio` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (17 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild python3 python3-maturin rust
```

<details><summary>Full build chain (17)</summary>

[`bzip2`](../bzip2/) [`expat`](../expat/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libunistring`](../libunistring/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`python3`](../python3/) [`python3-maturin`](../python3-maturin/) [`readline`](../readline/) [`rust`](../rust/) [`sqlite`](../sqlite/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
URL=https://files.pythonhosted.org/packages/01/37/18ad0f6c09e961e8f53e1f6920d1a685cbd520300793c2585a2b8ba97fdd/caio-1.0.1.tar.gz
mkdir -p dist src/python3-caio
curl -fL -o dist/$(basename $URL) $URL
echo "7a71249332b24f2aea622739aca7a658fe21cedacfea5673bebbbd1933474758  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/python3-caio --strip-components=1
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

More QNX changes, outside the main source tree:

- [`crate-patches/`](crate-patches/) — 1 patches for Rust crates the build uses, each applied to the released crate at the version Cargo.lock pins

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/python3-caio; B=build/$QNX_ARCH/python3-caio; mkdir -p $B
```

```bash
do_patch() { qnx_pyrust_crates "$SRCROOT"; }
```

```bash
do_configure() { qnx_py_venv; }
```

```bash
do_build() { qnx_maturin_wheel; }
```

```bash
do_install() { qnx_py_install; }
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- caio: asynchronous file I/O for asyncio. Since 1.0 its compiled backends are one Rust extension module, caio._native (PyO3, built with maturin): linux_aio and io_uring (Linux only, compiled out elsewhere) and a thread pool doing pread/pwrite (thread_aio, every Unix). On QNX the module holds the thread pool, which caio then prefers; the pure Python thread-pool backend (python_aio) stays selectable with CAIO_IMPL=python. 0.12.10 was the pure Python wheel (python_aio only); 1.0.0 publishes no platform independent wheel, and aiofile 3.14 requires caio ~= 1.0.0. A PyO3 extension module built with maturin for the QNX target (scripts/lib/pyrust.sh); Cargo.lock in the source distribution pins the crates.
- Python modules are imported, not linked: what they need is named here.
- libc at 0.2.191 (the lock's), target-lexicon at 0.13.6 with crate-patches/ (see scripts/lib/pyrust.sh). pyo3 0.30 and crossbeam-channel 0.5 need Rust 1.85 at most (ports/rust is 1.100).

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH python3-caio`.

### 5. What it installs

24 files under `/usr/local`.

The complete list is `stage/<arch>/.manifest/python3-caio` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa python3-caio
ls dists/8.0/*/ | grep '^python3-caio-'
```

This writes `python3-caio-<ver>-r0.tar.gz` (run time), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add python3-caio
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/python3-caio-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/python3-caio-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_python3_caio`](../../tests/src/) links python3-caio the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-python3-caio`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-p`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-python3-caio
/usr/local/bin/qnx-port-tests/test_python3_caio
```

```
== python3-caio ==
  ok   ...
PASS python3-caio
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_python3_caio` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_python3_caio`](../../tests/src/) -- a program linked against python3-caio the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - caio._native is the compiled extension module
   - no Linux AIO or io_uring backend on QNX
   - preferred: thread_aio (native thread pool)
   - caio.python_aio
   - Context and Operation come from the native module
   - CAIO_IMPL=python selects python_aio
   - CAIO_IMPL=linux is refused with a warning
   - …: 64 concurrent 4 KiB writes at their offsets, fsync, fdsync
   - …: the file has the 64 blocks in order
   - …: read 10 bytes inside block 7
   - …: 64 concurrent reads in reverse order
   - …: a read past the end is short, beyond it empty
   - …: write returns the byte count
   - …: stat by fd and by path: 262144 bytes
   - …: truncate to 5000 bytes
   - …: close_file closed the descriptor

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-caio 0.12.10-r0 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/python3-caio-0.12.10-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-caio 1.0.0-r0 | ✅ PASS | 2026-12-22 | [log](../../tests/logs/8.0.6/aarch64le/python3-caio-1.0.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-caio 1.0.0-r1 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/python3-caio-1.0.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-caio 1.0.0-r2 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/aarch64le/python3-caio-1.0.0-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-caio 1.0.1-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/python3-caio-1.0.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-caio 1.0.1-r1 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/aarch64le/python3-caio-1.0.1-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-caio 0.12.10-r0 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/python3-caio-0.12.10-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-caio 1.0.0-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/x86_64/python3-caio-1.0.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-caio 1.0.0-r1 | ✅ PASS | 2026-12-23 | [log](../../tests/logs/8.0.6/x86_64/python3-caio-1.0.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-caio 1.0.0-r2 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/x86_64/python3-caio-1.0.0-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-caio 1.0.1-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/python3-caio-1.0.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-caio 1.0.1-r1 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/python3-caio-1.0.1-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.0.1**. Kept from earlier: `0.12.10` ([recipe and patches](versions/0.12.10/)), `1.0.0` ([recipe and patches](versions/1.0.0/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add python3-caio=<version>`), sources in `ported/python3-caio/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates python3-caio`; port one with `scripts/port-update python3-caio`.

<details><summary>recipe.sh</summary>

```bash
# caio: asynchronous file I/O for asyncio. Since 1.0 its compiled backends
# are one Rust extension module, caio._native (PyO3, built with maturin):
# linux_aio and io_uring (Linux only, compiled out elsewhere) and a thread
# pool doing pread/pwrite (thread_aio, every Unix). On QNX the module holds
# the thread pool, which caio then prefers; the pure Python thread-pool
# backend (python_aio) stays selectable with CAIO_IMPL=python.
# 0.12.10 was the pure Python wheel (python_aio only); 1.0.0 publishes no
# platform independent wheel, and aiofile 3.14 requires caio ~= 1.0.0.
# A PyO3 extension module built with maturin for the QNX target
# (scripts/lib/pyrust.sh); Cargo.lock in the source distribution pins the
# crates.
VERSION=1.0.1
TARBALL=https://files.pythonhosted.org/packages/01/37/18ad0f6c09e961e8f53e1f6920d1a685cbd520300793c2585a2b8ba97fdd/caio-1.0.1.tar.gz
SHA256=7a71249332b24f2aea622739aca7a658fe21cedacfea5673bebbbd1933474758
DEPS="python3 python3-maturin rust"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pyrust.sh"
# libc at 0.2.191 (the lock's), target-lexicon at 0.13.6
# with crate-patches/ (see scripts/lib/pyrust.sh). pyo3 0.30 and
# crossbeam-channel 0.5 need Rust 1.85 at most (ports/rust is 1.100).
PYRUST_CRATES="libc|0.2.191|- target-lexicon|0.13.6|8c447be3a2abfa84b2d91680c56600bd6b2873866de27b36ec911be705e291da"
do_fetch() { qnx_py_fetch_sdist; }
do_patch() { qnx_pyrust_crates "$SRCROOT"; }
do_configure() { qnx_py_venv; }
do_build() { qnx_maturin_wheel; }
do_install() { qnx_py_install; }
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
