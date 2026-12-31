# lazygit 0.69.0

> Terminal user interface for git

**🟡 Runtime-standalone** — Needs other components **to build** (listed below), but what it installs runs on the target **on its own**.

| | |
|---|---|
| Upstream | https://github.com/jesseduffield/lazygit.git (tag `v0.69.0`) |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | [`go`](../go/) |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_lazygit`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `lazygit` (programs, shared libraries, run-time data) and `lazygit-dev` (headers, pkg-config/CMake files, static libraries; needs `lazygit`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`lazygit`](https://openqnx.github.io/oss/package/x86_64/lazygit.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/lazygit.html)) · [`lazygit-dev`](https://openqnx.github.io/oss/package/x86_64/lazygit-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/lazygit-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add lazygit` (dependencies come along); one version: `apk add lazygit=<version>` | `apk del lazygit` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install lazygit` (dependencies first) | `oss-get remove lazygit` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`lazygit-dev` the same way, by its own name (`apk add lazygit-dev`, `oss-get install lazygit-dev`, by hand with its own file and list `lazygit-dev.list`); remove it before `lazygit`, which it needs.

```sh
# on the QNX target, as root
apk add lazygit lazygit-dev
apk add qnx-test-lazygit && /usr/local/bin/qnx-port-tests/test_lazygit    # its on-target test, from tests-8.0.6-<arch>-l
apk del lazygit lazygit-dev qnx-test-lazygit
```

By hand (B-2), from the release `packages-8.0.6-<arch>-l`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-l/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/lazygit.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/lazygit.list
rm var/lib/manual/lazygit.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild lazygit` performs exactly the same steps (2–5) in one command.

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
./scripts/qnxbuild go
```

### 2. Get the upstream source

```bash
git clone --depth 1 -b v0.69.0 --recurse-submodules --shallow-submodules \
    https://github.com/jesseduffield/lazygit.git src/lazygit
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/lazygit; B=build/$QNX_ARCH/lazygit; mkdir -p $B
```

```bash
do_patch() { go_cli_patch; }
```

```bash
do_configure() { :; }
```

```bash
do_build() { go_cli_build lazygit .; }
```

```bash
do_install() {
  local D="$STAGE$PREFIX"
  install -Dm755 "$B/out/lazygit" "$D/bin/lazygit"
  install -d "$D/share/doc/lazygit/keybindings"
  install -m644 "$S/README.md" "$S/LICENSE" "$S"/docs/*.md "$D/share/doc/lazygit/"
  install -m644 "$S"/docs/keybindings/*_en.md "$D/share/doc/lazygit/keybindings/"
  go_cli_licenses .
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- lazygit: git in a terminal window: files, branches, commits and stash side by side, with one-key staging of single lines, commit, rebase, cherry-pick, conflict resolution and undo. Runs the git program for everything it does. Pure Go (no cgo), built with the QNX-enabled Go toolchain of ports/go (hosttools/go-qnx, from ports/go-cross); go.sum pins the modules (files/go-cli.sh). golang.org/x/sys/unix gets QNX files (files/xsys-unix-qnx). - No check for a new release at startup (go-patches/0002): "update: {days: 1}" in the configuration turns it on. lazygit sends no usage data. - The pseudo terminal of the diff view (for pagers such as delta) comes from posix_openpt() (files/overlay, creack/pty).

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH lazygit`.

### 5. What it installs

14 files under `/usr/local`, 1 programs.

```
/usr/local/bin/lazygit
```

The complete list is `stage/<arch>/.manifest/lazygit` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa lazygit
ls dists/8.0/*/ | grep '^lazygit-'
```

This writes `lazygit-<ver>-r0.tar.gz` (run time) and `lazygit-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add lazygit
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/lazygit-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/lazygit-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_lazygit`](../../tests/src/) links lazygit the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-lazygit`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-l`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-lazygit
/usr/local/bin/qnx-port-tests/test_lazygit
```

```
== lazygit ==
  ok   ...
PASS lazygit
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_lazygit` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_lazygit`](../../tests/src/) -- a program linked against lazygit the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - --version: …
   - its libraries load (ldd)
   - --help prints its help
   - no regular check for new releases
   - --config prints the default configuration
   - drawn: …

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | lazygit 0.69.0-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/aarch64le/lazygit-0.69.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | lazygit 0.69.0-r0 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/lazygit-0.69.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | lazygit 0.69.0-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/lazygit-0.69.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | lazygit 0.69.0-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/lazygit-0.69.0-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **0.69.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add lazygit=<version>`), sources in `ported/lazygit/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates lazygit`; port one with `scripts/port-update lazygit`.

<details><summary>recipe.sh</summary>

```bash
# lazygit: git in a terminal window: files, branches, commits and stash side by
# side, with one-key staging of single lines, commit, rebase, cherry-pick,
# conflict resolution and undo. Runs the git program for everything it does.
# Pure Go (no cgo), built with the QNX-enabled Go toolchain of ports/go
# (hosttools/go-qnx, from ports/go-cross); go.sum pins the modules
# (files/go-cli.sh). golang.org/x/sys/unix gets QNX files (files/xsys-unix-qnx).
# - No check for a new release at startup (go-patches/0002): "update: {days: 1}"
#   in the configuration turns it on. lazygit sends no usage data.
# - The pseudo terminal of the diff view (for pagers such as delta) comes from
#   posix_openpt() (files/overlay, creack/pty).
VERSION=0.69.0; GIT=https://github.com/jesseduffield/lazygit.git; REF=v0.69.0
COMMIT=2edbc5edcdf0fe93cdb046454191a621ed71dcbb
DEPS="go"
RUNTIME_DEPS="git"
BUILDSYS=custom
GO_LDFLAGS="-X main.version=0.69.0 -X main.commit=2edbc5edcdf0fe93cdb046454191a621ed71dcbb -X main.date=2026-12-25"
GO_QNX_TAGS="github.com/atotto/clipboard clipboard_unix.go
github.com/mattn/go-isatty isatty_bsd.go -isatty_others.go
golang.org/x/term term_unix.go term_unix_bsd.go -term_unsupported.go
github.com/sirupsen/logrus terminal_check_bsd.go
github.com/spf13/afero const_bsds.go -const_win_unix.go
github.com/adrg/xdg paths_unix.go
github.com/adrg/xdg/internal/pathutil pathutil_unix.go
github.com/adrg/xdg/internal/userdirs config_unix.go
github.com/stefanhaller/tcell/v3 tscreen_unix.go
github.com/stefanhaller/tcell/v3/tty tty_unix.go stdin_unix.go nonblock_bsd.go
github.com/cloudfoundry/jibber_jabber jibber_jabber_unix.go
github.com/creack/pty -pty_unsupported.go -ioctl_inner.go"
source "$RECIPE_DIR/lazygit/files/go-cli.sh"
do_patch() { go_cli_patch; }
do_configure() { :; }
do_build() { go_cli_build lazygit .; }
do_install() {
  local D="$STAGE$PREFIX"
  install -Dm755 "$B/out/lazygit" "$D/bin/lazygit"
  install -d "$D/share/doc/lazygit/keybindings"
  install -m644 "$S/README.md" "$S/LICENSE" "$S"/docs/*.md "$D/share/doc/lazygit/"
  install -m644 "$S"/docs/keybindings/*_en.md "$D/share/doc/lazygit/keybindings/"
  go_cli_licenses .
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
