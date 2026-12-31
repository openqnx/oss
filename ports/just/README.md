# just 1.60.0

> Command runner for project-specific recipes

**🟡 Runtime-standalone** — Needs other components **to build** (listed below), but what it installs runs on the target **on its own**.

| | |
|---|---|
| Upstream | https://github.com/casey/just.git (tag `1.60.0`) |
| Build system | custom (see recipe) |
| QNX patches | 1 |
| Build dependencies | [`rust`](../rust/) |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_just`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `just` (programs, shared libraries, run-time data) and `just-dev` (headers, pkg-config/CMake files, static libraries; needs `just`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`just`](https://openqnx.github.io/oss/package/x86_64/just.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/just.html)) · [`just-dev`](https://openqnx.github.io/oss/package/x86_64/just-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/just-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add just` (dependencies come along); one version: `apk add just=<version>` | `apk del just` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install just` (dependencies first) | `oss-get remove just` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`just-dev` the same way, by its own name (`apk add just-dev`, `oss-get install just-dev`, by hand with its own file and list `just-dev.list`); remove it before `just`, which it needs.

```sh
# on the QNX target, as root
apk add just just-dev
apk add qnx-test-just && /usr/local/bin/qnx-port-tests/test_just    # its on-target test, from tests-8.0.6-<arch>
apk del just just-dev qnx-test-just
```

By hand (B-2), from the release `packages-8.0.6-<arch>`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/just.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/just.list
rm var/lib/manual/just.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild just` performs exactly the same steps (2–5) in one command.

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
git clone --depth 1 -b 1.60.0 --recurse-submodules --shallow-submodules \
    https://github.com/casey/just.git src/just
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/just < ports/just/patches/0001-no-sa-restart.patch
```

**[`0001-no-sa-restart.patch`](patches/0001-no-sa-restart.patch)** — QNX has no SA_RESTART. The calls that a signal can interrupt here (waiting for

> a child, reading the signal pipe) go through the standard library, which
> repeats them on EINTR.

Touches: `src/signals.rs`

More QNX changes, outside the main source tree:

- [`crate-patches/`](crate-patches/) — 3 patches for Rust crates the build uses, each applied to the released crate at the version Cargo.lock pins

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/just; B=build/$QNX_ARCH/just; mkdir -p $B
```

```bash
do_patch() { cargo_cli_patch; }
```

```bash
do_configure() { :; }
```

```bash
do_build() { cargo_cli_build && cargo_cli_host; }
```

```bash
do_install() {
  local D="$STAGE$PREFIX"
  install -Dm755 "$(cargo_cli_bin just)" "$D/bin/just"
  install -d "$D/share/man/man1" "$D/share/doc/just"
  "$B/host/debug/just" --man > "$D/share/man/man1/just.1" || return 1
  install -Dm644 "$S/completions/just.bash" "$D/share/bash-completion/completions/just"
  install -Dm644 "$S/completions/just.fish" "$D/share/fish/vendor_completions.d/just.fish"
  install -Dm644 "$S/completions/just.zsh" "$D/share/zsh/site-functions/_just"
  install -m644 "$S/README.md" "$S/GRAMMAR.md" "$S/CHANGELOG.md" "$S/LICENSE" "$D/share/doc/just/"
  cargo_cli_licenses
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- just: runs commands kept in a justfile (recipes with arguments, dependencies, variables, string and path functions, modules, settings). One program without run-time dependencies; recipe lines run through sh, or the shell the justfile sets. Rust, built with the QNX-enabled toolchain of ports/rust; cargo fetches the crates Cargo.lock pins (files/cargo-cli.sh). License: CC0-1.0 (public domain dedication).
- nix: no QNX support in the released crate (error numbers, signals, passwd) memmap2 (hashing files with blake3): QNX has posix_madvise(), not madvise()
- A second just, for the build machine, prints the manual page (just --man).

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH just`.

### 5. What it installs

10 files under `/usr/local`, 1 programs.

```
/usr/local/bin/just
```

The complete list is `stage/<arch>/.manifest/just` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa just
ls dists/8.0/*/ | grep '^just-'
```

This writes `just-<ver>-r0.tar.gz` (run time) and `just-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add just
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/just-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/just-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_just`](../../tests/src/) links just the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-just`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-just
/usr/local/bin/qnx-port-tests/test_just
```

```
== just ==
  ok   ...
PASS just
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_just` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_just`](../../tests/src/) -- a program linked against just the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - --version: …
   - its libraries load (ldd)
   - --help prints its help
   - the exit status of a failing recipe (7)
   - --list shows the recipe with its comment
   - --dry-run prints the command
   - a syntax error is reported

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | just 1.60.0-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/aarch64le/just-1.60.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | just 1.60.0-r0 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/just-1.60.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | just 1.60.0-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/just-1.60.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | just 1.60.0-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/just-1.60.0-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.60.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add just=<version>`), sources in `ported/just/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates just`; port one with `scripts/port-update just`.

<details><summary>recipe.sh</summary>

```bash
# just: runs commands kept in a justfile (recipes with arguments,
# dependencies, variables, string and path functions, modules, settings).
# One program without run-time dependencies; recipe lines run through sh, or
# the shell the justfile sets.
# Rust, built with the QNX-enabled toolchain of ports/rust; cargo fetches the
# crates Cargo.lock pins (files/cargo-cli.sh).
# License: CC0-1.0 (public domain dedication).
VERSION=1.60.0; GIT=https://github.com/casey/just.git; REF=1.60.0
COMMIT=debd90f78f42da6b74bfd405435ed4c9fe5d84dd
DEPS="rust"
BUILDSYS=custom
# nix: no QNX support in the released crate (error numbers, signals, passwd)
# memmap2 (hashing files with blake3): QNX has posix_madvise(), not madvise()
CRATE_PATCHES="nix|0.32.0|77730ed34f01f4990cb2ea67fec715ecebc6fab9a6396cf83c5529b13f581bdc
memmap2|0.9.12|6b0ca1155a9ecc25aa12e8313a119f32edf0255fea2f44839c4ac0a12b2ac157"
CARGO_SELECT=(--package just --bin just)
source "$RECIPE_DIR/just/files/cargo-cli.sh"
do_patch() { cargo_cli_patch; }
do_configure() { :; }
# A second just, for the build machine, prints the manual page (just --man).
do_build() { cargo_cli_build && cargo_cli_host; }
do_install() {
  local D="$STAGE$PREFIX"
  install -Dm755 "$(cargo_cli_bin just)" "$D/bin/just"
  install -d "$D/share/man/man1" "$D/share/doc/just"
  "$B/host/debug/just" --man > "$D/share/man/man1/just.1" || return 1
  install -Dm644 "$S/completions/just.bash" "$D/share/bash-completion/completions/just"
  install -Dm644 "$S/completions/just.fish" "$D/share/fish/vendor_completions.d/just.fish"
  install -Dm644 "$S/completions/just.zsh" "$D/share/zsh/site-functions/_just"
  install -m644 "$S/README.md" "$S/GRAMMAR.md" "$S/CHANGELOG.md" "$S/LICENSE" "$D/share/doc/just/"
  cargo_cli_licenses
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
