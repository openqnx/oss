# hyperfine 2.0.0

> Command-line benchmarking tool

**🟡 Runtime-standalone** — Needs other components **to build** (listed below), but what it installs runs on the target **on its own**.

| | |
|---|---|
| Upstream | https://github.com/sharkdp/hyperfine.git (tag `v2.0.0`) |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | [`rust`](../rust/) |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_hyperfine`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `hyperfine` (programs, shared libraries, run-time data) and `hyperfine-dev` (headers, pkg-config/CMake files, static libraries; needs `hyperfine`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`hyperfine`](https://openqnx.github.io/oss/package/x86_64/hyperfine.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/hyperfine.html)) · [`hyperfine-dev`](https://openqnx.github.io/oss/package/x86_64/hyperfine-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/hyperfine-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add hyperfine` (dependencies come along); one version: `apk add hyperfine=<version>` | `apk del hyperfine` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install hyperfine` (dependencies first) | `oss-get remove hyperfine` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`hyperfine-dev` the same way, by its own name (`apk add hyperfine-dev`, `oss-get install hyperfine-dev`, by hand with its own file and list `hyperfine-dev.list`); remove it before `hyperfine`, which it needs.

```sh
# on the QNX target, as root
apk add hyperfine hyperfine-dev
apk add qnx-test-hyperfine && /usr/local/bin/qnx-port-tests/test_hyperfine    # its on-target test, from tests-8.0.6-<arch>
apk del hyperfine hyperfine-dev qnx-test-hyperfine
```

By hand (B-2), from the release `packages-8.0.6-<arch>`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/hyperfine.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/hyperfine.list
rm var/lib/manual/hyperfine.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild hyperfine` performs exactly the same steps (2–5) in one command.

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
git clone --depth 1 -b v2.0.0 --recurse-submodules --shallow-submodules \
    https://github.com/sharkdp/hyperfine.git src/hyperfine
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

More QNX changes, outside the main source tree:

- [`crate-patches/`](crate-patches/) — 1 patches for Rust crates the build uses, each applied to the released crate at the version Cargo.lock pins

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/hyperfine; B=build/$QNX_ARCH/hyperfine; mkdir -p $B
```

```bash
do_patch() { cargo_cli_patch; }
```

```bash
do_configure() { :; }
```

```bash
do_build() { mkdir -p "$B/completions" && SHELL_COMPLETIONS_DIR="$B/completions" cargo_cli_build; }
```

```bash
do_install() {
  local D="$STAGE$PREFIX"
  install -Dm755 "$(cargo_cli_bin hyperfine)" "$D/bin/hyperfine"
  install -Dm644 "$S/doc/hyperfine.1" "$D/share/man/man1/hyperfine.1"
  install -Dm644 "$B/completions/hyperfine.bash" "$D/share/bash-completion/completions/hyperfine"
  install -Dm644 "$B/completions/hyperfine.fish" "$D/share/fish/vendor_completions.d/hyperfine.fish"
  install -Dm644 "$B/completions/_hyperfine" "$D/share/zsh/site-functions/_hyperfine"
  install -d "$D/share/doc/hyperfine"
  install -m644 "$S/README.md" "$S/CHANGELOG.md" "$S/LICENSE-MIT" "$S/LICENSE-APACHE" "$D/share/doc/hyperfine/"
  cargo_cli_licenses
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- hyperfine: runs commands many times and reports mean, deviation, range, user and system time; warm-up runs, parameter scans, comparison of several commands, export to JSON, CSV, Markdown, AsciiDoc and Org-mode. One program without run-time dependencies. Rust, built with the QNX-enabled toolchain of ports/rust; cargo fetches the crates Cargo.lock pins (files/cargo-cli.sh). Hardware counters (perf events) are Linux only upstream. User and system time come from wait4(), as on the other Unix systems.
- build.rs writes the shell completion files to SHELL_COMPLETIONS_DIR

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH hyperfine`.

