# python3-maturin 1.17.3

> Build tool for Rust extension modules of Python (build host, with the QNX 8 targets)

**🟡 Runtime-standalone** — Needs other components **to build** (listed below), but what it installs runs on the target **on its own**.

| | |
|---|---|
| Upstream | https://files.pythonhosted.org/packages/98/53/4427f05786a3c7bc83b7bad8ee4ddad0895cd10eb048908673b61318cd24/maturin-1.17.3.tar.gz |
| SHA-256 | `0c3eb43b2bdabbb9b2038730b7c0a6ceb1f476c396a9321aa96efa5e41067669` |
| Build system | custom (see recipe) |
| QNX patches | 1 |
| Build dependencies | [`rust`](../rust/) |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_python3_maturin`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `python3-maturin-dev` -- header-only: there is no run-time package, the -dev package is the whole component (headers, pkg-config/CMake files).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`python3-maturin-dev`](https://openqnx.github.io/oss/package/x86_64/python3-maturin-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/python3-maturin-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add python3-maturin-dev` (dependencies come along); one version: `apk add python3-maturin-dev=<version>` | `apk del python3-maturin-dev` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install python3-maturin-dev` (dependencies first) | `oss-get remove python3-maturin-dev` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-python3-maturin && /usr/local/bin/qnx-port-tests/test_python3_maturin    # its on-target test, from tests-8.0.6-<arch>-p
apk del python3-maturin-dev qnx-test-python3-maturin
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/python3-maturin-dev.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/python3-maturin-dev.list
rm var/lib/manual/python3-maturin-dev.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild python3-maturin` performs exactly the same steps (2–5) in one command.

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
./scripts/qnxbuild rust
```

### 2. Get the upstream source

```bash
URL=https://files.pythonhosted.org/packages/98/53/4427f05786a3c7bc83b7bad8ee4ddad0895cd10eb048908673b61318cd24/maturin-1.17.3.tar.gz
mkdir -p dist src/python3-maturin
curl -fL -o dist/$(basename $URL) $URL
echo "0c3eb43b2bdabbb9b2038730b7c0a6ceb1f476c396a9321aa96efa5e41067669  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/python3-maturin --strip-components=1
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/python3-maturin < ports/python3-maturin/patches/0001-qnx-target.patch
```

**[`0001-qnx-target.patch`](patches/0001-qnx-target.patch)** — Build wheels for QNX 8 (target_os "qnx").

> maturin maps the operating system of the Rust target, as target-lexicon
> parses it, to its own list and stops at any other ("The operating system
> Qnx is not supported"). With target-lexicon taught "qnx" (this port's
> crate-patches/target-lexicon-0.13.6-qnx.patch), QNX 8 is added: a Unix
> system with x86_64 and aarch64 (Rust targets x86_64-pc-qnx and
> aarch64-unknown-qnx), Python's name for it is "qnx" (platform.system() is
> "QNX"). The extension module suffix and the platform tag come from the
> target's sysconfig data and _PYTHON_HOST_PLATFORM when cross compiling, as
> for the other systems maturin knows no fixed suffix for.
>
> The QNX port of maturin (github.com/qnx-ports/maturin, tag qnx-1.16.0_p0)
> makes the same change. (Until ports/rust 1.90, whose QNX 8 targets said
> target_os "nto", this mapped target-lexicon's "nto".)

Touches: `src/target/mod.rs` · Upstream status: Pending

More QNX changes, outside the main source tree:

- [`crate-patches/`](crate-patches/) — 1 patches for Rust crates the build uses, each applied to the released crate at the version Cargo.lock pins

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/python3-maturin; B=build/$QNX_ARCH/python3-maturin; mkdir -p $B
```

```bash
do_patch() { qnx_pyrust_crates "$SRCROOT"; }
```

```bash
do_configure() { :; }
```

```bash
do_build() {
  _maturin_have && return 0
  cd "$S" && env -u CC -u CXX -u CFLAGS -u CXXFLAGS -u LDFLAGS -u CPPFLAGS \
    -u PKG_CONFIG_LIBDIR -u PKG_CONFIG_SYSROOT_DIR -u PKG_CONFIG_PATH \
    PATH="$WS/hosttools/rust/bin:$PATH" \
    cargo build --release --no-default-features --target-dir "$B/target"
}
```

