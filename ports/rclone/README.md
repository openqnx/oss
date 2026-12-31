# rclone 1.76.1

> Copies and synchronizes files to and from cloud storage

**🟡 Runtime-standalone** — Needs other components **to build** (listed below), but what it installs runs on the target **on its own**.

| | |
|---|---|
| Upstream | https://github.com/rclone/rclone.git (tag `v1.76.1`) |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | [`go`](../go/) |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_rclone`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `rclone` (programs, shared libraries, run-time data) and `rclone-dev` (headers, pkg-config/CMake files, static libraries; needs `rclone`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`rclone`](https://openqnx.github.io/oss/package/x86_64/rclone.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/rclone.html)) · [`rclone-dev`](https://openqnx.github.io/oss/package/x86_64/rclone-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/rclone-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add rclone` (dependencies come along); one version: `apk add rclone=<version>` | `apk del rclone` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install rclone` (dependencies first) | `oss-get remove rclone` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`rclone-dev` the same way, by its own name (`apk add rclone-dev`, `oss-get install rclone-dev`, by hand with its own file and list `rclone-dev.list`); remove it before `rclone`, which it needs.

```sh
# on the QNX target, as root
apk add rclone rclone-dev
apk add qnx-test-rclone && /usr/local/bin/qnx-port-tests/test_rclone    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del rclone rclone-dev qnx-test-rclone
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/rclone.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/rclone.list
rm var/lib/manual/rclone.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild rclone` performs exactly the same steps (2–5) in one command.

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
git clone --depth 1 -b v1.76.1 --recurse-submodules --shallow-submodules \
    https://github.com/rclone/rclone.git src/rclone
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/rclone; B=build/$QNX_ARCH/rclone; mkdir -p $B
```

```bash
do_patch() { go_cli_patch; }
```

```bash
do_configure() { :; }
```

```bash
do_build() { go_cli_build rclone . && go_cli_host rclone .; }
```

```bash
do_install() {
  local D="$STAGE$PREFIX" r="$B/host/rclone"
  install -Dm755 "$B/out/rclone" "$D/bin/rclone"
  install -Dm644 "$S/rclone.1" "$D/share/man/man1/rclone.1"
  install -d "$D/share/bash-completion/completions" "$D/share/fish/vendor_completions.d" "$D/share/zsh/site-functions" "$D/share/doc/rclone"
  export RCLONE_CONFIG="$B/no-config"
  "$r" completion bash - > "$D/share/bash-completion/completions/rclone" || return 1
  "$r" completion fish - > "$D/share/fish/vendor_completions.d/rclone.fish" || return 1
  "$r" completion zsh - > "$D/share/zsh/site-functions/_rclone" || return 1
  install -m644 "$S/README.md" "$S/COPYING" "$S/MANUAL.txt" "$D/share/doc/rclone/"
  # github.com/cloudsoda/sddl (SMB) is LGPL-3.0, which refers to the text of the GPL-3.0
  install -m644 "$RECIPE_DIR/rclone/files/COPYING.GPL-3" "$D/share/doc/rclone/"
  go_cli_licenses .
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- rclone: copies, synchronises, checks and serves files between local directories and cloud storage (S3, SFTP, WebDAV, FTP, Google Drive, OneDrive, Dropbox, Azure and many more), with encryption (crypt), compression, splitting and caching layers over any of them. Pure Go (no cgo), built with the QNX-enabled Go toolchain of ports/go (hosttools/go-qnx, from ports/go-cross); go.sum pins the modules (files/go-cli.sh). golang.org/x/sys/unix gets QNX files (files/xsys-unix-qnx). - No "rclone selfupdate": upstream's build tag noselfupdate, for packages. rclone looks for a new version only when asked ("rclone version --check"). - "rclone mount" needs FUSE, which QNX does not have: rclone says so. "rclone serve" (http, webdav, sftp, ftp, nfs, ...) works without it.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH rclone`.

### 5. What it installs

10 files under `/usr/local`, 1 programs.

```
/usr/local/bin/rclone
```

The complete list is `stage/<arch>/.manifest/rclone` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa rclone
ls dists/8.0/*/ | grep '^rclone-'
```

This writes `rclone-<ver>-r0.tar.gz` (run time) and `rclone-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add rclone
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/rclone-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/rclone-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_rclone`](../../tests/src/) links rclone the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-rclone`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-rclone
/usr/local/bin/qnx-port-tests/test_rclone
```

```
== rclone ==
  ok   ...
PASS rclone
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_rclone` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_rclone`](../../tests/src/) -- a program linked against rclone the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - version: …
   - its libraries load (ldd)
   - --help prints its help
   - copy
   - check: 0 differences
   - lsjson: size and the modification time kept
   - sync --dry-run changes nothing
   - sync: removed and changed files follow
   - --include '*.txt'
   - moveto
   - --links keeps a symbolic link
   - crypt: names are encrypted
   - crypt: the copy back is identical
   - cryptcheck
   - about: size of the file system
   - copy with 4 streams
   - hasher: checksums kept in its database
   - serve http, copied through the http backend
   - serve webdav: a file uploaded
   - serve webdav: a file downloaded
   - no selfupdate command in this build

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | rclone 1.76.1-r0 | ❌ FAIL | 2026-12-31 | [log](../../tests/logs/8.0.6/aarch64le/rclone-1.76.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | rclone 1.76.1-r1 | ❌ FAIL | 2026-12-31 | [log](../../tests/logs/8.0.6/aarch64le/rclone-1.76.1-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | rclone 1.76.1-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/aarch64le/rclone-1.76.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | rclone 1.76.1-r2 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/rclone-1.76.1-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | rclone 1.76.1-r0 | ❌ FAIL | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/rclone-1.76.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | rclone 1.76.1-r1 | ❌ FAIL | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/rclone-1.76.1-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | rclone 1.76.1-r2 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/rclone-1.76.1-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | rclone 1.76.1-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/rclone-1.76.1-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.76.1**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add rclone=<version>`), sources in `ported/rclone/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates rclone`; port one with `scripts/port-update rclone`.

<details><summary>recipe.sh</summary>

```bash
# rclone: copies, synchronises, checks and serves files between local
# directories and cloud storage (S3, SFTP, WebDAV, FTP, Google Drive, OneDrive,
# Dropbox, Azure and many more), with encryption (crypt), compression, splitting
# and caching layers over any of them.
# Pure Go (no cgo), built with the QNX-enabled Go toolchain of ports/go
# (hosttools/go-qnx, from ports/go-cross); go.sum pins the modules
# (files/go-cli.sh). golang.org/x/sys/unix gets QNX files (files/xsys-unix-qnx).
# - No "rclone selfupdate": upstream's build tag noselfupdate, for packages.
#   rclone looks for a new version only when asked ("rclone version --check").
# - "rclone mount" needs FUSE, which QNX does not have: rclone says so. "rclone
#   serve" (http, webdav, sftp, ftp, nfs, ...) works without it.
VERSION=1.76.1; GIT=https://github.com/rclone/rclone.git; REF=v1.76.1
COMMIT=90b51bb9bccc1df9ab0edb9524b30345315ab00b
DEPS="go"
BUILDSYS=custom
GO_TAGS=noselfupdate
GO_LDFLAGS="-X github.com/rclone/rclone/fs.Version=v1.76.1"
GO_QNX_TAGS="github.com/atotto/clipboard clipboard_unix.go
github.com/mattn/go-isatty isatty_bsd.go -isatty_others.go
golang.org/x/term term_unix.go term_unix_bsd.go -term_unsupported.go
github.com/gdamore/tcell/v3 tscreen_unix.go
github.com/gdamore/tcell/v3/tty tty_unix.go stdin_unix.go nonblock_bsd.go
github.com/gofrs/flock flock_unix.go -flock_others.go
github.com/sirupsen/logrus terminal_check_bsd.go
github.com/spf13/afero const_bsds.go -const_win_unix.go
github.com/adrg/xdg paths_unix.go
github.com/adrg/xdg/internal/pathutil pathutil_unix.go
github.com/adrg/xdg/internal/userdirs config_unix.go
github.com/pkg/sftp attrs_unix.go ls_unix.go
github.com/diskfs/go-diskfs/filesystem/squashfs finalize_unix.go
github.com/Azure/azure-sdk-for-go/sdk/storage/azblob/internal/shared mmf_unix.go
github.com/Azure/azure-sdk-for-go/sdk/storage/azfile/file mmf_unix.go
github.com/willscott/go-nfs/file file_unix.go -file_other.go
fs/log -redirect_stderr.go
backend/local metadata_unix.go read_device_unix.go -read_device_other.go
fs/config/configfile configfile_unix.go -configfile_other.go
fs/accounting accounting_unix.go -accounting_other.go
vfs/vfscommon vfsflags_unix.go -vfsflags_non_unix.go"
source "$RECIPE_DIR/rclone/files/go-cli.sh"
do_patch() { go_cli_patch; }
do_configure() { :; }
do_build() { go_cli_build rclone . && go_cli_host rclone .; }
do_install() {
  local D="$STAGE$PREFIX" r="$B/host/rclone"
  install -Dm755 "$B/out/rclone" "$D/bin/rclone"
  install -Dm644 "$S/rclone.1" "$D/share/man/man1/rclone.1"
  install -d "$D/share/bash-completion/completions" "$D/share/fish/vendor_completions.d" "$D/share/zsh/site-functions" "$D/share/doc/rclone"
  export RCLONE_CONFIG="$B/no-config"
  "$r" completion bash - > "$D/share/bash-completion/completions/rclone" || return 1
  "$r" completion fish - > "$D/share/fish/vendor_completions.d/rclone.fish" || return 1
  "$r" completion zsh - > "$D/share/zsh/site-functions/_rclone" || return 1
  install -m644 "$S/README.md" "$S/COPYING" "$S/MANUAL.txt" "$D/share/doc/rclone/"
  # github.com/cloudsoda/sddl (SMB) is LGPL-3.0, which refers to the text of the GPL-3.0
  install -m644 "$RECIPE_DIR/rclone/files/COPYING.GPL-3" "$D/share/doc/rclone/"
  go_cli_licenses .
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
