# hunspell-en 2026.02.25

> English Hunspell dictionaries (SCOWL): en_US, en_GB, en_GB-ize, en_CA, en_AU

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | see recipe.sh |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_hunspell_en`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `hunspell-en` (programs, shared libraries, run-time data) and `hunspell-en-dev` (headers, pkg-config/CMake files, static libraries; needs `hunspell-en`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`hunspell-en`](https://openqnx.github.io/oss/package/x86_64/hunspell-en.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/hunspell-en.html)) · [`hunspell-en-dev`](https://openqnx.github.io/oss/package/x86_64/hunspell-en-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/hunspell-en-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add hunspell-en` (dependencies come along); one version: `apk add hunspell-en=<version>` | `apk del hunspell-en` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install hunspell-en` (dependencies first) | `oss-get remove hunspell-en` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`hunspell-en-dev` the same way, by its own name (`apk add hunspell-en-dev`, `oss-get install hunspell-en-dev`, by hand with its own file and list `hunspell-en-dev.list`); remove it before `hunspell-en`, which it needs.

```sh
# on the QNX target, as root
apk add hunspell-en hunspell-en-dev
apk add qnx-test-hunspell-en && /usr/local/bin/qnx-port-tests/test_hunspell_en    # its on-target test, from tests-8.0.6-<arch>
apk del hunspell-en hunspell-en-dev qnx-test-hunspell-en
```

By hand (B-2), from the release `packages-8.0.6-<arch>`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/hunspell-en.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/hunspell-en.list
rm var/lib/manual/hunspell-en.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild hunspell-en` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

No other component has to be built first.

### 2. Get the upstream source

Fetched by the recipe's `do_fetch` hook:

```bash
do_fetch() {
  local e f sum
  mkdir -p "$SRCROOT" "$WS/dist" || return 1
  for e in "${_ZIPS[@]}"; do
    read -r f sum <<<"$e"
    [ -f "$WS/dist/$f" ] || curl -fsSL --retry 3 -o "$WS/dist/$f" "$_REL/$f" || { rm -rf "$SRCROOT"; return 1; }
    echo "$sum  $WS/dist/$f" | sha256sum -c --status || { echo "checksum mismatch: $f"; rm -f "$WS/dist/$f"; rm -rf "$SRCROOT"; return 1; }
    # python3's zipfile: no unzip program needed on the build machine.
    python3 -I -m zipfile -e "$WS/dist/$f" "$SRCROOT/" || { rm -rf "$SRCROOT"; return 1; }
  done
}
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/hunspell-en; B=build/$QNX_ARCH/hunspell-en; mkdir -p $B
```

```bash
do_build() { :; }
```

```bash
do_install() {
  local h="$STAGE$PREFIX/share/hunspell" d="$STAGE$PREFIX/share/doc/hunspell-en" l
  mkdir -p "$h" "$d" || return 1
  for l in en_US en_CA en_AU en_GB-ize; do
    install -m644 "$S/$l.aff" "$h/$l.aff" && install -m644 "$S/$l.dic" "$h/$l.dic" || return 1
  done
  install -m644 "$S/en_GB-ise.aff" "$h/en_GB.aff" && install -m644 "$S/en_GB-ise.dic" "$h/en_GB.dic" &&
  for f in "$S"/README_*.txt; do install -m644 "$f" "$d/"; done
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- hunspell-en: the English Hunspell dictionaries from SCOWL (release 2026.02.25, SCOWL size 60; en_US/en_CA/en_AU are the official Hunspell ones) -- share/hunspell/en_US, en_GB (British, -ise spelling), en_GB-ize (Oxford -ize spelling), en_CA and en_AU, each an .aff and a .dic file. hunspell (1.7: $XDG_DATA_DIRS/hunspell, default /usr/local/share/hunspell) and nuspell find them by name: hunspell -d en_US. Plain data, the same on both architectures: nothing is compiled.
- Five release archives of SCOWL, each with its pinned checksum.
- hunspell: the program that reads them (nuspell reads them as well).
- en_GB-ise is installed as en_GB, the name programs ask for.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH hunspell-en`.

### 5. What it installs

15 files under `/usr/local`.