```bash
do_install() {
  _maturin_have || { install -Dm755 "$B/target/release/maturin" "$MATURIN_HOME/bin/maturin" && _maturin_stamp > "$MATURIN_HOME/.built-with"; } || return 1
  "$MATURIN_HOME/bin/maturin" --version || return 1
  install -d "$STAGE$PREFIX/share/doc/maturin-qnx"
  echo "maturin $VERSION with the QNX 8 targets: build-host tool in hosttools/maturin (Rust extension modules for x86_64-pc-qnx, aarch64-unknown-qnx)." \
    > "$STAGE$PREFIX/share/doc/maturin-qnx/README"
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- maturin: builds and packs Rust crates with PyO3 (or cffi) bindings, and Rust programs, as Python wheels. Here it is the build machine's tool that the Rust extension modules (python3-jiter, python3-pydantic-core, python3-safetensors, python3-cryptography) are cross built with (scripts/lib/pyrust.sh): patches/ adds the QNX target, and target-lexicon, which maturin and PyO3 parse the target with, is patched to know it (crate-patches/). It is a build-host tool, like ports/rust: built once, for the build machine, into hosttools/maturin. The staging tree only gets a note. maturin for QNX itself (to build extensions on a QNX machine) is not built yet: its crates need QNX changes this port does not have (platform-info: QNX's utsname has no domainname; fs4: no allocate() for QNX; libc held at 0.2.186 conflicts with cargo-zigbuild's ^0.2.189).
- target-lexicon held at 0.13.6 and patched (see scripts/lib/pyrust.sh). The build machine's libc crate is not held back: this is a Linux program.
- Without the default features: no upload to PyPI (TLS, keyring), no zig or xwin cross compilation, no SBOM and no auditwheel (Linux wheels only); the build, sdist and pep517 commands stay. Compiled for the build machine: the QNX compiler settings of the build environment are kept away from it. hosttools/maturin is kept while it is this version built by this hosttools/rust (the QNX target names follow the toolchain's: a maturin made for ports/rust 1.90 knows only target_os "nto"); otherwise rebuilt.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH python3-maturin`.

### 5. What it installs

1 files under `/usr/local`.

