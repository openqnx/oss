# restic 0.20.0

> Fast, encrypted and deduplicating backup program

**🟡 Runtime-standalone** — Needs other components **to build** (listed below), but what it installs runs on the target **on its own**.

| | |
|---|---|
| Upstream | https://github.com/restic/restic.git (tag `v0.20.0`) |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | [`go`](../go/) |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_restic`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `restic` (programs, shared libraries, run-time data) and `restic-dev` (headers, pkg-config/CMake files, static libraries; needs `restic`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`restic`](https://openqnx.github.io/oss/package/x86_64/restic.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/restic.html)) · [`restic-dev`](https://openqnx.github.io/oss/package/x86_64/restic-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/restic-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add restic` (dependencies come along); one version: `apk add restic=<version>` | `apk del restic` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install restic` (dependencies first) | `oss-get remove restic` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`restic-dev` the same way, by its own name (`apk add restic-dev`, `oss-get install restic-dev`, by hand with its own file and list `restic-dev.list`); remove it before `restic`, which it needs.

```sh
# on the QNX target, as root
apk add restic restic-dev
apk add qnx-test-restic && /usr/local/bin/qnx-port-tests/test_restic    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del restic restic-dev qnx-test-restic
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/restic.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/restic.list
rm var/lib/manual/restic.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild restic` performs exactly the same steps (2–5) in one command.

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
git clone --depth 1 -b v0.20.0 --recurse-submodules --shallow-submodules \
    https://github.com/restic/restic.git src/restic
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/restic; B=build/$QNX_ARCH/restic; mkdir -p $B
```

```bash
do_patch() { go_cli_patch; }
```

```bash
do_configure() { :; }
```

```bash
do_build() { go_cli_build restic ./cmd/restic; }
```

```bash
do_install() {
  local D="$STAGE$PREFIX"
  install -Dm755 "$B/out/restic" "$D/bin/restic"
  install -d "$D/share/man/man1" "$D/share/doc/restic"
  install -m644 "$S"/doc/man/*.1 "$D/share/man/man1/"
  rm -f "$D/share/man/man1/restic-mount.1" "$D/share/man/man1/restic-self-update.1"
  install -Dm644 "$S/doc/bash-completion.sh" "$D/share/bash-completion/completions/restic"
  install -Dm644 "$S/doc/fish-completion.fish" "$D/share/fish/vendor_completions.d/restic.fish"
  install -Dm644 "$S/doc/zsh-completion.zsh" "$D/share/zsh/site-functions/_restic"
  install -m644 "$S/README.md" "$S/CHANGELOG.md" "$S/LICENSE" "$D/share/doc/restic/"
  go_cli_licenses ./cmd/restic
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- restic: encrypted, deduplicated backups: "restic init", "backup", "snapshots", "restore", "check", "forget --prune"; the repository is a local directory or lies on SFTP, S3, Azure, Google Cloud, Backblaze B2, a REST server or whatever rclone reaches. Pure Go (no cgo), built with the QNX-enabled Go toolchain of ports/go (hosttools/go-qnx, from ports/go-cross); go.sum pins the modules (files/go-cli.sh). golang.org/x/sys/unix gets QNX files (files/xsys-unix-qnx). - No "restic self-update": upstream has it only with the build tag "selfupdate". restic itself never looks for a new version. - "restic mount" needs FUSE, which QNX does not have: the command is absent, as on Windows. Extended attributes are not saved (QNX has no such calls).

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH restic`.

### 5. What it installs

43 files under `/usr/local`, 1 programs.

```
/usr/local/bin/restic
```

The complete list is `stage/<arch>/.manifest/restic` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa restic
ls dists/8.0/*/ | grep '^restic-'
```

This writes `restic-<ver>-r0.tar.gz` (run time) and `restic-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add restic
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/restic-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/restic-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_restic`](../../tests/src/) links restic the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-restic`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-restic
/usr/local/bin/qnx-port-tests/test_restic
```

```
== restic ==
  ok   ...
PASS restic
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_restic` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_restic`](../../tests/src/) -- a program linked against restic the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - version: …
   - its libraries load (ldd)
   - --help prints its help
   - init
   - backup
   - two identical 4 MiB files are stored once (… KiB)
   - snapshots --json
   - ls latest
   - restore: identical contents
   - restore: modes and owners
   - restore: the symbolic link
   - restore: the modification time
   - second backup: 1 new file, 4 unmodified
   - 2 snapshots
   - diff shows the new file
   - find
   - --exclude '*.bin'
   - forget --keep-last 1 --prune
   - prune freed the space (… KiB left)
   - check --read-data
   - a wrong password is refused
   - check --read-data finds a damaged pack
   - no self-update command in this build

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | restic 0.20.0-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/aarch64le/restic-0.20.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | restic 0.20.0-r0 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/restic-0.20.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | restic 0.20.0-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/restic-0.20.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | restic 0.20.0-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/restic-0.20.0-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **0.20.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add restic=<version>`), sources in `ported/restic/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates restic`; port one with `scripts/port-update restic`.

<details><summary>recipe.sh</summary>

```bash
# restic: encrypted, deduplicated backups: "restic init", "backup", "snapshots",
# "restore", "check", "forget --prune"; the repository is a local directory or
# lies on SFTP, S3, Azure, Google Cloud, Backblaze B2, a REST server or
# whatever rclone reaches.
# Pure Go (no cgo), built with the QNX-enabled Go toolchain of ports/go
# (hosttools/go-qnx, from ports/go-cross); go.sum pins the modules
# (files/go-cli.sh). golang.org/x/sys/unix gets QNX files (files/xsys-unix-qnx).
# - No "restic self-update": upstream has it only with the build tag
#   "selfupdate". restic itself never looks for a new version.
# - "restic mount" needs FUSE, which QNX does not have: the command is absent,
#   as on Windows. Extended attributes are not saved (QNX has no such calls).
VERSION=0.20.0; GIT=https://github.com/restic/restic.git; REF=v0.20.0
COMMIT=9c88ff768f10c192dc6a87619a65a16374080e33
DEPS="go"
BUILDSYS=custom
GO_LDFLAGS="-X main.version=0.20.0"
GO_QNX_TAGS="golang.org/x/term term_unix.go term_unix_bsd.go -term_unsupported.go
github.com/pkg/sftp attrs_unix.go ls_unix.go
github.com/Azure/azure-sdk-for-go/sdk/storage/azblob/internal/shared mmf_unix.go
internal/fs node_noxattr.go
internal/ui/signals signals_sysv.go"
source "$RECIPE_DIR/restic/files/go-cli.sh"
do_patch() { go_cli_patch; }
do_configure() { :; }
do_build() { go_cli_build restic ./cmd/restic; }
do_install() {
  local D="$STAGE$PREFIX"
  install -Dm755 "$B/out/restic" "$D/bin/restic"
  install -d "$D/share/man/man1" "$D/share/doc/restic"
  install -m644 "$S"/doc/man/*.1 "$D/share/man/man1/"
  rm -f "$D/share/man/man1/restic-mount.1" "$D/share/man/man1/restic-self-update.1"
  install -Dm644 "$S/doc/bash-completion.sh" "$D/share/bash-completion/completions/restic"
  install -Dm644 "$S/doc/fish-completion.fish" "$D/share/fish/vendor_completions.d/restic.fish"
  install -Dm644 "$S/doc/zsh-completion.zsh" "$D/share/zsh/site-functions/_restic"
  install -m644 "$S/README.md" "$S/CHANGELOG.md" "$S/LICENSE" "$D/share/doc/restic/"
  go_cli_licenses ./cmd/restic
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