### 5. What it installs

10 files under `/usr/local`, 1 programs.

```
/usr/local/bin/hyperfine
```

The complete list is `stage/<arch>/.manifest/hyperfine` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa hyperfine
ls dists/8.0/*/ | grep '^hyperfine-'
```

This writes `hyperfine-<ver>-r0.tar.gz` (run time) and `hyperfine-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add hyperfine
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/hyperfine-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/hyperfine-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_hyperfine`](../../tests/src/) links hyperfine the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-hyperfine`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-hyperfine
/usr/local/bin/qnx-port-tests/test_hyperfine
```

```
== hyperfine ==
  ok   ...
PASS hyperfine
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_hyperfine` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_hyperfine`](../../tests/src/) -- a program linked against hyperfine the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - --version: …
   - its libraries load (ldd)
   - --help prints its help
   - 3 runs of sleep 0.3
   - mean time between 0.29 and 1.0 s: …
   - the JSON export has the result
   - a busy loop has user time: … s
   - a failing command stops the run
   - -i ignores the failure
   - and the CSV has 3 results

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | hyperfine 2.0.0-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/aarch64le/hyperfine-2.0.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | hyperfine 2.0.0-r0 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/hyperfine-2.0.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | hyperfine 2.0.0-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/hyperfine-2.0.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | hyperfine 2.0.0-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/hyperfine-2.0.0-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **2.0.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add hyperfine=<version>`), sources in `ported/hyperfine/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates hyperfine`; port one with `scripts/port-update hyperfine`.

<details><summary>recipe.sh</summary>

```bash
# hyperfine: runs commands many times and reports mean, deviation, range, user
# and system time; warm-up runs, parameter scans, comparison of several
# commands, export to JSON, CSV, Markdown, AsciiDoc and Org-mode. One program
# without run-time dependencies.
# Rust, built with the QNX-enabled toolchain of ports/rust; cargo fetches the
# crates Cargo.lock pins (files/cargo-cli.sh). Hardware counters
# (perf events) are Linux only upstream. User and system time come from
# wait4(), as on the other Unix systems.
VERSION=2.0.0; GIT=https://github.com/sharkdp/hyperfine.git; REF=v2.0.0
COMMIT=b33755fe1fca8bcc1f182c773ca3ab040bfe517d
DEPS="rust"
BUILDSYS=custom
CRATE_PATCHES="platform-info|2.2.0|ba7c3f5af00d3596a148cc80178ac690152b71c283d15a8bcea0cddfea759a36"
CARGO_SELECT=(--bin hyperfine)
source "$RECIPE_DIR/hyperfine/files/cargo-cli.sh"
do_patch() { cargo_cli_patch; }
do_configure() { :; }
# build.rs writes the shell completion files to SHELL_COMPLETIONS_DIR
do_build() { mkdir -p "$B/completions" && SHELL_COMPLETIONS_DIR="$B/completions" cargo_cli_build; }
do_install() {
  local D="$STAGE$PREFIX"
  install -Dm755 "$(cargo_cli_bin hyperfine)" "$D/bin/hyperfine"
  install -Dm644 "$S/doc/hyperfine.1" "$D/share/man/man1/hyperfine.1"
  install -Dm644 "$B/completions/hyperfine.bash" "$D/share/bash-completion/completions/hyperfine"
  install -Dm644 "$B/completions/hyperfine.fish" "$D/share/fish/vendor_completions.d/hyperfine.fish"
  install -Dm644 "$B/completions/_hyperfine" "$D/share/zsh/site-functions/_hyperfine"
  install -d "$D/share/doc/hyperfine"
  install -m644 "$S/README.md" "$S/CHANGELOG.md" "$S/LICENSE-MIT" "$S/LICENSE-APACHE" "$D/share/doc/hyperfine/"
  cargo_cli_licenses
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
