# gemini-cli 0.74.1

> Gemini CLI, an AI agent for the terminal (needs a Google account or API key, and network access)

**🟡 Runtime-standalone** — Needs other components **to build** (listed below), but what it installs runs on the target **on its own**.

| | |
|---|---|
| Upstream | https://registry.npmjs.org/@google/gemini-cli/-/gemini-cli-0.74.1.tgz |
| SHA-256 | `12d15ca4ec5e94022ef7a82ea18328beb3c785d3cdb5fc1c42504f84bf2ae412` |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | [`nodejs`](../nodejs/) |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_gemini_cli`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `gemini-cli`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`gemini-cli`](https://openqnx.github.io/oss/package/x86_64/gemini-cli.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/gemini-cli.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add gemini-cli` (dependencies come along); one version: `apk add gemini-cli=<version>` | `apk del gemini-cli` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install gemini-cli` (dependencies first) | `oss-get remove gemini-cli` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-gemini-cli && /usr/local/bin/qnx-port-tests/test_gemini_cli    # its on-target test, from tests-8.0.6-<arch>-g
apk del gemini-cli qnx-test-gemini-cli
```

By hand (B-2), from the release `packages-8.0.6-<arch>-g`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-g/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/gemini-cli.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/gemini-cli.list
rm var/lib/manual/gemini-cli.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild gemini-cli` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (15 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild nodejs
```

<details><summary>Full build chain (15)</summary>

