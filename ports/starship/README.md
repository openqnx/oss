# starship 1.28.1

> Fast, customizable prompt for any shell

**🟡 Runtime-standalone** — Needs other components **to build** (listed below), but what it installs runs on the target **on its own**.

| | |
|---|---|
| Upstream | https://github.com/starship/starship.git (tag `v1.28.1`) |
| Build system | custom (see recipe) |
| QNX patches | 1 |
| Build dependencies | [`rust`](../rust/) |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_starship`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `starship` (programs, shared libraries, run-time data) and `starship-dev` (headers, pkg-config/CMake files, static libraries; needs `starship`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`starship`](https://openqnx.github.io/oss/package/x86_64/starship.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/starship.html)) · [`starship-dev`](https://openqnx.github.io/oss/package/x86_64/starship-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/starship-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add starship` (dependencies come along); one version: `apk add starship=<version>` | `apk del starship` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install starship` (dependencies first) | `oss-get remove starship` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`starship-dev` the same way, by its own name (`apk add starship-dev`, `oss-get install starship-dev`, by hand with its own file and list `starship-dev.list`); remove it before `starship`, which it needs.

```sh
# on the QNX target, as root
apk add starship starship-dev
apk add qnx-test-starship && /usr/local/bin/qnx-port-tests/test_starship    # its on-target test, from tests-8.0.6-<arch>-s-z
apk del starship starship-dev qnx-test-starship
```

By hand (B-2), from the release `packages-8.0.6-<arch>-s-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-s-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/starship.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/starship.list
rm var/lib/manual/starship.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild starship` performs exactly the same steps (2–5) in one command.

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
git clone --depth 1 -b v1.28.1 --recurse-submodules --shallow-submodules \
    https://github.com/starship/starship.git src/starship
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/starship < ports/starship/patches/0001-owner-id-type.patch
```

**[`0001-owner-id-type.patch`](patches/0001-owner-id-type.patch)** — QNX: uid_t and gid_t are signed 32-bit integers; std::fs::Metadata has them

> as u32 everywhere.

Touches: `src/modules/utils/directory_nix.rs`

More QNX changes, outside the main source tree:

- [`crate-patches/`](crate-patches/) — 10 patches for Rust crates the build uses, each applied to the released crate at the version Cargo.lock pins

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/starship; B=build/$QNX_ARCH/starship; mkdir -p $B
```

```bash
do_patch() { cargo_cli_patch; }
```

```bash
do_configure() { :; }
```

```bash
do_build() { export SOURCE_DATE_EPOCH=1797701301; cargo_cli_build && cargo_cli_host; }
```

```bash
do_install() {
  local D="$STAGE$PREFIX"
  install -Dm755 "$(cargo_cli_bin starship)" "$D/bin/starship"
  install -d "$D/share/bash-completion/completions" "$D/share/fish/vendor_completions.d" "$D/share/zsh/site-functions"
  "$B/host/debug/starship" completions bash > "$D/share/bash-completion/completions/starship" || return 1
  "$B/host/debug/starship" completions fish > "$D/share/fish/vendor_completions.d/starship.fish" || return 1
  "$B/host/debug/starship" completions zsh > "$D/share/zsh/site-functions/_starship" || return 1
  install -d "$D/share/doc/starship/presets"
  install -m644 "$S/README.md" "$S/CHANGELOG.md" "$S/LICENSE" "$D/share/doc/starship/"
  install -m644 "$S"/docs/public/presets/toml/*.toml "$D/share/doc/starship/presets/"
  cargo_cli_licenses
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- starship: a prompt for bash, zsh, fish and other shells that shows the directory, git state, language versions, exit status and more, set up in starship.toml ("starship init <shell>" prints the line for the shell). Rust, built with the QNX-enabled toolchain of ports/rust; cargo fetches the crates Cargo.lock pins (files/cargo-cli.sh). Without the default features "battery" (reads the battery of Linux, macOS, Windows and the BSDs) and "notify" (desktop notifications over D-Bus): neither has a QNX backend. starship sends nothing by itself and does not look for new versions; modules run the local tools they report on.
- nix: no QNX support in the released crate; memmap2: posix_madvise(), not madvise(); gix-index, gix-sec: struct stat and uid_t on QNX systemstat: the memory size on QNX, for the memory_usage module; open: QNX starts xdg-open like the other Unix systems ("starship bug-report"); errno: its name in libc
- shadow-rs records the build time: the commit's date instead of the clock.
- The completion files are printed by the program ("starship completions <shell>"); a Linux build of the same source runs here for that.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH starship`.

### 5. What it installs

20 files under `/usr/local`, 1 programs.

```
/usr/local/bin/starship
```

The complete list is `stage/<arch>/.manifest/starship` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa starship
ls dists/8.0/*/ | grep '^starship-'
```

This writes `starship-<ver>-r0.tar.gz` (run time) and `starship-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add starship
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/starship-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/starship-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_starship`](../../tests/src/) links starship the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-starship`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-s-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-starship
/usr/local/bin/qnx-port-tests/test_starship
```

```
== starship ==
  ok   ...
PASS starship
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_starship` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_starship`](../../tests/src/) -- a program linked against starship the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - --version: …
   - its libraries load (ldd)
   - --help prints its help
   - init …
   - … presets
   - a preset is printed
   - print-config
   - a broken configuration still gives a prompt

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | starship 1.28.1-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/aarch64le/starship-1.28.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | starship 1.28.1-r0 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/starship-1.28.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | starship 1.28.1-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/starship-1.28.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | starship 1.28.1-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/starship-1.28.1-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.28.1**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add starship=<version>`), sources in `ported/starship/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates starship`; port one with `scripts/port-update starship`.

<details><summary>recipe.sh</summary>

```bash
# starship: a prompt for bash, zsh, fish and other shells that shows the
# directory, git state, language versions, exit status and more, set up in
# starship.toml ("starship init <shell>" prints the line for the shell).
# Rust, built with the QNX-enabled toolchain of ports/rust; cargo fetches the
# crates Cargo.lock pins (files/cargo-cli.sh).
# Without the default features "battery" (reads the battery of Linux, macOS,
# Windows and the BSDs) and "notify" (desktop notifications over D-Bus):
# neither has a QNX backend. starship sends nothing by itself and does not
# look for new versions; modules run the local tools they report on.
VERSION=1.28.1; GIT=https://github.com/starship/starship.git; REF=v1.28.1
COMMIT=0403b337f33fd8c73a4528ff58fb1f2b2ebaa02b
DEPS="rust"
BUILDSYS=custom
# nix: no QNX support in the released crate; memmap2: posix_madvise(), not
# madvise(); gix-index, gix-sec: struct stat and uid_t on QNX
# systemstat: the memory size on QNX, for the memory_usage module; open: QNX
# starts xdg-open like the other Unix systems ("starship bug-report"); errno: its name in libc
CRATE_PATCHES="nix|0.32.0|77730ed34f01f4990cb2ea67fec715ecebc6fab9a6396cf83c5529b13f581bdc
nix|0.31.4|2bc81ce8148d3b4f3274da811f11cdd824ae661ee4ef732cdb229825cf5be7f7
memmap2|0.9.12|6b0ca1155a9ecc25aa12e8313a119f32edf0255fea2f44839c4ac0a12b2ac157
gix-index|0.59.0|0dd26a69f9f1dc3d41140472d1494cde938a34a5ace620c2945df99a4317b628
gix-sec|0.17.0|7a5b38f169ca1d20c255d7e25d2d043bcf68765f30ba5ff7f6672af98284f528
systemstat|0.2.8|ae48fdc7509942ece1e57cec41013571eca8f8114b0378415e51c9d353f750f2
open|5.4.5|8d8c8b8e725ad26404d6896eb2f064294a0a7b4f1d9120210d85544684c4ca95
errno|0.2.8|f639046355ee4f37944e44f60642c6f3a7efa3cf6b78c78a0d989a8ce6c396a1"
CARGO_SELECT=(--no-default-features --bin starship)
source "$RECIPE_DIR/starship/files/cargo-cli.sh"
do_patch() { cargo_cli_patch; }
do_configure() { :; }
# shadow-rs records the build time: the commit's date instead of the clock.
do_build() { export SOURCE_DATE_EPOCH=1797701301; cargo_cli_build && cargo_cli_host; }
# The completion files are printed by the program ("starship completions
# <shell>"); a Linux build of the same source runs here for that.
do_install() {
  local D="$STAGE$PREFIX"
  install -Dm755 "$(cargo_cli_bin starship)" "$D/bin/starship"
  install -d "$D/share/bash-completion/completions" "$D/share/fish/vendor_completions.d" "$D/share/zsh/site-functions"
  "$B/host/debug/starship" completions bash > "$D/share/bash-completion/completions/starship" || return 1
  "$B/host/debug/starship" completions fish > "$D/share/fish/vendor_completions.d/starship.fish" || return 1
  "$B/host/debug/starship" completions zsh > "$D/share/zsh/site-functions/_starship" || return 1
  install -d "$D/share/doc/starship/presets"
  install -m644 "$S/README.md" "$S/CHANGELOG.md" "$S/LICENSE" "$D/share/doc/starship/"
  install -m644 "$S"/docs/public/presets/toml/*.toml "$D/share/doc/starship/presets/"
  cargo_cli_licenses
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
