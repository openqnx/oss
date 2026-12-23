# rust 1.100.1

> Rust cross toolchain: rustc and cargo for the host, std for the targets

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://static.rust-lang.org/dist/rustc-1.100.1-src.tar.xz |
| SHA-256 | `0478d9d8c0e462dfc51bc277c77dab80de8f93d83a39ad8f258bf92e6678a5ad` |
| Build system | custom (see recipe) |
| QNX patches | 1 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_rust`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `rust-dev` -- header-only: there is no run-time package, the -dev package is the whole component (headers, pkg-config/CMake files).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`rust-dev`](https://openqnx.github.io/oss/package/x86_64/rust-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/rust-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add rust-dev` (dependencies come along); one version: `apk add rust-dev=<version>` | `apk del rust-dev` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install rust-dev` (dependencies first) | `oss-get remove rust-dev` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-rust && /usr/local/bin/qnx-port-tests/test_rust    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del rust-dev qnx-test-rust
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/rust-dev.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/rust-dev.list
rm var/lib/manual/rust-dev.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild rust` performs exactly the same steps (2–5) in one command.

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
URL=https://static.rust-lang.org/dist/rustc-1.100.1-src.tar.xz
mkdir -p dist src/rust
curl -fL -o dist/$(basename $URL) $URL
echo "0478d9d8c0e462dfc51bc277c77dab80de8f93d83a39ad8f258bf92e6678a5ad  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/rust --strip-components=1
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/rust < ports/rust/patches/0001-qnx8-file-lock-flock.patch
```

**[`0001-qnx8-file-lock-flock.patch`](patches/0001-qnx8-file-lock-flock.patch)** — Let File::lock() and its relatives use flock() on QNX 8.

> Rust 1.100's standard library implements File::lock, lock_shared,
> try_lock, try_lock_shared and unlock with flock() on a list of
> operating systems; target_os = "qnx" (QNX SDP 8.0, the targets
> x86_64-pc-qnx and aarch64-unknown-qnx) is not on it, so on QNX all five
> return ErrorKind::Unsupported ("lock() not supported"). QNX 8's libc has
> flock() with LOCK_SH, LOCK_EX, LOCK_NB and LOCK_UN, and the libc crate
> declares them for QNX; this adds "qnx" to the five lists.
>
> The same change as the QNX port of Rust carries (github.com/qnx-ports/rust,
> branch qnx-1.99.1, commit cb60d81 "add selfhosted qnx support",
> library/std/src/sys/fs/unix.rs). The other QNX changes of that branch are
> for running rustc on QNX itself and are not needed for this cross build.
> The 1.90.0 patch (from qnx-ports qnx-1.90.0) is dropped. Its backtrace
> change is upstream now (the __my_thread_exit frame check is limited to
> target_env nto70/nto71). Its process change made QNX 8 call fork() and
> posix_spawnp() without the retry loop QNX 7 needs on EBADF; upstream keeps
> that loop for target_os "qnx" (it only acts when EBADF comes back), and
> qnx-ports' own qnx-1.99.1 branch no longer changes it either.

Touches: `library/std/src/sys/fs/unix.rs` · Upstream status: Pending

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/rust; B=build/$QNX_ARCH/rust; mkdir -p $B
```

```bash
do_configure() {
  _rust_have && return 0
  # another version (or a partial install): replaced, not mixed with this one
  [ -e "$RUST_HOME" ] && { echo "-- replacing hosttools/rust ($("$RUST_HOME/bin/rustc" --version 2>/dev/null || echo incomplete))"; rm -rf "$RUST_HOME"; }
  cat > "$S/bootstrap.toml" <<TOML
change-id = "ignore"
[llvm]
download-ci-llvm = false
[build]
target = ['x86_64-unknown-linux-gnu', 'x86_64-pc-qnx', 'aarch64-unknown-qnx']
docs = false
extended = true
tools = ['cargo', 'rustfmt', 'clippy', 'src']
build-dir = "$B/build"
[target.x86_64-pc-qnx]
cc = 'qcc'
cxx = 'q++'
ar = 'ntox86_64-ar'
[target.aarch64-unknown-qnx]
cc = 'qcc'
cxx = 'q++'
ar = 'ntoaarch64-ar'
[install]
prefix = "$RUST_HOME"
sysconfdir = "etc"
TOML
}
```