[`ada`](../ada/) [`brotli`](../brotli/) [`c-ares`](../c-ares/) [`icu`](../icu/) [`libffi`](../libffi/) [`libuv`](../libuv/) [`nghttp2`](../nghttp2/) [`nodejs`](../nodejs/) [`openssl`](../openssl/) [`rust`](../rust/) [`simdjson`](../simdjson/) [`simdutf`](../simdutf/) [`sqlite`](../sqlite/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
URL=https://registry.npmjs.org/@google/gemini-cli/-/gemini-cli-0.74.1.tgz
mkdir -p dist src/gemini-cli
curl -fL -o dist/$(basename $URL) $URL
echo "12d15ca4ec5e94022ef7a82ea18328beb3c785d3cdb5fc1c42504f84bf2ae412  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/gemini-cli --strip-components=1
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/gemini-cli; B=build/$QNX_ARCH/gemini-cli; mkdir -p $B
```

```bash
do_build() { :; }
```

```bash
do_install() { install -d "$STAGE$PREFIX/$GEMINI_MOD" "$STAGE$PREFIX/bin" && cp -a "$S/." "$STAGE$PREFIX/$GEMINI_MOD/" && \
  rm -f "$STAGE$PREFIX/$GEMINI_MOD/.qnxbuild-source" && \
  gemini_prune_chunks "$STAGE$PREFIX/$GEMINI_MOD/bundle" && \
  printf '{\n  "general": {\n    "enableAutoUpdate": false\n  }\n}\n' > "$STAGE$PREFIX/$GEMINI_MOD/system-defaults.json" && \
  rm -f "$STAGE$PREFIX/bin/gemini" && gemini_launcher "$STAGE$PREFIX/bin/gemini"; }
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- Gemini CLI, Google's command-line AI agent for the Gemini models (JavaScript; runs on the target's Node.js). It needs a Google account or an API key, and a network connection: without them only --version, --help and the settings/extension subcommands do anything. The package is the npm release as published: one esbuild bundle (bundle/) with every JavaScript dependency inside it and no node_modules. Nothing is compiled, so both architectures get the same files. The release names three native addons as optional dependencies: node-pty and @lydell/node-pty (pseudo-terminals for the shell tool; the latter with five per-platform prebuilt packages, eight entries in all) and @github/keytar (the desktop keyring). They are not part of the tarball and are not installed here; the bundle loads them with import() inside try/catch and falls back to child_process and to its encrypted credentials file.
- bash: the agent's shell tool runs every command as "bash -c <command>".
- Where npm install -g would put it.
- The release carries the chunks of several esbuild runs: 96 *.js files at the top of bundle/, of which bundle/gemini.js reaches 42 (27.0 MB). The other 54 (70.4 MB) cannot be reached from gemini.js: they import each other, but no file that stays names one of them. Most are same-sized copies of kept chunks under other hash names; eight have no kept chunk of the same size. Keep a top-level file only if its file name occurs in a file already kept, starting from gemini.js (esbuild writes chunk imports as literal "./name.js" strings). The directories under bundle/ (the worker, the bundled DevTools MCP server, documentation, examples, policies) are left as released. Fails rather than installs if the entry point or the expected shape is not there, so a release laid out differently is noticed.
- bin/gemini is a small sh launcher, not a link to bundle/gemini.js: that starts with "#!/usr/bin/env node", and a QNX image has no /usr/bin/env. What the launcher sets (the approach of the QNX launcher for Gemini CLI, github.com/qnx/gemini-cli-qnx, Apache-2.0, done here with the bundle's own environment switches and no module-loader hook): - GEMINI_CLI_NO_RELAUNCH=1: by default the CLI starts itself a second time with --max-old-space-size set to half of the RAM; the QNX launcher's notes report a V8 allocation failure in that second node on a QNX virtual machine. The CLI then runs in the first process. It asks for a restart (after a login or a trust change) with exit status 199, which the parent process would have handled; the launcher's loop does that instead. - GEMINI_PTY_INFO=child_process: do not look for the node-pty addons; the shell tool uses child_process. Kept if already set. - GEMINI_FORCE_FILE_STORAGE=true: do not look for the keyring addon; credentials go to the encrypted file under ~/.gemini. Kept if already set. - GEMINI_CLI_SYSTEM_DEFAULTS_PATH: the package's own defaults file, which turns off the automatic update. The CLI would otherwise take itself for a global npm install and run "npm install -g @google/gemini-cli@<new>" in the background, replacing the packaged files. The notice about a new release stays. System defaults are the lowest settings layer, so the user's settings.json still overrides it; not set if the variable is already set or /etc/gemini-cli/system-defaults.json exists.
- !/bin/sh gemini launcher: runs the Gemini CLI bundle with the node next to it (no /usr/bin/env on QNX), in one process, and restarts it when it asks to.
- One process: no relaunch with a larger V8 heap (reported to fail on QNX).
- No pseudo-terminal or keyring addons in this package.
- Packaged install: no self-update through npm unless the user enables it.
- Exit status 199 is the CLI's request to be started again.
- .qnxbuild-source is the build's own stamp in the source directory, not a file of the release.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH gemini-cli`.

### 5. What it installs

421 files under `/usr/local`, 1 programs.

```
/usr/local/bin/gemini
```

The complete list is `stage/<arch>/.manifest/gemini-cli` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa gemini-cli
ls dists/8.0/*/ | grep '^gemini-cli-'
```

This writes `gemini-cli-<ver>-r0.tar.gz` (run time), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add gemini-cli
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/gemini-cli-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/gemini-cli-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_gemini_cli`](../../tests/src/) links gemini-cli the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-gemini-cli`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-g`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-gemini-cli
/usr/local/bin/qnx-port-tests/test_gemini_cli
```

```
== gemini-cli ==
  ok   ...
PASS gemini-cli
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_gemini_cli` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_gemini_cli`](../../tests/src/) -- a program linked against gemini-cli the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - bin/gemini is an sh launcher
   - bundle/gemini.js, package.json and LICENSE installed
   - system-defaults.json turns the automatic update off
   - no native addons (*.node) in the package
   - the chunks bundle/gemini.js imports are all installed
   - --version prints the package version and exits 0
   - -v is the same
   - --help exits 0
   - --help shows the usage line
   - --help lists the options and the mcp/extensions commands
   - mcp --help: Manage MCP servers
   - mcp list: No MCP servers configured.
   - extensions list: No extensions installed.
   - unknown option: status 1 and the help text
   - unknown option is named (Unknown argument...)
   - -p with -i is refused
   - --output-format xml is refused with the choices
   - no key, no account: 'Please set an Auth method' and a failure status
   - the message names GEMINI_API_KEY
   - the same error as JSON with --output-format json
   - no credentials file written
   - launcher restarts on status 199 (3 runs) and returns the final status 7
   - launcher passes the bundle path and the arguments unchanged
   - launcher sets GEMINI_CLI_NO_RELAUNCH=1, GEMINI_PTY_INFO=child_process, GEMINI_FORCE_FILE_STORAGE=true
   - launcher points GEMINI_CLI_SYSTEM_DEFAULTS_PATH at the package's defaults file
   - ... and 1 more

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gemini-cli 0.74.1-r0 | ✅ PASS | 2026-12-30 | [log](../../tests/logs/8.0.6/aarch64le/gemini-cli-0.74.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gemini-cli 0.74.1-r2 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/gemini-cli-0.74.1-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gemini-cli 0.74.1-r0 | ✅ PASS | 2026-12-30 | [log](../../tests/logs/8.0.6/x86_64/gemini-cli-0.74.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gemini-cli 0.74.1-r2 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/gemini-cli-0.74.1-r2.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **0.74.1**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add gemini-cli=<version>`), sources in `ported/gemini-cli/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates gemini-cli`; port one with `scripts/port-update gemini-cli`.

<details><summary>recipe.sh</summary>

```bash
# Gemini CLI, Google's command-line AI agent for the Gemini models
# (JavaScript; runs on the target's Node.js). It needs a Google account or an
# API key, and a network connection: without them only --version, --help and
# the settings/extension subcommands do anything.
# The package is the npm release as published: one esbuild bundle (bundle/)
# with every JavaScript dependency inside it and no node_modules. Nothing is
# compiled, so both architectures get the same files.
# The release names three native addons as optional dependencies: node-pty and
# @lydell/node-pty (pseudo-terminals for the shell tool; the latter with five
# per-platform prebuilt packages, eight entries in all) and @github/keytar
# (the desktop keyring). They are not part of the tarball and are not
# installed here; the bundle loads them with import() inside try/catch and
# falls back to child_process and to its encrypted credentials file.
VERSION=0.74.1
TARBALL=https://registry.npmjs.org/@google/gemini-cli/-/gemini-cli-0.74.1.tgz
SHA256=12d15ca4ec5e94022ef7a82ea18328beb3c785d3cdb5fc1c42504f84bf2ae412
DEPS="nodejs"
# bash: the agent's shell tool runs every command as "bash -c <command>".
RUNTIME_DEPS="nodejs bash"
BUILDSYS=custom
do_build() { :; }
# Where npm install -g would put it.
GEMINI_MOD=lib/node_modules/@google/gemini-cli
# The release carries the chunks of several esbuild runs: 96 *.js files at
# the top of bundle/, of which bundle/gemini.js reaches 42 (27.0 MB). The
# other 54 (70.4 MB) cannot be reached from gemini.js: they import each
# other, but no file that stays names one of them. Most are same-sized
# copies of kept chunks under other hash names; eight have no kept chunk of
# the same size. Keep a top-level file only if its file name occurs in a file
# already kept, starting from gemini.js (esbuild writes chunk imports as
# literal "./name.js" strings). The directories under bundle/ (the worker,
# the bundled DevTools MCP server, documentation, examples, policies) are
# left as released. Fails rather than installs if the entry point or the
# expected shape is not there, so a release laid out differently is noticed.
gemini_prune_chunks() {
  ( cd "$1" && [ -f gemini.js ] || exit 1
    keep=" gemini.js "; todo=gemini.js
    while [ -n "$todo" ]; do
      next=
      for n in $(cat $todo | grep -oE '[A-Za-z0-9_-]+\.js' | sort -u); do
        case "$keep" in *" $n "*) continue;; esac
        [ -f "$n" ] || continue
        keep="$keep$n "; next="$next $n"
      done
      todo=$next
    done
    kept=0
    for f in *.js; do
      case "$keep" in *" $f "*) kept=$((kept+1));; *) rm -f "$f";; esac
    done
    echo "gemini-cli: kept $kept top-level bundle files"
    [ "$kept" -ge 10 ] )
}
# bin/gemini is a small sh launcher, not a link to bundle/gemini.js: that
# starts with "#!/usr/bin/env node", and a QNX image has no /usr/bin/env.
# What the launcher sets (the approach of the QNX launcher for Gemini CLI,
# github.com/qnx/gemini-cli-qnx, Apache-2.0, done here with the bundle's own
# environment switches and no module-loader hook):
#  - GEMINI_CLI_NO_RELAUNCH=1: by default the CLI starts itself a second time
#    with --max-old-space-size set to half of the RAM; the QNX launcher's
#    notes report a V8 allocation failure in that second node on a QNX
#    virtual machine. The CLI then runs in the first process. It
#    asks for a restart (after a login or a trust change) with exit status
#    199, which the parent process would have handled; the launcher's loop
#    does that instead.
#  - GEMINI_PTY_INFO=child_process: do not look for the node-pty addons; the
#    shell tool uses child_process. Kept if already set.
#  - GEMINI_FORCE_FILE_STORAGE=true: do not look for the keyring addon;
#    credentials go to the encrypted file under ~/.gemini. Kept if already set.
#  - GEMINI_CLI_SYSTEM_DEFAULTS_PATH: the package's own defaults file, which
#    turns off the automatic update. The CLI would otherwise take itself for
#    a global npm install and run "npm install -g @google/gemini-cli@<new>"
#    in the background, replacing the packaged files. The notice about a new
#    release stays. System defaults are the lowest settings layer, so the
#    user's settings.json still overrides it; not set if the variable is
#    already set or /etc/gemini-cli/system-defaults.json exists.
gemini_launcher() {
  cat > "$1" <<'EOF'
#!/bin/sh
# gemini launcher: runs the Gemini CLI bundle with the node next to it (no
# /usr/bin/env on QNX), in one process, and restarts it when it asks to.
d=$(dirname "$0")
m="$d/../lib/node_modules/@google/gemini-cli"
# One process: no relaunch with a larger V8 heap (reported to fail on QNX).
GEMINI_CLI_NO_RELAUNCH=1; export GEMINI_CLI_NO_RELAUNCH
# No pseudo-terminal or keyring addons in this package.
: "${GEMINI_PTY_INFO:=child_process}"; export GEMINI_PTY_INFO
: "${GEMINI_FORCE_FILE_STORAGE:=true}"; export GEMINI_FORCE_FILE_STORAGE
# Packaged install: no self-update through npm unless the user enables it.
if [ -z "$GEMINI_CLI_SYSTEM_DEFAULTS_PATH" ] && [ ! -f /etc/gemini-cli/system-defaults.json ]; then
  GEMINI_CLI_SYSTEM_DEFAULTS_PATH="$m/system-defaults.json"; export GEMINI_CLI_SYSTEM_DEFAULTS_PATH
fi
# Exit status 199 is the CLI's request to be started again.
while :; do
  "$d/node" "$m/bundle/gemini.js" "$@"
  rc=$?
  [ "$rc" -eq 199 ] || exit "$rc"
done
EOF
  chmod 755 "$1"
}
# .qnxbuild-source is the build's own stamp in the source directory, not a
# file of the release.
do_install() { install -d "$STAGE$PREFIX/$GEMINI_MOD" "$STAGE$PREFIX/bin" && cp -a "$S/." "$STAGE$PREFIX/$GEMINI_MOD/" && \
  rm -f "$STAGE$PREFIX/$GEMINI_MOD/.qnxbuild-source" && \
  gemini_prune_chunks "$STAGE$PREFIX/$GEMINI_MOD/bundle" && \
  printf '{\n  "general": {\n    "enableAutoUpdate": false\n  }\n}\n' > "$STAGE$PREFIX/$GEMINI_MOD/system-defaults.json" && \
  rm -f "$STAGE$PREFIX/bin/gemini" && gemini_launcher "$STAGE$PREFIX/bin/gemini"; }
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
