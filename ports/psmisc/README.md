# psmisc 23.7

> killall: send a signal to all processes with a given name

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://gitlab.com/psmisc/psmisc.git (tag `v23.7`) |
| Build system | custom (see recipe) |
| QNX patches | 1 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_psmisc`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `psmisc` (programs, shared libraries, run-time data) and `psmisc-dev` (headers, pkg-config/CMake files, static libraries; needs `psmisc`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`psmisc`](https://openqnx.github.io/oss/package/x86_64/psmisc.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/psmisc.html)) · [`psmisc-dev`](https://openqnx.github.io/oss/package/x86_64/psmisc-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/psmisc-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add psmisc` (dependencies come along); one version: `apk add psmisc=<version>` | `apk del psmisc` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install psmisc` (dependencies first) | `oss-get remove psmisc` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`psmisc-dev` the same way, by its own name (`apk add psmisc-dev`, `oss-get install psmisc-dev`, by hand with its own file and list `psmisc-dev.list`); remove it before `psmisc`, which it needs.

```sh
# on the QNX target, as root
apk add psmisc psmisc-dev
apk add qnx-test-psmisc && /usr/local/bin/qnx-port-tests/test_psmisc    # its on-target test, from tests-8.0.6-<arch>-p
apk del psmisc psmisc-dev qnx-test-psmisc
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/psmisc.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/psmisc.list
rm var/lib/manual/psmisc.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild psmisc` performs exactly the same steps (2–5) in one command.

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
git clone --depth 1 -b v23.7 --recurse-submodules --shallow-submodules \
    https://gitlab.com/psmisc/psmisc.git src/psmisc
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/psmisc < ports/psmisc/patches/0001-qnx-process-info.patch
```

**[`0001-qnx-process-info.patch`](patches/0001-qnx-process-info.patch)** — QNX: killall reads the process manager, not Linux's /proc files

> killall takes the name, owner and start time of each process from
> /proc/PID/stat and status, the executable from the link /proc/PID/exe, and
> opens them relative to a descriptor of the directory /proc/PID. QNX has
> none of these files: every process was skipped and killall ended with
> "/proc lacks process entries". On QNX the descriptor kept for a process is
> its /proc/PID/ctl instead; DCMD_PROC_INFO on it gives the owner and the
> start time (a time of day in ns, so the age is the clock minus it, no
> /proc/uptime), /proc/PID/exefile holds the path of the executable, whose
> last component is the name, and /proc/PID/cmdline is opened by its path.
> A name on QNX is whole: the rule for names cut at 15 characters is switched
> off, since it would let a longer NAME match a process whose name is exactly
> its first 15 characters. A NAME with a slash is compared with the
> executable as before (same file, or else the same path).
>
> -n and -Z end with a message: QNX has neither namespaces nor security
> contexts, and without the files they read -Z would select every process.
>
> ---

Touches: `src/killall.c` · Upstream status: Pending

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/psmisc; B=build/$QNX_ARCH/psmisc; mkdir -p $B
```

```bash
do_build() {
  cd "$S" && LC_ALL=C "$QNX_HOST/usr/bin/$QNX_TRIPLE-gcc" -E -dM src/signames.c |
    LC_ALL=C tr -s '\t ' ' ' | LC_ALL=C sort -n -k 3 |
    sed -n 's:#define SIG\([A-Z][A-Z]*[0-9]*\) \([0-9][0-9]*\).*$:{ \2,"\1" },:p' |
    grep -v '[0-9][0-9][0-9]' > "$B/signames.h" &&
  grep -q '^{ 1,"HUP" },$' "$B/signames.h" &&
  qcc -V$QCC_TARGET -D_QNX_SOURCE -O2 -Wall -DVERSION="\"$VERSION\"" -I"$B" -Isrc \
    -o "$B/killall" src/killall.c src/signals.c -lregex
}
```

```bash
do_install() {
  install -d "$STAGE$PREFIX/bin" "$STAGE$PREFIX/share/man/man1" &&
  install -m755 "$B/killall" "$STAGE$PREFIX/bin/" &&
  install -m644 "$S/doc/killall.1" "$STAGE$PREFIX/share/man/man1/"
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- PSmisc's killall: sends a signal to every process with a given name (or executable path, regular expression, owner, age), as on Linux. Only killall is built. The other programs of PSmisc read Linux-only parts of /proc or use ptrace (fuser, peekfd, prtstat, pslog), and its pstree would take the file names of the pstree component, which is a different program. No configure run: killall is two C files, and the Autotools files of the git tree would first have to be generated with autopoint. What configure would have decided is given here: the version, and no message catalogs (the texts are the English ones of the source).
- signames.h, the table of signal names, is made from the target's <signal.h> the way upstream's Makefile.am does it: the SIG* macros with a plain number. The GCC driver prints them (-dM); the result must start with HUP. Compiled from inside the source tree so that no build path gets into the program; regcomp() is in libregex.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH psmisc`.

### 5. What it installs

2 files under `/usr/local`, 1 programs.

```
/usr/local/bin/killall
```

The complete list is `stage/<arch>/.manifest/psmisc` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa psmisc
ls dists/8.0/*/ | grep '^psmisc-'
```

This writes `psmisc-<ver>-r0.tar.gz` (run time) and `psmisc-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add psmisc
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/psmisc-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/psmisc-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_psmisc`](../../tests/src/) links psmisc the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-psmisc`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-p`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-psmisc
/usr/local/bin/qnx-port-tests/test_psmisc
```

```
== psmisc ==
  ok   ...