The complete list is `stage/<arch>/.manifest/hunspell-en` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa hunspell-en
ls dists/8.0/*/ | grep '^hunspell-en-'
```

This writes `hunspell-en-<ver>-r0.tar.gz` (run time) and `hunspell-en-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add hunspell-en
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/hunspell-en-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/hunspell-en-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_hunspell_en`](../../tests/src/) links hunspell-en the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-hunspell-en`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-hunspell-en
/usr/local/bin/qnx-port-tests/test_hunspell_en
```

```
== hunspell-en ==
  ok   ...
PASS hunspell-en
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_hunspell_en` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_hunspell_en`](../../tests/src/) -- a program linked against hunspell-en the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - five dictionaries in …
   - en_US.dic: … words
   - en_US.aff: SET UTF-8
   - hunspell -D finds …/en_US
   - en_US -l: 'recieve teh'
   - en_US: color/realize/center
   - en_GB (-ise): colour/realise/centre
   - en_GB-ize: colour/realize/centre
   - en_CA: colour/realize/centre
   - en_AU: colour/realise/centre
   - affix forms: messages, received, spelling, dictionaries, schedulers
   - -a: 'recieve' -> 'receive' suggested
   - -a: 'hello' correct (*)
   - stem (-s): received -> receive
   - morphology (-m): kernels -> st:kernel

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | hunspell-en 2026.02.25-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/aarch64le/hunspell-en-2026.02.25-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | hunspell-en 2026.02.25-r1 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/hunspell-en-2026.02.25-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | hunspell-en 2026.02.25-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/x86_64/hunspell-en-2026.02.25-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | hunspell-en 2026.02.25-r1 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/hunspell-en-2026.02.25-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **2026.02.25**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add hunspell-en=<version>`), sources in `ported/hunspell-en/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates hunspell-en`; port one with `scripts/port-update hunspell-en`.

<details><summary>recipe.sh</summary>

```bash
# hunspell-en: the English Hunspell dictionaries from SCOWL (release
# 2026.02.25, SCOWL size 60; en_US/en_CA/en_AU are the official Hunspell ones) --
# share/hunspell/en_US, en_GB (British, -ise spelling), en_GB-ize (Oxford
# -ize spelling), en_CA and en_AU, each an .aff and
# a .dic file. hunspell (1.7: $XDG_DATA_DIRS/hunspell, default
# /usr/local/share/hunspell) and nuspell find them by name: hunspell -d en_US.
# Plain data, the same on both architectures: nothing is compiled.
VERSION=2026.02.25
# Five release archives of SCOWL, each with its pinned checksum.
_REL=https://github.com/en-wl/wordlist/releases/download/rel-2026.02.25
_ZIPS=(
  "hunspell-en_US-2026.02.25.zip ac8e73310e951d88c52c2cf2ba54ceaca34f8486a81630ac8a75dc5f931179f9"
  "hunspell-en_GB-ise-2026.02.25.zip d6fbb91ae7824c52fb02f74d7bc2cd9092f130faec60f42326a59437fa7247a3"
  "hunspell-en_GB-ize-2026.02.25.zip c5bdd92fc1e21da7503939fe4139f36f28f01c18ac35e2fc90b526a1b7bfb099"
  "hunspell-en_CA-2026.02.25.zip 29fe0050408c35614f22bea84338b4256962c89f5ef25dac5038325bcb86f424"
  "hunspell-en_AU-2026.02.25.zip f85471593b9744f64298c02d07fb62d58926bf81fb5e4552e2bac645bfa401e0"
)
DEPS=""
# hunspell: the program that reads them (nuspell reads them as well).
RUNTIME_DEPS="hunspell"
BUILDSYS=custom
do_fetch() {
  local e f sum
  mkdir -p "$SRCROOT" "$WS/dist" || return 1
  for e in "${_ZIPS[@]}"; do
    read -r f sum <<<"$e"
    [ -f "$WS/dist/$f" ] || curl -fsSL --retry 3 -o "$WS/dist/$f" "$_REL/$f" || { rm -rf "$SRCROOT"; return 1; }
    echo "$sum  $WS/dist/$f" | sha256sum -c --status || { echo "checksum mismatch: $f"; rm -f "$WS/dist/$f"; rm -rf "$SRCROOT"; return 1; }
    # python3's zipfile: no unzip program needed on the build machine.
    python3 -I -m zipfile -e "$WS/dist/$f" "$SRCROOT/" || { rm -rf "$SRCROOT"; return 1; }
  done
}
do_build() { :; }
# en_GB-ise is installed as en_GB, the name programs ask for.
do_install() {
  local h="$STAGE$PREFIX/share/hunspell" d="$STAGE$PREFIX/share/doc/hunspell-en" l
  mkdir -p "$h" "$d" || return 1
  for l in en_US en_CA en_AU en_GB-ize; do
    install -m644 "$S/$l.aff" "$h/$l.aff" && install -m644 "$S/$l.dic" "$h/$l.dic" || return 1
  done
  install -m644 "$S/en_GB-ise.aff" "$h/en_GB.aff" && install -m644 "$S/en_GB-ise.dic" "$h/en_GB.dic" &&
  for f in "$S"/README_*.txt; do install -m644 "$f" "$d/"; done
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
