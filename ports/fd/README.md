# fd 10.5.2

> Fast and simple alternative to find

**🟡 Runtime-standalone** — Needs other components **to build** (listed below), but what it installs runs on the target **on its own**.

| | |
|---|---|
| Upstream | https://github.com/sharkdp/fd.git (tag `v10.5.2`) |
| Build system | custom (see recipe) |
| QNX patches | 1 |
| Build dependencies | [`rust`](../rust/) |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_fd`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `fd` (programs, shared libraries, run-time data) and `fd-dev` (headers, pkg-config/CMake files, static libraries; needs `fd`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`fd`](https://openqnx.github.io/oss/package/x86_64/fd.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/fd.html)) · [`fd-dev`](https://openqnx.github.io/oss/package/x86_64/fd-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/fd-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add fd` (dependencies come along); one version: `apk add fd=<version>` | `apk del fd` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install fd` (dependencies first) | `oss-get remove fd` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`fd-dev` the same way, by its own name (`apk add fd-dev`, `oss-get install fd-dev`, by hand with its own file and list `fd-dev.list`); remove it before `fd`, which it needs.

```sh
# on the QNX target, as root
apk add fd fd-dev
apk add qnx-test-fd && /usr/local/bin/qnx-port-tests/test_fd    # its on-target test, from tests-8.0.6-<arch>
apk del fd fd-dev qnx-test-fd
```

By hand (B-2), from the release `packages-8.0.6-<arch>`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/fd.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/fd.list
rm var/lib/manual/fd.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild fd` performs exactly the same steps (2–5) in one command.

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
git clone --depth 1 -b v10.5.2 --recurse-submodules --shallow-submodules \
    https://github.com/sharkdp/fd.git src/fd
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/fd < ports/fd/patches/0001-owner-id-type.patch
```

**[`0001-owner-id-type.patch`](patches/0001-owner-id-type.patch)** — QNX: uid_t and gid_t are signed 32-bit integers; std::fs::Metadata has them

> as u32 everywhere.

Touches: `src/filter/owner.rs`

More QNX changes, outside the main source tree:

- [`crate-patches/`](crate-patches/) — 4 patches for Rust crates the build uses, each applied to the released crate at the version Cargo.lock pins

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/fd; B=build/$QNX_ARCH/fd; mkdir -p $B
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
  local D="$STAGE$PREFIX" h="$B/host/debug/fd"
  install -Dm755 "$(cargo_cli_bin fd)" "$D/bin/fd"
  install -Dm644 "$S/doc/fd.1" "$D/share/man/man1/fd.1"
  install -d "$D/share/bash-completion/completions" "$D/share/fish/vendor_completions.d" "$D/share/doc/fd"
  "$h" --gen-completions bash > "$D/share/bash-completion/completions/fd" || return 1
  "$h" --gen-completions fish > "$D/share/fish/vendor_completions.d/fd.fish" || return 1
  install -Dm644 "$S/contrib/completion/_fd" "$D/share/zsh/site-functions/_fd"
  install -m644 "$S/README.md" "$S/CHANGELOG.md" "$S/LICENSE-MIT" "$S/LICENSE-APACHE" "$D/share/doc/fd/"
  cargo_cli_licenses
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- fd: finds files and directories by a regular expression or a glob (fd PATTERN PATH), with .gitignore rules, file types (-t), extensions (-e), sizes, times and owners as filters, and runs a command for each result (-x) or for all of them (-X). One program without run-time dependencies. Rust, built with the QNX-enabled toolchain of ports/rust; cargo fetches the crates Cargo.lock pins (files/cargo-cli.sh). Feature "completions" only (--gen-completions): the default feature "use-jemalloc" links jemalloc, which has no QNX port; fd then uses the system's allocator, as upstream does on macOS, Android and the BSDs.
- nix: no QNX support in the released crate (error numbers, signals, passwd)
- The shell completion files are printed by the program itself: a second fd, for the build machine, prints them.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH fd`.

### 5. What it installs

10 files under `/usr/local`, 1 programs.

```
/usr/local/bin/fd
```

The complete list is `stage/<arch>/.manifest/fd` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa fd
ls dists/8.0/*/ | grep '^fd-'
```

This writes `fd-<ver>-r0.tar.gz` (run time) and `fd-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add fd
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/fd-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/fd-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_fd`](../../tests/src/) links fd the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-fd`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-fd
/usr/local/bin/qnx-port-tests/test_fd
```

```
== fd ==
  ok   ...
PASS fd
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_fd` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_fd`](../../tests/src/) -- a program linked against fd the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - --version: …
   - its libraries load (ldd)
   - --help prints its help
   - exit status 0
   - --quiet, no match: exit status 1
   - a pattern that does not parse is an error
   - 300 files: all threads and one thread agree

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | fd 10.5.2-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/aarch64le/fd-10.5.2-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | fd 10.5.2-r0 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/fd-10.5.2-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | fd 10.5.2-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/fd-10.5.2-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | fd 10.5.2-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/fd-10.5.2-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **10.5.2**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add fd=<version>`), sources in `ported/fd/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates fd`; port one with `scripts/port-update fd`.

<details><summary>recipe.sh</summary>

```bash
# fd: finds files and directories by a regular expression or a glob (fd PATTERN
# PATH), with .gitignore rules, file types (-t), extensions (-e), sizes, times
# and owners as filters, and runs a command for each result (-x) or for all of
# them (-X). One program without run-time dependencies.
# Rust, built with the QNX-enabled toolchain of ports/rust; cargo fetches the
# crates Cargo.lock pins (files/cargo-cli.sh).
# Feature "completions" only (--gen-completions): the default feature
# "use-jemalloc" links jemalloc, which has no QNX port; fd then uses the
# system's allocator, as upstream does on macOS, Android and the BSDs.
VERSION=10.5.2; GIT=https://github.com/sharkdp/fd.git; REF=v10.5.2
COMMIT=b2a287b3993768e0ec52f0852916917f23fb2a38
DEPS="rust"
BUILDSYS=custom
# nix: no QNX support in the released crate (error numbers, signals, passwd)
CRATE_PATCHES="nix|0.30.1|74523f3a35e05aba87a1d978330aef40f67b0304ac79c1c00b294c9830543db6
nix|0.31.3|cf20d2fde8ff38632c426f1165ed7436270b44f199fc55284c38276f9db47c3d"
CARGO_SELECT=(--no-default-features --features completions --bin fd)
source "$RECIPE_DIR/fd/files/cargo-cli.sh"
do_patch() { cargo_cli_patch; }
do_configure() { :; }
# The shell completion files are printed by the program itself: a second fd,
# for the build machine, prints them.
do_build() { cargo_cli_build && cargo_cli_host; }
do_install() {
  local D="$STAGE$PREFIX" h="$B/host/debug/fd"
  install -Dm755 "$(cargo_cli_bin fd)" "$D/bin/fd"
  install -Dm644 "$S/doc/fd.1" "$D/share/man/man1/fd.1"
  install -d "$D/share/bash-completion/completions" "$D/share/fish/vendor_completions.d" "$D/share/doc/fd"
  "$h" --gen-completions bash > "$D/share/bash-completion/completions/fd" || return 1
  "$h" --gen-completions fish > "$D/share/fish/vendor_completions.d/fd.fish" || return 1
  install -Dm644 "$S/contrib/completion/_fd" "$D/share/zsh/site-functions/_fd"
  install -m644 "$S/README.md" "$S/CHANGELOG.md" "$S/LICENSE-MIT" "$S/LICENSE-APACHE" "$D/share/doc/fd/"
  cargo_cli_licenses
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
