# ruff 0.17.8

> An extremely fast Python linter and code formatter, written in Rust (ruff)

**🟡 Runtime-standalone** — Needs other components **to build** (listed below), but what it installs runs on the target **on its own**.

| | |
|---|---|
| Upstream | https://github.com/astral-sh/ruff.git (tag `0.17.8`) |
| Build system | custom (see recipe) |
| QNX patches | 1 |
| Build dependencies | [`rust`](../rust/) |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_ruff`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `ruff` (programs, shared libraries, run-time data) and `ruff-dev` (headers, pkg-config/CMake files, static libraries; needs `ruff`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`ruff`](https://openqnx.github.io/oss/package/x86_64/ruff.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/ruff.html)) · [`ruff-dev`](https://openqnx.github.io/oss/package/x86_64/ruff-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/ruff-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add ruff` (dependencies come along); one version: `apk add ruff=<version>` | `apk del ruff` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install ruff` (dependencies first) | `oss-get remove ruff` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`ruff-dev` the same way, by its own name (`apk add ruff-dev`, `oss-get install ruff-dev`, by hand with its own file and list `ruff-dev.list`); remove it before `ruff`, which it needs.

```sh
# on the QNX target, as root
apk add ruff ruff-dev
apk add qnx-test-ruff && /usr/local/bin/qnx-port-tests/test_ruff    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del ruff ruff-dev qnx-test-ruff
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/ruff.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/ruff.list
rm var/lib/manual/ruff.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild ruff` performs exactly the same steps (2–5) in one command.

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
git clone --depth 1 -b 0.17.8 --recurse-submodules --shallow-submodules \
    https://github.com/astral-sh/ruff.git src/ruff
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/ruff < ports/ruff/patches/0001-qnx-no-jemalloc-no-clearscreen.patch
```

**[`0001-qnx-no-jemalloc-no-clearscreen.patch`](patches/0001-qnx-no-jemalloc-no-clearscreen.patch)** — ruff: build for QNX without jemalloc and without the clearscreen crate

> Two dependencies of the ruff program do not build for QNX:
>
> - The global allocator is replaced with jemalloc on every 64-bit target
>   except a few named ones. jemalloc (tikv-jemalloc-sys builds the C library
>   with its own configure script) has no QNX support: QNX is added to the
>   targets that keep the allocator of the C library.
>
> - "ruff check --watch" clears the terminal with the clearscreen crate,
>   which needs the nix crate. nix has no QNX support (no errno table for
>   the target: "unresolved import self::consts"). On QNX the dependency is
>   left out and the screen is cleared with the ANSI sequences for cursor
>   home, erase display and erase scroll-back.

Touches: `crates/ruff/Cargo.toml`, `crates/ruff/src/main.rs`, `crates/ruff/src/printer.rs` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/ruff; B=build/$QNX_ARCH/ruff; mkdir -p $B
```

```bash
do_patch() {
  # crates that know QNX 8 only as target_os "nto" (scripts/lib/rust.sh)
  qnx_rust_widen_nto "$SRCROOT"
}
```

```bash
do_configure() { :; }
```

```bash
do_build() {
  local t T ch
  t=$(qnx_rust_triple); T=$(echo "$t" | tr 'a-z-' 'A-Z_'); ch=${CARGO_HOME:-$HOME/.cargo}
  cd "$S" && qnx_rust_env env \
    "CARGO_TARGET_${T}_RUSTFLAGS=-C link-arg=-V$QCC_TARGET --remap-path-prefix=$ch=/cargo --remap-path-prefix=$WS=/oss" \
    CARGO_PROFILE_RELEASE_DEBUG=0 CARGO_PROFILE_RELEASE_STRIP=symbols \
    cargo build --release --target "$t" --target-dir "$B/target" -p ruff --bin ruff
}
```

```bash
do_install() {
  install -Dm755 "$B/target/$(qnx_rust_triple)/release/ruff" "$STAGE$PREFIX/bin/ruff"
  install -d "$STAGE$PREFIX/share/doc/ruff"
  install -m644 "$S/README.md" "$S/LICENSE" "$STAGE$PREFIX/share/doc/ruff/"
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- Ruff: a Python linter and code formatter written in Rust ("ruff check", "ruff format", "ruff rule", "ruff server" for editors over the language server protocol). One program without run-time dependencies; it reads pyproject.toml / ruff.toml. Rust, built with the QNX-enabled toolchain of ports/rust (scripts/lib/rust.sh); cargo fetches the crates Cargo.lock pins (libc 0.2.191 knows QNX 8 as target_os = "qnx"). 0.17.8 declares rust-version 1.98 (ports/rust is 1.100.1). Only the "ruff" program of the workspace is built (the same repository also holds the "ty" type checker, which has its own releases). Upstream's release profile (fat LTO) is kept. The jemalloc allocator and the clearscreen crate are not used on QNX (patches/0001).
- Stripped, without debug information. The panic messages of the crates name their source files: the cargo home and this workspace are mapped to fixed names so that the program does not carry the build machine's paths.
- The shell completion files are printed by the program itself ("ruff generate-shell-completion <shell>"), which a cross build cannot run, so none are installed.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH ruff`.

### 5. What it installs

3 files under `/usr/local`, 1 programs.

```
/usr/local/bin/ruff
```

The complete list is `stage/<arch>/.manifest/ruff` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa ruff
ls dists/8.0/*/ | grep '^ruff-'
```

This writes `ruff-<ver>-r0.tar.gz` (run time) and `ruff-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add ruff
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/ruff-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/ruff-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_ruff`](../../tests/src/) links ruff the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-ruff`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-ruff
/usr/local/bin/qnx-port-tests/test_ruff
```

