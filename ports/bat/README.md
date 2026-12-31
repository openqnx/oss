# bat 0.27.0

> cat with syntax highlighting, line numbers and git change marks

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/sharkdp/bat.git (tag `v0.27.0`) |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | [`rust`](../rust/) [`oniguruma`](../oniguruma/) |
| Run-time dependencies | [`oniguruma`](../oniguruma/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_bat`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `bat` (programs, shared libraries, run-time data) and `bat-dev` (headers, pkg-config/CMake files, static libraries; needs `bat`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`bat`](https://openqnx.github.io/oss/package/x86_64/bat.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/bat.html)) · [`bat-dev`](https://openqnx.github.io/oss/package/x86_64/bat-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/bat-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add bat` (dependencies come along); one version: `apk add bat=<version>` | `apk del bat` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install bat` (dependencies first) | `oss-get remove bat` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`bat-dev` the same way, by its own name (`apk add bat-dev`, `oss-get install bat-dev`, by hand with its own file and list `bat-dev.list`); remove it before `bat`, which it needs.

```sh
# on the QNX target, as root
apk add bat bat-dev
apk add qnx-test-bat && /usr/local/bin/qnx-port-tests/test_bat    # its on-target test, from tests-8.0.6-<arch>
apk del bat bat-dev qnx-test-bat
```

By hand (B-2), from the release `packages-8.0.6-<arch>`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/bat.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/bat.list
rm var/lib/manual/bat.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild bat` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (2 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild rust oniguruma
```

### 2. Get the upstream source

```bash
git clone --depth 1 -b v0.27.0 --recurse-submodules --shallow-submodules \
    https://github.com/sharkdp/bat.git src/bat
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

More QNX changes, outside the main source tree:

- [`crate-patches/`](crate-patches/) — 4 patches for Rust crates the build uses, each applied to the released crate at the version Cargo.lock pins

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/bat; B=build/$QNX_ARCH/bat; mkdir -p $B
```

```bash
do_patch() { cargo_cli_patch; }
```

```bash
do_configure() { :; }
```

```bash
do_build() {
  mkdir -p "$B/gen"
  BAT_ASSETS_GEN_DIR="$B/gen" RUSTONIG_SYSTEM_LIBONIG=1 PKG_CONFIG_ALLOW_CROSS=1 cargo_cli_build
}
```

```bash
do_install() {
  local D="$STAGE$PREFIX" G="$B/gen/assets"
  install -Dm755 "$(cargo_cli_bin bat)" "$D/bin/bat"
  install -Dm644 "$G/manual/bat.1" "$D/share/man/man1/bat.1"
  install -Dm644 "$G/completions/bat.bash" "$D/share/bash-completion/completions/bat"
  install -Dm644 "$G/completions/bat.fish" "$D/share/fish/vendor_completions.d/bat.fish"
  install -Dm644 "$G/completions/bat.zsh" "$D/share/zsh/site-functions/_bat"
  install -d "$D/share/doc/bat"
  install -m644 "$S/README.md" "$S/CHANGELOG.md" "$S/LICENSE-MIT" "$S/LICENSE-APACHE" "$S/NOTICE" "$D/share/doc/bat/"
  python3 -c 'import sys,zlib; t=zlib.decompress(open(sys.argv[1],"rb").read())[8:]; assert b"## syntaxes/" in t and b"## themes/" in t; open(sys.argv[2],"wb").write(t)' \
    "$S/assets/acknowledgements.bin" "$D/share/doc/bat/ACKNOWLEDGEMENTS" || return 1
  # ansi_colours is LGPL-3.0, which refers to the text of the GPL-3.0
  install -m644 "$RECIPE_DIR/bat/files/COPYING.GPL-3" "$D/share/doc/bat/"
  cargo_cli_licenses
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- bat: prints files with syntax highlighting, line numbers, a grid and git change marks, through a pager when the output is a terminal; plain like cat when it is not. "bat cache" builds further syntaxes and themes; the ones upstream ships are inside the program. Rust, built with the QNX-enabled toolchain of ports/rust; cargo fetches the crates Cargo.lock pins (files/cargo-cli.sh). Upstream's default features. The regular expression engine for the syntaxes is this repository's oniguruma (RUSTONIG_SYSTEM_LIBONIG).
- memmap2: QNX has posix_madvise(), not madvise(); gix-index, gix-sec (the git change marks): the fields of struct stat and uid_t on QNX; rustix: cfmakeraw()
- Without the 80 submodules: they hold the sources of the syntaxes and themes, which upstream ships ready to use (assets/*.bin); only "bat cache" run on them by hand would write those files again.
- build.rs writes the manual page and the completion files to BAT_ASSETS_GEN_DIR; the completion files are also compiled into the program, whose source names them by that path (mapped like the others).
- ACKNOWLEDGEMENTS: the notices of the syntaxes and themes in the program, what "bat --acknowledgements" prints (a zlib stream: an 8-byte length and the text).

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH bat`.

### 5. What it installs

13 files under `/usr/local`, 1 programs.

```
/usr/local/bin/bat
```

The complete list is `stage/<arch>/.manifest/bat` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa bat
ls dists/8.0/*/ | grep '^bat-'
```

This writes `bat-<ver>-r0.tar.gz` (run time) and `bat-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add bat
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/bat-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/bat-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_bat`](../../tests/src/) links bat the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-bat`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-bat
/usr/local/bin/qnx-port-tests/test_bat
```

```
== bat ==
  ok   ...
PASS bat
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_bat` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_bat`](../../tests/src/) -- a program linked against bat the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - --version: …
   - its libraries load (ldd)
   - --help prints its help
   - Rust source is highlighted
   - and is the same text without the colours
   - --list-languages: … lines
   - --list-themes
   - -A shows blanks and line ends
   - --acknowledgements: … lines
   - the license notices are installed
   - a missing file is an error
   - cache --build: a syntax added by the user (regular expressions of the system's oniguruma)

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | bat 0.27.0-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/aarch64le/bat-0.27.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | bat 0.27.0-r0 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/bat-0.27.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | bat 0.27.0-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/bat-0.27.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | bat 0.27.0-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/bat-0.27.0-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **0.27.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add bat=<version>`), sources in `ported/bat/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates bat`; port one with `scripts/port-update bat`.

<details><summary>recipe.sh</summary>

```bash
# bat: prints files with syntax highlighting, line numbers, a grid and git
# change marks, through a pager when the output is a terminal; plain like cat
# when it is not. "bat cache" builds further syntaxes and themes; the ones
# upstream ships are inside the program.
# Rust, built with the QNX-enabled toolchain of ports/rust; cargo fetches the
# crates Cargo.lock pins (files/cargo-cli.sh). Upstream's default features.
# The regular expression engine for the syntaxes is this repository's
# oniguruma (RUSTONIG_SYSTEM_LIBONIG).
VERSION=0.27.0; GIT=https://github.com/sharkdp/bat.git; REF=v0.27.0
COMMIT=a1a7917e6bdceb8ba0563254b339935df914c9db
DEPS="rust oniguruma"
BUILDSYS=custom
# memmap2: QNX has posix_madvise(), not madvise(); gix-index, gix-sec (the
# git change marks): the fields of struct stat and uid_t on QNX; rustix: cfmakeraw()
CRATE_PATCHES="memmap2|0.9.11|d1219ed1b7f229ee7104d281dd01d6802fe28bb6e95d292942c4daacdeb798c0
gix-index|0.58.0|06bfc736774a623307eda890c918d308ef5acd37402bde2d6768fccb1f6ecb5d
gix-sec|0.16.1|9598d1f35baec7038c2d278bfcc18f1d8951f41dcc3f51ab6175661dfe5a6137
rustix|1.1.4|b6fe4565b9518b83ef4f91bb47ce29620ca828bd32cb7e408f0062e9930ba190"
CARGO_SELECT=(--bin bat)
source "$RECIPE_DIR/bat/files/cargo-cli.sh"
# Without the 80 submodules: they hold the sources of the syntaxes and themes,
# which upstream ships ready to use (assets/*.bin); only "bat cache" run on
# them by hand would write those files again.
do_fetch() {
  git init -q "$SRCROOT" && git -C "$SRCROOT" fetch -q --depth 1 "$GIT" "$COMMIT" \
    && git -C "$SRCROOT" -c advice.detachedHead=false checkout -q FETCH_HEAD || { rm -rf "${SRCROOT:?}"; return 1; }
}
do_patch() { cargo_cli_patch; }
do_configure() { :; }
# build.rs writes the manual page and the completion files to
# BAT_ASSETS_GEN_DIR; the completion files are also compiled into the
# program, whose source names them by that path (mapped like the others).
do_build() {
  mkdir -p "$B/gen"
  BAT_ASSETS_GEN_DIR="$B/gen" RUSTONIG_SYSTEM_LIBONIG=1 PKG_CONFIG_ALLOW_CROSS=1 cargo_cli_build
}
# ACKNOWLEDGEMENTS: the notices of the syntaxes and themes in the program,
# what "bat --acknowledgements" prints (a zlib stream: an 8-byte length and
# the text).
do_install() {
  local D="$STAGE$PREFIX" G="$B/gen/assets"
  install -Dm755 "$(cargo_cli_bin bat)" "$D/bin/bat"
  install -Dm644 "$G/manual/bat.1" "$D/share/man/man1/bat.1"
  install -Dm644 "$G/completions/bat.bash" "$D/share/bash-completion/completions/bat"
  install -Dm644 "$G/completions/bat.fish" "$D/share/fish/vendor_completions.d/bat.fish"
  install -Dm644 "$G/completions/bat.zsh" "$D/share/zsh/site-functions/_bat"
  install -d "$D/share/doc/bat"
  install -m644 "$S/README.md" "$S/CHANGELOG.md" "$S/LICENSE-MIT" "$S/LICENSE-APACHE" "$S/NOTICE" "$D/share/doc/bat/"
  python3 -c 'import sys,zlib; t=zlib.decompress(open(sys.argv[1],"rb").read())[8:]; assert b"## syntaxes/" in t and b"## themes/" in t; open(sys.argv[2],"wb").write(t)' \
    "$S/assets/acknowledgements.bin" "$D/share/doc/bat/ACKNOWLEDGEMENTS" || return 1
  # ansi_colours is LGPL-3.0, which refers to the text of the GPL-3.0
  install -m644 "$RECIPE_DIR/bat/files/COPYING.GPL-3" "$D/share/doc/bat/"
  cargo_cli_licenses
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
