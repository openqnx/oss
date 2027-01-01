# python3-meteorjson 3.13.0

> Fast JSON library in Rust (orjson fork): dataclasses, datetimes, numpy, UUIDs

**🟡 Runtime-standalone** — Needs other components **to build** (listed below), but what it installs runs on the target **on its own**.

| | |
|---|---|
| Upstream | https://files.pythonhosted.org/packages/6b/5f/a1672c32245cba237bbd77c2fafbb07ca50fd5330c1268c694259ddbc947/meteorjson-3.13.0.tar.gz |
| SHA-256 | `0e88f4df859e88580cda521e9c84a22260f35cddd94fe9be91b2938e6ba35cdd` |
| Build system | custom (see recipe) |
| QNX patches | 2 |
| Build dependencies | [`python3`](../python3/) [`python3-maturin`](../python3-maturin/) [`rust`](../rust/) |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_python3_meteorjson`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `python3-meteorjson`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`python3-meteorjson`](https://openqnx.github.io/oss/package/x86_64/python3-meteorjson.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/python3-meteorjson.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add python3-meteorjson` (dependencies come along); one version: `apk add python3-meteorjson=<version>` | `apk del python3-meteorjson` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install python3-meteorjson` (dependencies first) | `oss-get remove python3-meteorjson` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-python3-meteorjson && /usr/local/bin/qnx-port-tests/test_python3_meteorjson    # its on-target test, from tests-8.0.6-<arch>-p
apk del python3-meteorjson qnx-test-python3-meteorjson
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/python3-meteorjson.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/python3-meteorjson.list
rm var/lib/manual/python3-meteorjson.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild python3-meteorjson` performs exactly the same steps (2–5) in one command.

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
URL=https://files.pythonhosted.org/packages/6b/5f/a1672c32245cba237bbd77c2fafbb07ca50fd5330c1268c694259ddbc947/meteorjson-3.13.0.tar.gz
mkdir -p dist src/python3-meteorjson
curl -fL -o dist/$(basename $URL) $URL
echo "0e88f4df859e88580cda521e9c84a22260f35cddd94fe9be91b2938e6ba35cdd  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/python3-meteorjson --strip-components=1
```

### 3. Apply the QNX patches

2 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/python3-meteorjson < ports/python3-meteorjson/patches/0001-qnx-rust-1.90.patch
patch -p1 -d src/python3-meteorjson < ports/python3-meteorjson/patches/0002-build-script-target-arch.patch
```

**[`0001-qnx-rust-1.90.patch`](patches/0001-qnx-rust-1.90.patch)** — Build with Rust 1.90.

> meteorjson 3.13.0 declares rust-version 1.95, and the only newer part of
> the language it uses is core::hint::cold_path() (stable since 1.95), called
> through its cold_path!() macro to mark unlikely branches. ports/rust is
> 1.90: the macro calls an empty #[cold] #[inline(never)] function instead,
> which gives the optimizer the same hint (the branch is laid out as cold),
> and rust-version says 1.90. No behaviour changes.

Touches: `Cargo.toml`, `src/util.rs` · Upstream status: QNX-specific

**[`0002-build-script-target-arch.patch`](patches/0002-build-script-target-arch.patch)** — Choose the CPU-specific code by the target, not by the build machine.

> build.rs turns on the features "avx512" (x86_64) and "inline_int" /
> "inline_str" (x86_64 and aarch64, little endian) with #[cfg(target_arch)]
> and #[cfg(target_endian)]. In a build script those name the machine the
> script runs on. A cross build from an x86_64 machine for aarch64 with a
> 64-bit Python therefore enabled "avx512" and did not compile
> (core::arch::x86_64 does not exist, is_x86_feature_detected!() cannot be
> used on the target). This shows once the build front end tells
> pyo3-build-config the pointer width of the target Python (maturin 1.17
> does; before, the width was unknown in a cross build and all three
> features stayed off). The script now reads the target from cargo
> (CARGO_CFG_TARGET_ARCH, _OS, _ENDIAN), so a cross build chooses what a
> native build on the target would.

Touches: `build.rs` · Upstream status: Pending

More QNX changes, outside the main source tree:

- [`crate-patches/`](crate-patches/) — 1 patches for Rust crates the build uses, each applied to the released crate at the version Cargo.lock pins

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/python3-meteorjson; B=build/$QNX_ARCH/python3-meteorjson; mkdir -p $B
```

```bash
do_patch() { rm -f "$SRCROOT/.cargo/config.toml" && qnx_pyrust_crates "$SRCROOT"; }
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

