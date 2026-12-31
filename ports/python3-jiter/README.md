# python3-jiter 0.21.0

> Fast iterable JSON parser for Python, written in Rust (partial JSON, big ints, decimals)

**🟡 Runtime-standalone** — Needs other components **to build** (listed below), but what it installs runs on the target **on its own**.

| | |
|---|---|
| Upstream | https://files.pythonhosted.org/packages/9a/20/8c1f26cf52b727ffa85be9d914f43ddc99c9480a92730590e558968ce637/jiter-0.21.0.tar.gz |
| SHA-256 | `7c16b3907517644790b72a5c1616096caf355a018ef4431273b15493ce0b1eb8` |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | [`python3`](../python3/) [`python3-maturin`](../python3-maturin/) [`rust`](../rust/) |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_python3_jiter`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `python3-jiter`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`python3-jiter`](https://openqnx.github.io/oss/package/x86_64/python3-jiter.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/python3-jiter.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add python3-jiter` (dependencies come along); one version: `apk add python3-jiter=<version>` | `apk del python3-jiter` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install python3-jiter` (dependencies first) | `oss-get remove python3-jiter` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-python3-jiter && /usr/local/bin/qnx-port-tests/test_python3_jiter    # its on-target test, from tests-8.0.6-<arch>-p
apk del python3-jiter qnx-test-python3-jiter
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/python3-jiter.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/python3-jiter.list
rm var/lib/manual/python3-jiter.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild python3-jiter` performs exactly the same steps (2–5) in one command.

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
URL=https://files.pythonhosted.org/packages/9a/20/8c1f26cf52b727ffa85be9d914f43ddc99c9480a92730590e558968ce637/jiter-0.21.0.tar.gz
mkdir -p dist src/python3-jiter
curl -fL -o dist/$(basename $URL) $URL
echo "7c16b3907517644790b72a5c1616096caf355a018ef4431273b15493ce0b1eb8  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/python3-jiter --strip-components=1
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

More QNX changes, outside the main source tree:

- [`crate-patches/`](crate-patches/) — 1 patches for Rust crates the build uses, each applied to the released crate at the version Cargo.lock pins

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/python3-jiter; B=build/$QNX_ARCH/python3-jiter; mkdir -p $B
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

- jiter: a fast iterable JSON parser in Rust -- from_json() into Python objects with string caching, partial (truncated) JSON, big integers, float_mode "decimal"/"lossless-float", and duplicate-key and NaN/Infinity handling. Used by pydantic-core (as a Rust crate) and by the OpenAI and Anthropic SDKs (as this Python module). A PyO3 extension module built with maturin for the QNX target (scripts/lib/pyrust.sh); Cargo.lock in the source distribution pins the crates.
- libc held at 0.2.191, target-lexicon at 0.13.6 with crate-patches/ (see scripts/lib/pyrust.sh). getrandom 0.3.4 and 0.4.3 of the lock know QNX (/dev/urandom) as target_os "nto" only: qnx_rust_widen_nto adds "qnx".

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH python3-jiter`.

### 5. What it installs

6 files under `/usr/local`.

The complete list is `stage/<arch>/.manifest/python3-jiter` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa python3-jiter
ls dists/8.0/*/ | grep '^python3-jiter-'
```

This writes `python3-jiter-<ver>-r0.tar.gz` (run time), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add python3-jiter
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/python3-jiter-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/python3-jiter-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_python3_jiter`](../../tests/src/) links python3-jiter the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-python3-jiter`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-p`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-python3-jiter
/usr/local/bin/qnx-port-tests/test_python3_jiter
```

```
== python3-jiter ==
  ok   ...
PASS python3-jiter
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_python3_jiter` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_python3_jiter`](../../tests/src/) -- a program linked against python3-jiter the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - a mixed document equals json.loads(): escapes, a surrogate pair, UTF-8 text
   - integers beyond 64 bits are exact Python ints
   - 600 random doubles (shortest repr) parse bit-exactly, as Python's float() does
   - hard cases: subnormal boundary, 1e23, 2^53+1, max/min double
   - 200 levels of nested arrays
   - whitespace around a scalar; empty array and object
   - unterminated list: …
   - an invalid value is reported at line 3 column 8: …
   - trailing characters: …
   - 10000 open brackets stop with a recursion limit, not a crash: …
   - NaN and +/-Infinity are accepted by default
   - allow_inf_nan=False refuses NaN
   - a truncated document is an error by default
   - partial_mode=True drops the unfinished string
   - foo
   - every prefix of a document parses in partial mode
   - catch_duplicate_keys reports it: …
   - float_mode='decimal': exact Decimals, integers stay int
   - LosslessFloat keeps the text; float() rounds it
   - string cache: keys and values 3, keys only 2, none 0 (got …)
   - 4 threads parse the same document 50 times each with the shared cache

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-jiter 0.19.0-r0 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/python3-jiter-0.19.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-jiter 0.21.0-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/aarch64le/python3-jiter-0.21.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-jiter 0.21.0-r1 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/python3-jiter-0.21.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-jiter 0.21.0-r2 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/aarch64le/python3-jiter-0.21.0-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-jiter 0.21.0-r3 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/python3-jiter-0.21.0-r3.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-jiter 0.21.0-r4 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/aarch64le/python3-jiter-0.21.0-r4.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-jiter 0.19.0-r0 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/python3-jiter-0.19.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-jiter 0.21.0-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/x86_64/python3-jiter-0.21.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-jiter 0.21.0-r1 | ✅ PASS | 2026-12-23 | [log](../../tests/logs/8.0.6/x86_64/python3-jiter-0.21.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-jiter 0.21.0-r2 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/x86_64/python3-jiter-0.21.0-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-jiter 0.21.0-r3 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/python3-jiter-0.21.0-r3.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-jiter 0.21.0-r4 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/python3-jiter-0.21.0-r4.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **0.21.0**. Kept from earlier: `0.19.0` ([recipe and patches](versions/0.19.0/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add python3-jiter=<version>`), sources in `ported/python3-jiter/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates python3-jiter`; port one with `scripts/port-update python3-jiter`.

<details><summary>recipe.sh</summary>

```bash
# jiter: a fast iterable JSON parser in Rust -- from_json() into Python
# objects with string caching, partial (truncated) JSON, big integers,
# float_mode "decimal"/"lossless-float", and duplicate-key and
# NaN/Infinity handling. Used by pydantic-core (as a Rust crate) and by
# the OpenAI and Anthropic SDKs (as this Python module).
# A PyO3 extension module built with maturin for the QNX target
# (scripts/lib/pyrust.sh); Cargo.lock in the source distribution pins the
# crates.
VERSION=0.21.0
TARBALL=https://files.pythonhosted.org/packages/9a/20/8c1f26cf52b727ffa85be9d914f43ddc99c9480a92730590e558968ce637/jiter-0.21.0.tar.gz
SHA256=7c16b3907517644790b72a5c1616096caf355a018ef4431273b15493ce0b1eb8
DEPS="python3 python3-maturin rust"
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pyrust.sh"
# libc held at 0.2.191, target-lexicon at 0.13.6 with crate-patches/ (see
# scripts/lib/pyrust.sh). getrandom 0.3.4 and 0.4.3 of the lock know QNX
# (/dev/urandom) as target_os "nto" only: qnx_rust_widen_nto adds "qnx".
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