```bash
do_build() {
  _rust_have && return 0
  # QNX_TARGET must be the real SDP target tree here: the std build links
  # against it with qcc directly, not through this workspace's link sysroot.
  # The compiler itself is a build-host program: keep pkg-config away from the
  # QNX staging tree (host crates would otherwise link QNX libraries).
  cd "$S" && _rust_env python3 x.py build -j"$(nproc)"
}
```

```bash
do_install() {
  _rust_have || { cd "$S" && _rust_env python3 x.py install; } || return 1
  _rust_have || { echo "hosttools/rust: rustc $VERSION with both QNX targets not installed"; return 1; }
  install -d "$STAGE$PREFIX/share/doc/rust-qnx"
  echo "Rust $VERSION for QNX: host toolchain in hosttools/rust (targets x86_64-pc-qnx, aarch64-unknown-qnx)." \
    > "$STAGE$PREFIX/share/doc/rust-qnx/README"
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- The Rust toolchain itself: rustc and cargo for the build host, with the standard library for both QNX 8 targets (x86_64-pc-qnx, aarch64-unknown-qnx). Upstream supports these targets at Tier 3, so it ships no prebuilt std for them -- the compiler is built here. Upstream now names QNX SDP 8.0 target_os = "qnx", with these two triples (the 1.90 names x86_64-pc-nto-qnx800 / aarch64-unknown-nto-qnx800, target_os "nto" + target_env "nto80", are gone); the libc crate knows "qnx" from 0.2.187. patches/ holds the std change of qnx-ports/rust qnx-1.99.1 that the cross build needs (File::lock via flock()). It is a build-host tool: it installs into hosttools/rust (once, for both architectures), and the Rust components (scripts/lib/rust.sh) build with it. A hosttools/rust of another version is replaced. The staging tree only gets a note saying where the toolchain is.
- installed: this version, with the standard library of both QNX targets
- qcc picks its target with -V; given none it compiles for x86_64, and compiler-rt's aarch64 sources then stop with "intended only for aarch64-based targets". The cc crate reads per-target flags from these (the settings the Rust book's nto-qnx page gives).

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH rust`.

### 5. What it installs

1 files under `/usr/local`.