The complete list is `stage/<arch>/.manifest/python3-maturin` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa python3-maturin
ls dists/8.0/*/ | grep '^python3-maturin-'
```

This writes `python3-maturin-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add python3-maturin
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/python3-maturin-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/python3-maturin-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_python3_maturin`](../../tests/src/) links python3-maturin the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-python3-maturin`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-p`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-python3-maturin
/usr/local/bin/qnx-port-tests/test_python3_maturin
```

```
== python3-maturin ==
  ok   ...
PASS python3-maturin
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_python3_maturin` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_python3_maturin`](../../tests/src/) -- a program linked against python3-maturin the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - the note names maturin …
   - the note names both QNX targets (x86_64-pc-qnx, aarch64-unknown-qnx)
   - this Python loads … extension modules
   - …: one dist-info (…)
   - …: WHEEL Generator maturin (…), Wheel-Version 1.0, not purelib
   - …: wheel tag … (…)
   - …: RECORD: … files present with their sizes, … with their SHA-256, … extension module(s) for …
   - … imports from site-packages
   - jiter partial JSON: [1, 2, 3
   - rpds.HashTrieMap.insert returns a new map, the old one unchanged
   - rpds.List.push_front
   - caio._native ThreadContext: write 7 bytes at offset 3

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-maturin 1.16.0-r0 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/python3-maturin-1.16.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-maturin 1.16.0-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/aarch64le/python3-maturin-1.16.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-maturin 1.16.0-r1 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/python3-maturin-1.16.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-maturin 1.17.0-r0 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/aarch64le/python3-maturin-1.17.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-maturin 1.17.1-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/python3-maturin-1.17.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-maturin 1.17.3-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/aarch64le/python3-maturin-1.17.3-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-maturin 1.16.0-r0 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/python3-maturin-1.16.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-maturin 1.16.0-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/x86_64/python3-maturin-1.16.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-maturin 1.16.0-r1 | ✅ PASS | 2026-12-23 | [log](../../tests/logs/8.0.6/x86_64/python3-maturin-1.16.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-maturin 1.17.0-r0 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/x86_64/python3-maturin-1.17.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-maturin 1.17.1-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/python3-maturin-1.17.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-maturin 1.17.3-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/python3-maturin-1.17.3-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.17.3**. Kept from earlier: `1.16.0` ([recipe and patches](versions/1.16.0/)), `1.17.0` ([recipe and patches](versions/1.17.0/)), `1.17.1` ([recipe and patches](versions/1.17.1/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add python3-maturin=<version>`), sources in `ported/python3-maturin/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates python3-maturin`; port one with `scripts/port-update python3-maturin`.

<details><summary>recipe.sh</summary>

```bash
# maturin: builds and packs Rust crates with PyO3 (or cffi) bindings, and
# Rust programs, as Python wheels. Here it is the build machine's tool that
# the Rust extension modules (python3-jiter, python3-pydantic-core,
# python3-safetensors, python3-cryptography) are cross built with
# (scripts/lib/pyrust.sh): patches/ adds the QNX target, and target-lexicon,
# which maturin and PyO3 parse the target with, is patched to know it
# (crate-patches/).
# It is a build-host tool, like ports/rust: built once, for the build
# machine, into hosttools/maturin. The staging tree only gets a note.
# maturin for QNX itself (to build extensions on a QNX machine) is not built
# yet: its crates need QNX changes this port does not have (platform-info:
# QNX's utsname has no domainname; fs4: no allocate() for QNX; libc held
# at 0.2.186 conflicts with cargo-zigbuild's ^0.2.189).
VERSION=1.17.3
TARBALL=https://files.pythonhosted.org/packages/98/53/4427f05786a3c7bc83b7bad8ee4ddad0895cd10eb048908673b61318cd24/maturin-1.17.3.tar.gz
SHA256=0c3eb43b2bdabbb9b2038730b7c0a6ceb1f476c396a9321aa96efa5e41067669
DEPS="rust"
BUILDSYS=custom
source "$WS/scripts/lib/pyrust.sh"
MATURIN_HOME="$WS/hosttools/maturin"
# target-lexicon held at 0.13.6 and patched (see scripts/lib/pyrust.sh). The
# build machine's libc crate is not held back: this is a Linux program.
PYRUST_CRATES="target-lexicon|0.13.6|8c447be3a2abfa84b2d91680c56600bd6b2873866de27b36ec911be705e291da"
do_patch() { qnx_pyrust_crates "$SRCROOT"; }
do_configure() { :; }
# Without the default features: no upload to PyPI (TLS, keyring), no zig or
# xwin cross compilation, no SBOM and no auditwheel (Linux wheels only); the
# build, sdist and pep517 commands stay. Compiled for the build machine:
# the QNX compiler settings of the build environment are kept away from it.
# hosttools/maturin is kept while it is this version built by this
# hosttools/rust (the QNX target names follow the toolchain's: a maturin
# made for ports/rust 1.90 knows only target_os "nto"); otherwise rebuilt.
_maturin_stamp() { echo "$VERSION $("$WS/hosttools/rust/bin/rustc" --version 2>/dev/null)"; }
_maturin_have() { [ -x "$MATURIN_HOME/bin/maturin" ] && [ "$(cat "$MATURIN_HOME/.built-with" 2>/dev/null)" = "$(_maturin_stamp)" ]; }
do_build() {
  _maturin_have && return 0
  cd "$S" && env -u CC -u CXX -u CFLAGS -u CXXFLAGS -u LDFLAGS -u CPPFLAGS \
    -u PKG_CONFIG_LIBDIR -u PKG_CONFIG_SYSROOT_DIR -u PKG_CONFIG_PATH \
    PATH="$WS/hosttools/rust/bin:$PATH" \
    cargo build --release --no-default-features --target-dir "$B/target"
}
do_install() {
  _maturin_have || { install -Dm755 "$B/target/release/maturin" "$MATURIN_HOME/bin/maturin" && _maturin_stamp > "$MATURIN_HOME/.built-with"; } || return 1
  "$MATURIN_HOME/bin/maturin" --version || return 1
  install -d "$STAGE$PREFIX/share/doc/maturin-qnx"
  echo "maturin $VERSION with the QNX 8 targets: build-host tool in hosttools/maturin (Rust extension modules for x86_64-pc-qnx, aarch64-unknown-qnx)." \
    > "$STAGE$PREFIX/share/doc/maturin-qnx/README"
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
