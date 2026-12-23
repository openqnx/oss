# ripgrep 16.0.0

> Recursively searches directories for a regex pattern, respecting ignore files (rg)

**🟡 Runtime-standalone** — Needs other components **to build** (listed below), but what it installs runs on the target **on its own**.

| | |
|---|---|
| Upstream | https://github.com/BurntSushi/ripgrep.git (tag `16.0.0`) |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | [`rust`](../rust/) |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_ripgrep`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `ripgrep` (programs, shared libraries, run-time data) and `ripgrep-dev` (headers, pkg-config/CMake files, static libraries; needs `ripgrep`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`ripgrep`](https://openqnx.github.io/oss/package/x86_64/ripgrep.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/ripgrep.html)) · [`ripgrep-dev`](https://openqnx.github.io/oss/package/x86_64/ripgrep-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/ripgrep-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add ripgrep` (dependencies come along); one version: `apk add ripgrep=<version>` | `apk del ripgrep` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install ripgrep` (dependencies first) | `oss-get remove ripgrep` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`ripgrep-dev` the same way, by its own name (`apk add ripgrep-dev`, `oss-get install ripgrep-dev`, by hand with its own file and list `ripgrep-dev.list`); remove it before `ripgrep`, which it needs.

```sh
# on the QNX target, as root
apk add ripgrep ripgrep-dev
apk add qnx-test-ripgrep && /usr/local/bin/qnx-port-tests/test_ripgrep    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del ripgrep ripgrep-dev qnx-test-ripgrep
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/ripgrep.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/ripgrep.list
rm var/lib/manual/ripgrep.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild ripgrep` performs exactly the same steps (2–5) in one command.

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
git clone --depth 1 -b 16.0.0 --recurse-submodules --shallow-submodules \
    https://github.com/BurntSushi/ripgrep.git src/ripgrep
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

More QNX changes, outside the main source tree:

- [`crate-patches/`](crate-patches/) — 1 patches for Rust crates the build uses, each applied to the released crate at the version Cargo.lock pins

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/ripgrep; B=build/$QNX_ARCH/ripgrep; mkdir -p $B
```

```bash
do_patch() {
  local e name ver sum c d p
  printf '\n[patch.crates-io]\n' >> "$SRCROOT/Cargo.toml"
  for e in $RG_CRATE_PATCHES; do
    IFS='|' read -r name ver sum <<<"$e"
    c="$WS/dist/$name-$ver.crate"; d="$SRCROOT/qnx-crates/$name-$ver"
    [ -f "$c" ] || curl -fsSL -o "$c" "https://static.crates.io/crates/$name/$name-$ver.crate" || return 1
    echo "$sum  $c" | sha256sum -c --status || { echo "checksum mismatch: $c"; rm -f "$c"; return 1; }
    mkdir -p "$d" && tar xzf "$c" -C "$d" --strip-components=1 || return 1
    for p in "$RECIPE_DIR/ripgrep/crate-patches/$name-$ver"-*.patch; do
      echo "-- crate patch $(basename "$p")"; patch -p1 -d "$d" < "$p" || return 1
    done
    echo "${name}-${ver//./-} = { package = \"$name\", path = \"$d\" }" >> "$SRCROOT/Cargo.toml"
  done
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
    cargo build --release --target "$t" --target-dir "$B/target"
}
```

```bash
do_install() {
  install -Dm755 "$B/target/$(qnx_rust_triple)/release/rg" "$STAGE$PREFIX/bin/rg"
  install -d "$STAGE$PREFIX/share/doc/ripgrep"
  install -m644 "$S/README.md" "$S/GUIDE.md" "$S/FAQ.md" "$S/CHANGELOG.md" \
    "$S/COPYING" "$S/LICENSE-MIT" "$S/UNLICENSE" "$STAGE$PREFIX/share/doc/ripgrep/"
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- ripgrep (rg): recursive line-oriented search for a regular expression; it skips what .gitignore/.ignore files exclude, hidden files and binary files by default, searches files in parallel, and knows file types (-t), globs (-g), encodings (-E), multi-line matches (-U) and JSON output (--json). Rust, built with the QNX-enabled toolchain of ports/rust (scripts/lib/rust.sh); cargo fetches the crates Cargo.lock pins. 16.0.0 declares rust-version 1.96 (ports/rust is 1.100.1, targets x86_64-pc-qnx / aarch64-unknown-qnx). Its Cargo.lock pins libc 0.2.191, which knows QNX 8 as target_os = "qnx". Default features: the regex crate's engine. The optional PCRE2 engine (-P, feature "pcre2") is not built.
- Crates that need a QNX change (crate-patches/<crate>-<version>-*.patch): the released crate is fetched at the checksum Cargo.lock pins, patched, and cargo is pointed at it with [patch.crates-io], as for zenoh-c. memmap2: QNX has posix_madvise(), not madvise() (the QNX port of ripgrep, github.com/qnx-ports/ripgrep qnx-15.2.0, replaces the same crate; its memmap2 fork has qnx-v0.9.12_p0, the version ripgrep 16 pins).
- The release profile without debug information and stripped (upstream's profile keeps line tables, "debug = 1"). The panic messages of the crates name their source files: the cargo home and this workspace are mapped to fixed names so that the program does not carry the build machine's paths.
- The program and its documents. The manual page and the shell completion files are printed by the program itself ("rg --generate man", "--generate complete-bash|complete-zsh|complete-fish"), which a cross build cannot run, so none are installed.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH ripgrep`.

### 5. What it installs

8 files under `/usr/local`, 1 programs.

```
/usr/local/bin/rg
```

The complete list is `stage/<arch>/.manifest/ripgrep` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa ripgrep
ls dists/8.0/*/ | grep '^ripgrep-'
```

This writes `ripgrep-<ver>-r0.tar.gz` (run time) and `ripgrep-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add ripgrep
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/ripgrep-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/ripgrep-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_ripgrep`](../../tests/src/) links ripgrep the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-ripgrep`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-ripgrep
/usr/local/bin/qnx-port-tests/test_ripgrep
```

```
== ripgrep ==
  ok   ...
PASS ripgrep
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_ripgrep` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_ripgrep`](../../tests/src/) -- a program linked against ripgrep the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - --version: …
   - its libraries load (ldd)
   - exit status 0 with matches
   - no match: exit status 1, nothing printed
   - a pattern that does not parse: exit status 2, 'regex parse error'
   - --type-list: …
   - --json: a match record for line 5 with its text, and a summary
   - --mmap and --no-mmap both count 2
   - a file with NUL bytes: …
   - -a searches it as text: 1 matching line
   - 200 files in 10 directories: 50 contain the word, the same list with -j 1

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ripgrep 15.2.0-r0 | ✅ PASS | 2026-12-11 | [log](../../tests/logs/8.0.6/aarch64le/ripgrep-15.2.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ripgrep 16.0.0-r0 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/ripgrep-16.0.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ripgrep 15.2.0-r0 | ✅ PASS | 2026-12-11 | [log](../../tests/logs/8.0.6/x86_64/ripgrep-15.2.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ripgrep 16.0.0-r0 | ✅ PASS | 2026-12-23 | [log](../../tests/logs/8.0.6/x86_64/ripgrep-16.0.0-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **16.0.0**. Kept from earlier: `15.2.0` ([recipe and patches](versions/15.2.0/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add ripgrep=<version>`), sources in `ported/ripgrep/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates ripgrep`; port one with `scripts/port-update ripgrep`.

<details><summary>recipe.sh</summary>