- meteorjson: a fast JSON library in Rust (a fork of orjson under its own name) -- dumps() to UTF-8 bytes and loads(), with dataclasses, datetimes (RFC 3339), enums, UUIDs and numpy arrays natively, options for sorted keys, indentation and non-string keys, default= for other types and Fragment for pre-serialized JSON. langsmith and langgraph-sdk use it ("import meteorjson as orjson"); the reader is the yyjson C library, compiled by the cc crate with qcc. A PyO3 (pyo3-ffi) extension module built with maturin for the QNX target (scripts/lib/pyrust.sh); Cargo.lock in the source distribution pins the crates. patches/0001: builds with Rust 1.90 (core::hint::cold_path, stable since 1.95, replaced by a #[cold] function; rust-version lowered). patches/0002: build.rs picks the CPU-specific code (inline_int, inline_str, avx512) by cargo's target instead of the build machine's architecture.
- libc held at 0.2.191, target-lexicon at 0.13.6 with crate-patches/ (see scripts/lib/pyrust.sh).
- The source distribution replaces crates.io with its vendored copy of the crates (.cargo/config.toml -> include/cargo, unmodified crates.io releases): without that, cargo can hold libc and target-lexicon at the versions above, as for every other Rust extension here.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH python3-meteorjson`.

### 5. What it installs

10 files under `/usr/local`.

The complete list is `stage/<arch>/.manifest/python3-meteorjson` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa python3-meteorjson
ls dists/8.0/*/ | grep '^python3-meteorjson-'
```

This writes `python3-meteorjson-<ver>-r0.tar.gz` (run time), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add python3-meteorjson
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/python3-meteorjson-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/python3-meteorjson-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_python3_meteorjson`](../../tests/src/) links python3-meteorjson the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-python3-meteorjson`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-p`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-python3-meteorjson
/usr/local/bin/qnx-port-tests/test_python3_meteorjson
```

```
== python3-meteorjson ==
  ok   ...
PASS python3-meteorjson
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_python3_meteorjson` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_python3_meteorjson`](../../tests/src/) -- a program linked against python3-meteorjson the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - 2026-01-02
   - UUID
   - 2.5
   - default= for unknown types
   - NaN as null, 64-bit int
   - Fragment inserted as is
   - loads from str, bytes and bytearray
   - 20000-item round trip equals the standard library's
   - floats parsed exactly

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-meteorjson 3.13.0-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/aarch64le/python3-meteorjson-3.13.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-meteorjson 3.13.0-r1 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/python3-meteorjson-3.13.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-meteorjson 3.13.0-r2 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/aarch64le/python3-meteorjson-3.13.0-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-meteorjson 3.13.0-r3 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/python3-meteorjson-3.13.0-r3.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-meteorjson 3.13.0-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/x86_64/python3-meteorjson-3.13.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-meteorjson 3.13.0-r1 | ✅ PASS | 2026-12-23 | [log](../../tests/logs/8.0.6/x86_64/python3-meteorjson-3.13.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-meteorjson 3.13.0-r2 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/x86_64/python3-meteorjson-3.13.0-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-meteorjson 3.13.0-r3 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/python3-meteorjson-3.13.0-r3.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **3.13.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add python3-meteorjson=<version>`), sources in `ported/python3-meteorjson/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates python3-meteorjson`; port one with `scripts/port-update python3-meteorjson`.

<details><summary>recipe.sh</summary>

```bash
# meteorjson: a fast JSON library in Rust (a fork of orjson under its own
# name) -- dumps() to UTF-8 bytes and loads(), with dataclasses, datetimes
# (RFC 3339), enums, UUIDs and numpy arrays natively, options for sorted
# keys, indentation and non-string keys, default= for other types and
# Fragment for pre-serialized JSON. langsmith and langgraph-sdk use it
# ("import meteorjson as orjson"); the reader is the yyjson C library,
# compiled by the cc crate with qcc.
# A PyO3 (pyo3-ffi) extension module built with maturin for the QNX target
# (scripts/lib/pyrust.sh); Cargo.lock in the source distribution pins the
# crates.
# patches/0001: builds with Rust 1.90 (core::hint::cold_path, stable since
# 1.95, replaced by a #[cold] function; rust-version lowered).
# patches/0002: build.rs picks the CPU-specific code (inline_int, inline_str,
# avx512) by cargo's target instead of the build machine's architecture.
VERSION=3.13.0
TARBALL=https://files.pythonhosted.org/packages/6b/5f/a1672c32245cba237bbd77c2fafbb07ca50fd5330c1268c694259ddbc947/meteorjson-3.13.0.tar.gz
SHA256=0e88f4df859e88580cda521e9c84a22260f35cddd94fe9be91b2938e6ba35cdd
DEPS="python3 python3-maturin rust"
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pyrust.sh"
# libc held at 0.2.191, target-lexicon at 0.13.6 with crate-patches/ (see
# scripts/lib/pyrust.sh).
PYRUST_CRATES="libc|0.2.191|- target-lexicon|0.13.6|8c447be3a2abfa84b2d91680c56600bd6b2873866de27b36ec911be705e291da"
# The source distribution replaces crates.io with its vendored copy of the
# crates (.cargo/config.toml -> include/cargo, unmodified crates.io
# releases): without that, cargo can hold libc and target-lexicon at the
# versions above, as for every other Rust extension here.
do_fetch() { qnx_py_fetch_sdist; }
do_patch() { rm -f "$SRCROOT/.cargo/config.toml" && qnx_pyrust_crates "$SRCROOT"; }
do_configure() { qnx_py_venv; }
do_build() { qnx_maturin_wheel; }
do_install() { qnx_py_install; }
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