The complete list is `stage/<arch>/.manifest/rust` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa rust
ls dists/8.0/*/ | grep '^rust-'
```

This writes `rust-<ver>-r0.tar.gz` (run time) and `rust-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add rust
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/rust-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/rust-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_rust`](../../tests/src/) links rust the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-rust`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-rust
/usr/local/bin/qnx-port-tests/test_rust
```

```
== rust ==
  ok   ...
PASS rust
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_rust` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_rust`](../../tests/src/) -- a program linked against rust the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - share/doc/rust-qnx/README: Rust 1.100, both QNX targets
   - key expressions parsed
   - robot/*/sensor/** includes .../temp/0, not robot/arm/motor
   - robot/** intersects and includes
   - canonize a/**/**/b -> a/**/b
   - a//b rejected
   - join fleet/7 + odom
   - -> fleet/7/odom
   - double round trip
   - uint64 round trip, 8 bytes
   - UTF-8 string round trip
   - z_random_u32: OS random source
   - z_sleep_ms / monotonic clock
   - session opened (peer, TCP listener on 127.0.0.1)
   - session id
   - session timestamp agrees with the system clock (NTP64, Unix epoch)
   - queryable declared
   - query sent
   - queryable answered on a runtime thread: sum 1..100 = 5050

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | rust 1.90.0-r0 | ✅ PASS | 2026-10-31 | [log](../../tests/logs/aarch64le/rust-1.90.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | rust 1.90.0-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/rust-1.90.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | rust 1.90.0-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/aarch64le/rust-1.90.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | rust 1.90.0-r1 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/rust-1.90.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | rust 1.100.1-r0 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/rust-1.100.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | rust 1.90.0-r0 | ✅ PASS | 2026-10-31 | [log](../../tests/logs/x86_64/rust-1.90.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | rust 1.90.0-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/rust-1.90.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | rust 1.90.0-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/x86_64/rust-1.90.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | rust 1.90.0-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/rust-1.90.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | rust 1.100.1-r0 | ✅ PASS | 2026-12-23 | [log](../../tests/logs/8.0.6/x86_64/rust-1.100.1-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.100.1**. Kept from earlier: `1.90.0` ([recipe and patches](versions/1.90.0/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add rust=<version>`), sources in `ported/rust/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates rust`; port one with `scripts/port-update rust`.

<details><summary>recipe.sh</summary>

```bash
VERSION=1.100.1
TARBALL=https://static.rust-lang.org/dist/rustc-1.100.1-src.tar.xz
SHA256=0478d9d8c0e462dfc51bc277c77dab80de8f93d83a39ad8f258bf92e6678a5ad
BUILDSYS=custom
# The Rust toolchain itself: rustc and cargo for the build host, with the
# standard library for both QNX 8 targets (x86_64-pc-qnx,
# aarch64-unknown-qnx). Upstream supports these targets at Tier 3, so it
# ships no prebuilt std for them -- the compiler is built here.
# Upstream now names QNX SDP 8.0 target_os = "qnx", with these two
# triples (the 1.90 names x86_64-pc-nto-qnx800 / aarch64-unknown-nto-qnx800,
# target_os "nto" + target_env "nto80", are gone); the libc crate knows
# "qnx" from 0.2.187. patches/ holds the std change of qnx-ports/rust
# qnx-1.99.1 that the cross build needs (File::lock via flock()).
#
# It is a build-host tool: it installs into hosttools/rust (once, for both
# architectures), and the Rust components (scripts/lib/rust.sh) build with
# it. A hosttools/rust of another version is replaced. The staging tree only
# gets a note saying where the toolchain is.
RUST_HOME="$WS/hosttools/rust"
RUST_TARGETS="x86_64-pc-qnx aarch64-unknown-qnx"
# installed: this version, with the standard library of both QNX targets
_rust_have() {
  local t
  "$RUST_HOME/bin/rustc" --version 2>/dev/null | grep -q "^rustc $VERSION " || return 1
  for t in $RUST_TARGETS; do [ -d "$RUST_HOME/lib/rustlib/$t/lib" ] || return 1; done
}
do_configure() {
  _rust_have && return 0
  # another version (or a partial install): replaced, not mixed with this one
  [ -e "$RUST_HOME" ] && { echo "-- replacing hosttools/rust ($("$RUST_HOME/bin/rustc" --version 2>/dev/null || echo incomplete))"; rm -rf "$RUST_HOME"; }
  cat > "$S/bootstrap.toml" <<TOML
change-id = "ignore"
[llvm]
download-ci-llvm = false
[build]
target = ['x86_64-unknown-linux-gnu', 'x86_64-pc-qnx', 'aarch64-unknown-qnx']
docs = false
extended = true
tools = ['cargo', 'rustfmt', 'clippy', 'src']
build-dir = "$B/build"
[target.x86_64-pc-qnx]
cc = 'qcc'
cxx = 'q++'
ar = 'ntox86_64-ar'
[target.aarch64-unknown-qnx]
cc = 'qcc'
cxx = 'q++'
ar = 'ntoaarch64-ar'
[install]
prefix = "$RUST_HOME"
sysconfdir = "etc"
TOML
}
# qcc picks its target with -V; given none it compiles for x86_64, and
# compiler-rt's aarch64 sources then stop with "intended only for
# aarch64-based targets". The cc crate reads per-target flags from these
# (the settings the Rust book's nto-qnx page gives).
_rust_env() {
  env -u PKG_CONFIG_LIBDIR -u PKG_CONFIG_SYSROOT_DIR -u PKG_CONFIG_PATH QNX_TARGET="$QNX_TARGET_SDP" \
    CFLAGS_aarch64_unknown_qnx=-Vgcc_ntoaarch64le_cxx CXXFLAGS_aarch64_unknown_qnx=-Vgcc_ntoaarch64le_cxx \
    CFLAGS_x86_64_pc_qnx=-Vgcc_ntox86_64_cxx CXXFLAGS_x86_64_pc_qnx=-Vgcc_ntox86_64_cxx "$@"
}
do_build() {
  _rust_have && return 0
  # QNX_TARGET must be the real SDP target tree here: the std build links
  # against it with qcc directly, not through this workspace's link sysroot.
  # The compiler itself is a build-host program: keep pkg-config away from the
  # QNX staging tree (host crates would otherwise link QNX libraries).
  cd "$S" && _rust_env python3 x.py build -j"$(nproc)"
}
do_install() {
  _rust_have || { cd "$S" && _rust_env python3 x.py install; } || return 1
  _rust_have || { echo "hosttools/rust: rustc $VERSION with both QNX targets not installed"; return 1; }
  install -d "$STAGE$PREFIX/share/doc/rust-qnx"
  echo "Rust $VERSION for QNX: host toolchain in hosttools/rust (targets x86_64-pc-qnx, aarch64-unknown-qnx)." \
    > "$STAGE$PREFIX/share/doc/rust-qnx/README"
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