```
== ruff ==
  ok   ...
PASS ruff
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_ruff` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_ruff`](../../tests/src/) -- a program linked against ruff the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`.

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ruff 0.17.8-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/ruff-0.17.8-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ruff 0.17.8-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/ruff-0.17.8-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **0.17.8**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add ruff=<version>`), sources in `ported/ruff/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates ruff`; port one with `scripts/port-update ruff`.

<details><summary>recipe.sh</summary>

```bash
# Ruff: a Python linter and code formatter written in Rust ("ruff check",
# "ruff format", "ruff rule", "ruff server" for editors over the language
# server protocol). One program without run-time dependencies; it reads
# pyproject.toml / ruff.toml.
# Rust, built with the QNX-enabled toolchain of ports/rust
# (scripts/lib/rust.sh); cargo fetches the crates Cargo.lock pins (libc
# 0.2.191 knows QNX 8 as target_os = "qnx"). 0.17.8 declares rust-version
# 1.98 (ports/rust is 1.100.1).
# Only the "ruff" program of the workspace is built (the same repository
# also holds the "ty" type checker, which has its own releases).
# Upstream's release profile (fat LTO) is kept. The jemalloc allocator and
# the clearscreen crate are not used on QNX (patches/0001).
VERSION=0.17.8; GIT=https://github.com/astral-sh/ruff.git; REF=0.17.8
DEPS="rust"
BUILDSYS=custom
source "$WS/scripts/lib/rust.sh"
do_patch() {
  # crates that know QNX 8 only as target_os "nto" (scripts/lib/rust.sh)
  qnx_rust_widen_nto "$SRCROOT"
}
do_configure() { :; }
# Stripped, without debug information. The panic messages of the crates
# name their source files: the cargo home and this workspace are mapped to
# fixed names so that the program does not carry the build machine's paths.
do_build() {
  local t T ch
  t=$(qnx_rust_triple); T=$(echo "$t" | tr 'a-z-' 'A-Z_'); ch=${CARGO_HOME:-$HOME/.cargo}
  cd "$S" && qnx_rust_env env \
    "CARGO_TARGET_${T}_RUSTFLAGS=-C link-arg=-V$QCC_TARGET --remap-path-prefix=$ch=/cargo --remap-path-prefix=$WS=/oss" \
    CARGO_PROFILE_RELEASE_DEBUG=0 CARGO_PROFILE_RELEASE_STRIP=symbols \
    cargo build --release --target "$t" --target-dir "$B/target" -p ruff --bin ruff
}
# The shell completion files are printed by the program itself ("ruff
# generate-shell-completion <shell>"), which a cross build cannot run, so
# none are installed.
do_install() {
  install -Dm755 "$B/target/$(qnx_rust_triple)/release/ruff" "$STAGE$PREFIX/bin/ruff"
  install -d "$STAGE$PREFIX/share/doc/ruff"
  install -m644 "$S/README.md" "$S/LICENSE" "$STAGE$PREFIX/share/doc/ruff/"
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
