# pstree 2.40

> Process viewer that prints the running processes as a tree

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://github.com/FredHucht/pstree.git (tag `v2.40`) |
| Build system | custom (see recipe) |
| QNX patches | 1 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_pstree`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `pstree` (programs, shared libraries, run-time data) and `pstree-dev` (headers, pkg-config/CMake files, static libraries; needs `pstree`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`pstree`](https://openqnx.github.io/oss/package/x86_64/pstree.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/pstree.html)) · [`pstree-dev`](https://openqnx.github.io/oss/package/x86_64/pstree-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/pstree-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add pstree` (dependencies come along); one version: `apk add pstree=<version>` | `apk del pstree` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install pstree` (dependencies first) | `oss-get remove pstree` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`pstree-dev` the same way, by its own name (`apk add pstree-dev`, `oss-get install pstree-dev`, by hand with its own file and list `pstree-dev.list`); remove it before `pstree`, which it needs.

```sh
# on the QNX target, as root
apk add pstree pstree-dev
apk add qnx-test-pstree && /usr/local/bin/qnx-port-tests/test_pstree    # its on-target test, from tests-8.0.6-<arch>-p
apk del pstree pstree-dev qnx-test-pstree
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/pstree.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/pstree.list
rm var/lib/manual/pstree.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild pstree` performs exactly the same steps (2–5) in one command.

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

```bash
git clone --depth 1 -b v2.40 --recurse-submodules --shallow-submodules \
    https://github.com/FredHucht/pstree.git src/pstree
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/pstree < ports/pstree/patches/0001-qnx-read-proc.patch
```

**[`0001-qnx-read-proc.patch`](patches/0001-qnx-read-proc.patch)** — QNX: read the process table directly

> pstree runs "ps" on systems it has no code for. A QNX image does not need to
> have ps, and QNX's has other columns than "ps -ef" of the HP-UX branch taken
> by default. Read /proc instead, as the Linux branch does: DCMD_PROC_INFO on
> /proc/PID/ctl gives parent, group, user and number of threads, and
> /proc/PID/cmdline the arguments (/proc/PID/exefile when there are none).
>
> ---

Touches: `pstree.c` · Upstream status: Pending

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/pstree; B=build/$QNX_ARCH/pstree; mkdir -p $B
```

```bash
do_build() { qcc -V$QCC_TARGET -D_QNX_SOURCE -O2 -o "$B/pstree" "$S/pstree.c"; }
```

```bash
do_install() {
  install -d "$STAGE$PREFIX/bin" "$STAGE$PREFIX/share/man/man1" &&
  install -m755 "$B/pstree" "$STAGE$PREFIX/bin/" &&
  install -m644 "$S/pstree.1" "$STAGE$PREFIX/share/man/man1/"
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- pstree: Fred Hucht's process tree viewer -- one C file, no libraries. It prints the processes as a tree with owner, number of threads and command line, and picks branches by user (-u), text (-s) or process (-p). This is not the pstree of psmisc: the options differ (see "pstree -h"). The upstream repository is https://github.com/FredHucht/pstree.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH pstree`.

### 5. What it installs

2 files under `/usr/local`, 1 programs.

```
/usr/local/bin/pstree
```

The complete list is `stage/<arch>/.manifest/pstree` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa pstree
ls dists/8.0/*/ | grep '^pstree-'
```

This writes `pstree-<ver>-r0.tar.gz` (run time) and `pstree-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add pstree
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/pstree-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/pstree-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_pstree`](../../tests/src/) links pstree the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-pstree`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-p`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-pstree
/usr/local/bin/qnx-port-tests/test_pstree
```

```
== pstree ==
  ok   ...
PASS pstree
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_pstree` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_pstree`](../../tests/src/) -- a program linked against pstree the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - the tree starts at process 1
   - … processes
   - no process twice
   - pid argument: starts there
   - -l 1: fewer lines
   - -u with an unknown user fails
   - -g 3: UTF-8 lines
   - -h: usage

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | pstree 2.40-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/pstree-2.40-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | pstree 2.40-r1 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/pstree-2.40-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | pstree 2.40-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/pstree-2.40-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | pstree 2.40-r1 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/pstree-2.40-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **2.40**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add pstree=<version>`), sources in `ported/pstree/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates pstree`; port one with `scripts/port-update pstree`.

<details><summary>recipe.sh</summary>

```bash
# pstree: Fred Hucht's process tree viewer -- one C file, no libraries. It
# prints the processes as a tree with owner, number of threads and command
# line, and picks branches by user (-u), text (-s) or process (-p).
# This is not the pstree of psmisc: the options differ (see "pstree -h").
# The upstream repository is https://github.com/FredHucht/pstree.
VERSION=2.40; GIT=https://github.com/FredHucht/pstree.git; REF=v2.40
BUILDSYS=custom
do_build() { qcc -V$QCC_TARGET -D_QNX_SOURCE -O2 -o "$B/pstree" "$S/pstree.c"; }
do_install() {
  install -d "$STAGE$PREFIX/bin" "$STAGE$PREFIX/share/man/man1" &&
  install -m755 "$B/pstree" "$STAGE$PREFIX/bin/" &&
  install -m644 "$S/pstree.1" "$STAGE$PREFIX/share/man/man1/"
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
