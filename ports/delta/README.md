# delta 0.26.3

> Syntax-highlighting pager for git, diff, grep and blame output

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/dandavison/delta.git (tag `0.26.3`) |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | [`rust`](../rust/) [`oniguruma`](../oniguruma/) [`libgit2`](../libgit2/) [`zlib`](../zlib/) [`sqlite`](../sqlite/) |
| Run-time dependencies | [`libgit2`](../libgit2/) [`oniguruma`](../oniguruma/) [`sqlite`](../sqlite/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_delta`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `delta` (programs, shared libraries, run-time data) and `delta-dev` (headers, pkg-config/CMake files, static libraries; needs `delta`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`delta`](https://openqnx.github.io/oss/package/x86_64/delta.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/delta.html)) · [`delta-dev`](https://openqnx.github.io/oss/package/x86_64/delta-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/delta-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add delta` (dependencies come along); one version: `apk add delta=<version>` | `apk del delta` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install delta` (dependencies first) | `oss-get remove delta` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`delta-dev` the same way, by its own name (`apk add delta-dev`, `oss-get install delta-dev`, by hand with its own file and list `delta-dev.list`); remove it before `delta`, which it needs.

```sh
# on the QNX target, as root
apk add delta delta-dev
apk add qnx-test-delta && /usr/local/bin/qnx-port-tests/test_delta    # its on-target test, from tests-8.0.6-<arch>
apk del delta delta-dev qnx-test-delta
```

By hand (B-2), from the release `packages-8.0.6-<arch>`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/delta.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/delta.list
rm var/lib/manual/delta.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild delta` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (8 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild rust oniguruma libgit2 zlib sqlite
```

<details><summary>Full build chain (8)</summary>

[`bzip2`](../bzip2/) [`libgit2`](../libgit2/) [`oniguruma`](../oniguruma/) [`openssl`](../openssl/) [`pcre2`](../pcre2/) [`rust`](../rust/) [`sqlite`](../sqlite/) [`zlib`](../zlib/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b 0.26.3 --recurse-submodules --shallow-submodules \
    https://github.com/dandavison/delta.git src/delta
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

More QNX changes, outside the main source tree:

- [`crate-patches/`](crate-patches/) — 5 patches for Rust crates the build uses, each applied to the released crate at the version Cargo.lock pins

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/delta; B=build/$QNX_ARCH/delta; mkdir -p $B
```

```bash
do_patch() { cargo_cli_patch; }
```

```bash
do_configure() { :; }
```

```bash
do_build() {
  LIBGIT2_NO_VENDOR=1 RUSTONIG_SYSTEM_LIBONIG=1 LIBSQLITE3_SYS_USE_PKG_CONFIG=1 PKG_CONFIG_ALLOW_CROSS=1 cargo_cli_build
}
```

```bash
do_install() {
  local D="$STAGE$PREFIX"
  install -Dm755 "$(cargo_cli_bin delta)" "$D/bin/delta"
  install -Dm644 "$S/etc/completion/completion.bash" "$D/share/bash-completion/completions/delta"
  install -Dm644 "$S/etc/completion/completion.fish" "$D/share/fish/vendor_completions.d/delta.fish"
  install -Dm644 "$S/etc/completion/completion.zsh" "$D/share/zsh/site-functions/_delta"
  install -d "$D/share/doc/delta"
  install -m644 "$S/README.md" "$S/LICENSE" "$S/themes.gitconfig" "$D/share/doc/delta/"
  # ansi_colours is LGPL-3.0, which refers to the text of the GPL-3.0
  install -m644 "$RECIPE_DIR/delta/files/COPYING.GPL-3" "$D/share/doc/delta/"
  cargo_cli_licenses
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- delta (git-delta): a pager for git diff, git log, git blame and grep output with syntax highlighting, side-by-side view, line numbers and word-level changes; "delta tui" is an interactive git client that uses it. Rust, built with the QNX-enabled toolchain of ports/rust; cargo fetches the crates Cargo.lock pins (files/cargo-cli.sh), except libc, which moves to a release that knows QNX 8 as target_os = "qnx", and ctrlc, which moves to one that uses the nix release there is a QNX change for. libgit2, oniguruma, sqlite and zlib are this repository's. License: MIT.
- nix: no QNX support in the released crate (error numbers, signals) rustix: names AF_NS, which QNX 8 does not have, and leaves out cfmakeraw() delta-tui: the clipboard through X11 only, not Wayland

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH delta`.

### 5. What it installs

9 files under `/usr/local`, 1 programs.

```
/usr/local/bin/delta
```

The complete list is `stage/<arch>/.manifest/delta` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa delta
ls dists/8.0/*/ | grep '^delta-'
```

This writes `delta-<ver>-r0.tar.gz` (run time) and `delta-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add delta
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/delta-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/delta-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_delta`](../../tests/src/) links delta the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-delta`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-delta
/usr/local/bin/qnx-port-tests/test_delta
```

```
== delta ==
  ok   ...
PASS delta
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_delta` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_delta`](../../tests/src/) -- a program linked against delta the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - --version: …
   - its libraries load (ldd)
   - --help prints its help
   - coloured output
   - the text of the change is there
   - --line-numbers
   - --side-by-side: old and new text in one line
   - --color-only keeps every line of the diff
   - delta a.c b.c: the difference, exit status 1
   - --list-languages
   - --show-config
   - --generate-completion bash
   - as the pager of git diff
   - delta.line-numbers from the repository's configuration (libgit2)

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | delta 0.26.3-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/aarch64le/delta-0.26.3-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | delta 0.26.3-r0 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/delta-0.26.3-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | delta 0.26.3-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/delta-0.26.3-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | delta 0.26.3-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/delta-0.26.3-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **0.26.3**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add delta=<version>`), sources in `ported/delta/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates delta`; port one with `scripts/port-update delta`.

<details><summary>recipe.sh</summary>

```bash
# delta (git-delta): a pager for git diff, git log, git blame and grep output
# with syntax highlighting, side-by-side view, line numbers and word-level
# changes; "delta tui" is an interactive git client that uses it.
# Rust, built with the QNX-enabled toolchain of ports/rust; cargo fetches the
# crates Cargo.lock pins (files/cargo-cli.sh), except libc, which moves to a
# release that knows QNX 8 as target_os = "qnx", and ctrlc, which moves to one
# that uses the nix release there is a QNX change for.
# libgit2, oniguruma, sqlite and zlib are this repository's.
# License: MIT.
VERSION=0.26.3; GIT=https://github.com/dandavison/delta.git; REF=0.26.3
COMMIT=ea9a1e4446a7edd0b2ed6825ec9f1ca3723fbe7d
DEPS="rust oniguruma libgit2 zlib sqlite"
BUILDSYS=custom
CRATE_PIN="libc|0.2.191 ctrlc|3.5.2 nix|0.31.4"
# nix: no QNX support in the released crate (error numbers, signals)
# rustix: names AF_NS, which QNX 8 does not have, and leaves out cfmakeraw()
# delta-tui: the clipboard through X11 only, not Wayland
CRATE_PATCHES="nix|0.31.4|2bc81ce8148d3b4f3274da811f11cdd824ae661ee4ef732cdb229825cf5be7f7
rustix|1.1.4|b6fe4565b9518b83ef4f91bb47ce29620ca828bd32cb7e408f0062e9930ba190
delta-tui|0.2.0|020589d3cba6c7bc051e4b2cc88203d6f32cf7b0be6b9cbbd6027e2bb34f16ca"
CARGO_SELECT=(--bin delta)
source "$RECIPE_DIR/delta/files/cargo-cli.sh"
do_patch() { cargo_cli_patch; }
do_configure() { :; }
do_build() {
  LIBGIT2_NO_VENDOR=1 RUSTONIG_SYSTEM_LIBONIG=1 LIBSQLITE3_SYS_USE_PKG_CONFIG=1 PKG_CONFIG_ALLOW_CROSS=1 cargo_cli_build
}
do_install() {
  local D="$STAGE$PREFIX"
  install -Dm755 "$(cargo_cli_bin delta)" "$D/bin/delta"
  install -Dm644 "$S/etc/completion/completion.bash" "$D/share/bash-completion/completions/delta"
  install -Dm644 "$S/etc/completion/completion.fish" "$D/share/fish/vendor_completions.d/delta.fish"
  install -Dm644 "$S/etc/completion/completion.zsh" "$D/share/zsh/site-functions/_delta"
  install -d "$D/share/doc/delta"
  install -m644 "$S/README.md" "$S/LICENSE" "$S/themes.gitconfig" "$D/share/doc/delta/"
  # ansi_colours is LGPL-3.0, which refers to the text of the GPL-3.0
  install -m644 "$RECIPE_DIR/delta/files/COPYING.GPL-3" "$D/share/doc/delta/"
  cargo_cli_licenses
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