PASS psmisc
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_psmisc` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_psmisc`](../../tests/src/) -- a program linked against psmisc the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - … is installed
   - own program file and a directory in /tmp (…)
   - copies of the test program in …
   - -V: killall (PSmisc) 23.7
   - --version
   - HUP INT QUIT ILL TRAP
   - -l: KILL, TERM, USR1, USR2, CONT
   - no arguments: usage, exit 1
   - the usage text lists the options
   - a name no process has: message, exit 1
   - -q: no message, exit 1
   - -s with an unknown signal name
   - killall … NAME: ended by signal … (got …, exit …)
   - -s 0: found, and the process goes on
   - the signal after the name
   - the named process ends
   - processes of another name go on
   - -v: two processes of one name reported
   - both got the signal
   - two names, one without process: the other ends, exit 1
   - two names, both found: exit 0
   - a name of 15 characters: not the one that continues it
   - a name of 17 characters: not its first 15
   - the longer name again: no process, the 15-character one goes on
   - the first 15 characters of a long name do not select it
   - ... and 28 more

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | psmisc 23.7-r0 | ✅ PASS | 2026-12-30 | [log](../../tests/logs/8.0.6/aarch64le/psmisc-23.7-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | psmisc 23.7-r0 | ✅ PASS | 2026-12-30 | [log](../../tests/logs/8.0.6/x86_64/psmisc-23.7-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **23.7**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add psmisc=<version>`), sources in `ported/psmisc/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates psmisc`; port one with `scripts/port-update psmisc`.

<details><summary>recipe.sh</summary>

```bash
# PSmisc's killall: sends a signal to every process with a given name (or
# executable path, regular expression, owner, age), as on Linux.
# Only killall is built. The other programs of PSmisc read Linux-only parts
# of /proc or use ptrace (fuser, peekfd, prtstat, pslog), and its pstree would
# take the file names of the pstree component, which is a different program.
# No configure run: killall is two C files, and the Autotools files of the
# git tree would first have to be generated with autopoint. What configure
# would have decided is given here: the version, and no message catalogs
# (the texts are the English ones of the source).
VERSION=23.7; GIT=https://gitlab.com/psmisc/psmisc.git; REF=v23.7
BUILDSYS=custom
# signames.h, the table of signal names, is made from the target's <signal.h>
# the way upstream's Makefile.am does it: the SIG* macros with a plain number.
# The GCC driver prints them (-dM); the result must start with HUP.
# Compiled from inside the source tree so that no build path gets into the
# program; regcomp() is in libregex.
do_build() {
  cd "$S" && LC_ALL=C "$QNX_HOST/usr/bin/$QNX_TRIPLE-gcc" -E -dM src/signames.c |
    LC_ALL=C tr -s '\t ' ' ' | LC_ALL=C sort -n -k 3 |
    sed -n 's:#define SIG\([A-Z][A-Z]*[0-9]*\) \([0-9][0-9]*\).*$:{ \2,"\1" },:p' |
    grep -v '[0-9][0-9][0-9]' > "$B/signames.h" &&
  grep -q '^{ 1,"HUP" },$' "$B/signames.h" &&
  qcc -V$QCC_TARGET -D_QNX_SOURCE -O2 -Wall -DVERSION="\"$VERSION\"" -I"$B" -Isrc \
    -o "$B/killall" src/killall.c src/signals.c -lregex
}
do_install() {
  install -d "$STAGE$PREFIX/bin" "$STAGE$PREFIX/share/man/man1" &&
  install -m755 "$B/killall" "$STAGE$PREFIX/bin/" &&
  install -m644 "$S/doc/killall.1" "$STAGE$PREFIX/share/man/man1/"
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