```bash
# ripgrep (rg): recursive line-oriented search for a regular expression; it
# skips what .gitignore/.ignore files exclude, hidden files and binary files
# by default, searches files in parallel, and knows file types (-t), globs
# (-g), encodings (-E), multi-line matches (-U) and JSON output (--json).
# Rust, built with the QNX-enabled toolchain of ports/rust
# (scripts/lib/rust.sh); cargo fetches the crates Cargo.lock pins.
# 16.0.0 declares rust-version 1.96 (ports/rust is 1.100.1, targets
# x86_64-pc-qnx / aarch64-unknown-qnx). Its Cargo.lock pins libc 0.2.191,
# which knows QNX 8 as target_os = "qnx".
# Default features: the regex crate's engine. The optional PCRE2 engine
# (-P, feature "pcre2") is not built.
VERSION=16.0.0; GIT=https://github.com/BurntSushi/ripgrep.git; REF=16.0.0
DEPS="rust"
BUILDSYS=custom
source "$WS/scripts/lib/rust.sh"
# Crates that need a QNX change (crate-patches/<crate>-<version>-*.patch):
# the released crate is fetched at the checksum Cargo.lock pins, patched, and
# cargo is pointed at it with [patch.crates-io], as for zenoh-c.
# memmap2: QNX has posix_madvise(), not madvise() (the QNX port of ripgrep,
# github.com/qnx-ports/ripgrep qnx-15.2.0, replaces the same crate; its
# memmap2 fork has qnx-v0.9.12_p0, the version ripgrep 16 pins).
RG_CRATE_PATCHES="memmap2|0.9.12|6b0ca1155a9ecc25aa12e8313a119f32edf0255fea2f44839c4ac0a12b2ac157"
do_patch() {
  local e name ver sum c d p
  printf '\n[patch.crates-io]\n' >> "$SRCROOT/Cargo.toml"
  for e in $RG_CRATE_PATCHES; do
    IFS='|' read -r name ver sum <<<"$e"
    c="$WS/dist/$name-$ver.crate"; d="$SRCROOT/qnx-crates/$name-$ver"
    [ -f "$c" ] || curl -fsSL -o "$c" "https://static.crates.io/crates/$name/$name-$ver.crate" || return 1
    echo "$sum  $c" | sha256sum -c --status || { echo "checksum mismatch: $c"; rm -f "$c"; return 1; }
    mkdir -p "$d" && tar xzf "$c" -C "$d" --strip-components=1 || return 1
    for p in "$RECIPE_DIR/ripgrep/crate-patches/$name-$ver"-*.patch; do
      echo "-- crate patch $(basename "$p")"; patch -p1 -d "$d" < "$p" || return 1
    done
    echo "${name}-${ver//./-} = { package = \"$name\", path = \"$d\" }" >> "$SRCROOT/Cargo.toml"
  done
  # crates that know QNX 8 only as target_os "nto" (scripts/lib/rust.sh)
  qnx_rust_widen_nto "$SRCROOT"
}
do_configure() { :; }
# The release profile without debug information and stripped (upstream's
# profile keeps line tables, "debug = 1"). The panic messages of the crates
# name their source files: the cargo home and this workspace are mapped to
# fixed names so that the program does not carry the build machine's paths.
do_build() {
  local t T ch
  t=$(qnx_rust_triple); T=$(echo "$t" | tr 'a-z-' 'A-Z_'); ch=${CARGO_HOME:-$HOME/.cargo}
  cd "$S" && qnx_rust_env env \
    "CARGO_TARGET_${T}_RUSTFLAGS=-C link-arg=-V$QCC_TARGET --remap-path-prefix=$ch=/cargo --remap-path-prefix=$WS=/oss" \
    CARGO_PROFILE_RELEASE_DEBUG=0 CARGO_PROFILE_RELEASE_STRIP=symbols \
    cargo build --release --target "$t" --target-dir "$B/target"
}
# The program and its documents. The manual page and the shell completion
# files are printed by the program itself ("rg --generate man",
# "--generate complete-bash|complete-zsh|complete-fish"), which a cross
# build cannot run, so none are installed.
do_install() {
  install -Dm755 "$B/target/$(qnx_rust_triple)/release/rg" "$STAGE$PREFIX/bin/rg"
  install -d "$STAGE$PREFIX/share/doc/ripgrep"
  install -m644 "$S/README.md" "$S/GUIDE.md" "$S/FAQ.md" "$S/CHANGELOG.md" \
    "$S/COPYING" "$S/LICENSE-MIT" "$S/UNLICENSE" "$STAGE$PREFIX/share/doc/ripgrep/"
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
