# python3-safetensors 0.8.0

> Safe, fast tensor file format (safetensors) for Python, written in Rust

**🟡 Runtime-standalone** — Needs other components **to build** (listed below), but what it installs runs on the target **on its own**.

| | |
|---|---|
| Upstream | https://files.pythonhosted.org/packages/45/06/f955dbbb1859e3bd23c8ac6141af5106e7ad5fedec4a3a6e3d60f94b7001/safetensors-0.8.0.tar.gz |
| SHA-256 | `fabaf3e0f18a6618d9b36560682562157f77c2b71fcffc7b432be2baed9d753d` |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | [`python3`](../python3/) [`python3-maturin`](../python3-maturin/) [`rust`](../rust/) |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_python3_safetensors`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `python3-safetensors`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`python3-safetensors`](https://openqnx.github.io/oss/package/x86_64/python3-safetensors.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/python3-safetensors.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add python3-safetensors` (dependencies come along); one version: `apk add python3-safetensors=<version>` | `apk del python3-safetensors` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install python3-safetensors` (dependencies first) | `oss-get remove python3-safetensors` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-python3-safetensors && /usr/local/bin/qnx-port-tests/test_python3_safetensors    # its on-target test, from tests-8.0.6-<arch>-p
apk del python3-safetensors qnx-test-python3-safetensors
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/python3-safetensors.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/python3-safetensors.list
rm var/lib/manual/python3-safetensors.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild python3-safetensors` performs exactly the same steps (2–5) in one command.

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
URL=https://files.pythonhosted.org/packages/45/06/f955dbbb1859e3bd23c8ac6141af5106e7ad5fedec4a3a6e3d60f94b7001/safetensors-0.8.0.tar.gz
mkdir -p dist src/python3-safetensors
curl -fL -o dist/$(basename $URL) $URL
echo "fabaf3e0f18a6618d9b36560682562157f77c2b71fcffc7b432be2baed9d753d  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/python3-safetensors --strip-components=1
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

More QNX changes, outside the main source tree:

- [`crate-patches/`](crate-patches/) — 2 patches for Rust crates the build uses, each applied to the released crate at the version Cargo.lock pins

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/python3-safetensors; B=build/$QNX_ARCH/python3-safetensors; mkdir -p $B
```

```bash
do_patch() { qnx_pyrust_crates "$SRCROOT/bindings/python"; }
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

- safetensors: the safe tensor file format of Hugging Face (a JSON header and raw little-endian buffers, no code execution on load) -- safe_open with lazy, memory-mapped reads of single tensors and slices, save and load of dicts of tensors, metadata, and the framework front ends (safetensors.numpy, .torch, .flax, .tensorflow, .paddle, .mlx), of which numpy is the one ported here. A PyO3 extension module (abi3, Python 3.10+) built with maturin for the QNX target (scripts/lib/pyrust.sh); the Python part (py_src) goes into the same wheel. The source distribution has no Cargo.lock: one is generated, at crate releases ports/rust can build.
- numpy only for safetensors.numpy (and the test).
- libc held at 0.2.191, target-lexicon at 0.13.6 with crate-patches/ (see scripts/lib/pyrust.sh). memmap2 (the file mapping of safe_open) held at 0.9.11 with the patch ripgrep carries: QNX has posix_madvise(), not madvise(), and the crate does not compile there unpatched.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH python3-safetensors`.

### 5. What it installs

14 files under `/usr/local`.

The complete list is `stage/<arch>/.manifest/python3-safetensors` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa python3-safetensors
ls dists/8.0/*/ | grep '^python3-safetensors-'
```

This writes `python3-safetensors-<ver>-r0.tar.gz` (run time) and `python3-safetensors-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add python3-safetensors
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/python3-safetensors-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/python3-safetensors-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_python3_safetensors`](../../tests/src/) links python3-safetensors the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-python3-safetensors`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-p`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-python3-safetensors
/usr/local/bin/qnx-port-tests/test_python3_safetensors
```

```
== python3-safetensors ==
  ok   ...
PASS python3-safetensors
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_python3_safetensors` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_python3_safetensors`](../../tests/src/) -- a program linked against python3-safetensors the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - ids
   - load: F32 2x2 values
   - I64, U8 2x3 and BOOL
   - safe_open(…): keys, metadata, get_tensor, get_slice[1:, 1:]
   - save(): the header length is a multiple of 8, metadata kept
   - save(): dtypes and shapes in the header
   - save(): the int32 data are little-endian in the file
   - save(): the float64 data
   - save_file and load_file round trip
   - a 1 MiB tensor: a slice read through the memory map
   - refused: …

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-safetensors 0.8.0-r0 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/python3-safetensors-0.8.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-safetensors 0.8.0-r1 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/python3-safetensors-0.8.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-safetensors 0.8.0-r2 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/aarch64le/python3-safetensors-0.8.0-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-safetensors 0.8.0-r0 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/python3-safetensors-0.8.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-safetensors 0.8.0-r1 | ✅ PASS | 2026-12-23 | [log](../../tests/logs/8.0.6/x86_64/python3-safetensors-0.8.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-safetensors 0.8.0-r2 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/x86_64/python3-safetensors-0.8.0-r2.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **0.8.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add python3-safetensors=<version>`), sources in `ported/python3-safetensors/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates python3-safetensors`; port one with `scripts/port-update python3-safetensors`.

<details><summary>recipe.sh</summary>

```bash
# safetensors: the safe tensor file format of Hugging Face (a JSON header
# and raw little-endian buffers, no code execution on load) -- safe_open
# with lazy, memory-mapped reads of single tensors and slices, save and
# load of dicts of tensors, metadata, and the framework front ends
# (safetensors.numpy, .torch, .flax, .tensorflow, .paddle, .mlx), of which
# numpy is the one ported here.
# A PyO3 extension module (abi3, Python 3.10+) built with maturin for the
# QNX target (scripts/lib/pyrust.sh); the Python part (py_src) goes into
# the same wheel. The source distribution has no Cargo.lock: one is
# generated, at crate releases ports/rust can build.
VERSION=0.8.0
TARBALL=https://files.pythonhosted.org/packages/45/06/f955dbbb1859e3bd23c8ac6141af5106e7ad5fedec4a3a6e3d60f94b7001/safetensors-0.8.0.tar.gz
SHA256=fabaf3e0f18a6618d9b36560682562157f77c2b71fcffc7b432be2baed9d753d
DEPS="python3 python3-maturin rust"
# numpy only for safetensors.numpy (and the test).
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pyrust.sh"
# libc held at 0.2.191, target-lexicon at 0.13.6 with crate-patches/ (see
# scripts/lib/pyrust.sh). memmap2 (the file mapping of safe_open) held at
# 0.9.11 with the patch ripgrep carries: QNX has posix_madvise(), not
# madvise(), and the crate does not compile there unpatched.
PYRUST_CRATES="libc|0.2.191|- target-lexicon|0.13.6|8c447be3a2abfa84b2d91680c56600bd6b2873866de27b36ec911be705e291da memmap2|0.9.11|d1219ed1b7f229ee7104d281dd01d6802fe28bb6e95d292942c4daacdeb798c0"
do_fetch() { qnx_py_fetch_sdist; }
do_patch() { qnx_pyrust_crates "$SRCROOT/bindings/python"; }
do_configure() { qnx_py_venv; }
do_build() { qnx_maturin_wheel; }
do_install() { qnx_py_install; }
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
