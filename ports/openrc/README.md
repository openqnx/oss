# openrc 0.64.4

> Dependency-based service manager (rc-service, rc-update, rc-status, start-stop-daemon)

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://github.com/OpenRC/openrc.git (tag `0.64.4`) |
| Build system | Meson |
| QNX patches | 1 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_openrc`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `openrc` (programs, shared libraries, run-time data) and `openrc-dev` (headers, pkg-config/CMake files, static libraries; needs `openrc`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`openrc`](https://openqnx.github.io/oss/package/x86_64/openrc.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/openrc.html)) · [`openrc-dev`](https://openqnx.github.io/oss/package/x86_64/openrc-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/openrc-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add openrc` (dependencies come along); one version: `apk add openrc=<version>` | `apk del openrc` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install openrc` (dependencies first) | `oss-get remove openrc` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`openrc-dev` the same way, by its own name (`apk add openrc-dev`, `oss-get install openrc-dev`, by hand with its own file and list `openrc-dev.list`); remove it before `openrc`, which it needs.

```sh
# on the QNX target, as root
apk add openrc openrc-dev
apk add qnx-test-openrc && /usr/local/bin/qnx-port-tests/test_openrc    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del openrc openrc-dev qnx-test-openrc
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/openrc.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/openrc.list
rm var/lib/manual/openrc.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild openrc` performs exactly the same steps (2–5) in one command.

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
git clone --depth 1 -b 0.64.4 --recurse-submodules --shallow-submodules \
    https://github.com/OpenRC/openrc.git src/openrc
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/openrc < ports/openrc/patches/0001-qnx-port.patch
```

**[`0001-qnx-port.patch`](patches/0001-qnx-port.patch)** — QNX's own port of OpenRC (qnx-ports/openrc, tag qnx-0.63.1_p3, the package oss.qnx.com ships) carried onto 0.64.4: 'qnx' as an operating system in the build (no Linux or BSD init scripts; fstabinfo, mountinfo and openrc-init left out -- QNX has no fstab or mount table in that form and its own init), the Linux /proc way of finding a service's processes, <unix.h> for openpty, <sys/memstream.h> for open_memstream, O_DIRECTORY when checkpath opens directories (with fchmodat/fchownat on the name), and services started at priority 20 with on -p. Changed and added for 0.64.4, each found running services on QNX: the service state in /var/run/openrc instead of /run/openrc (the root file system is read-only and has no /run); /proc/boot and /system/bin in openrc's own PATH (where QNX keeps its commands); LD_LIBRARY_PATH kept in the environment openrc passes to services (programs under /usr/local find their libraries through it); symlink() retried in the link's real directory when it fails with ENOSYS (QNX makes no symbolic link through a path that goes through a process-manager link, as /usr/local and /var do); QNX sh's stop and suspend aliases dropped before service scripts are read (their stop() would not parse); strchrnul, a GNU extension QNX's libc lacks, as an inline function; the SDP's libmemstream.a linked statically (images do not always carry libmemstream.so.1); and the run levels installed as empty directories, since no service scripts are installed for QNX for them to link to.

Touches: `init.d/meson.build`, `meson.build`, `runlevels/meson.build`, `sh/functions.sh.in`, `sh/gendepends.sh.in`, `sh/openrc-run.sh.in` … · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/openrc; B=build/$QNX_ARCH/openrc; mkdir -p $B
```

```bash
do_install() {
  DESTDIR="$STAGE" ninja -C "$B" install
  for r in boot default nonetwork shutdown sysinit; do : > "$STAGE$PREFIX/etc/runlevels/$r/.keep"; done
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- openrc: a dependency-based service manager (init scripts with depend(), rc-service, rc-update, rc-status, start-stop-daemon, supervise-daemon), run on top of QNX's own startup. Ported by request; see ports/openrc/README.md. Carries QNX's own port (qnx-ports/openrc, the package oss.qnx.com ships) onto 0.64.4 as one patch. No Linux or BSD service scripts are installed (they manage /proc, devfs, mounts and kernel modules), and neither are openrc-init, fstabinfo and mountinfo: QNX starts from its own startup scripts and has no fstab. Under $PREFIX like every port: commands in bin and sbin, services and run levels in $PREFIX/etc (the run levels start empty), state in /run/openrc. No PAM, SELinux or audit (Linux only). openrc clears the environment before it runs a service; on QNX it keeps LD_LIBRARY_PATH (the patch), which /usr/local programs need for their libraries. The run-level directories start empty; a .keep in each (openrc skips dot files) keeps them in the package, which leaves out empty directories.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH openrc`.

### 5. What it installs

206 files under `/usr/local`: 4 shared-library entries, 8 programs, 2 headers.

```
/usr/local/lib/libeinfo.so
/usr/local/lib/libeinfo.so.1
/usr/local/lib/librc.so
/usr/local/lib/librc.so.1
/usr/local/bin/rc-environ
/usr/local/bin/rc-status
/usr/local/sbin/openrc
/usr/local/sbin/openrc-run
/usr/local/sbin/rc-service
/usr/local/sbin/rc-update
/usr/local/sbin/start-stop-daemon
/usr/local/sbin/supervise-daemon
```

The complete list is `stage/<arch>/.manifest/openrc` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa openrc
ls dists/8.0/*/ | grep '^openrc-'
```

This writes `openrc-<ver>-r0.tar.gz` (run time) and `openrc-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add openrc
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/openrc-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/openrc-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_openrc`](../../tests/src/) links openrc the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-openrc`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-openrc
/usr/local/bin/qnx-port-tests/test_openrc
```

```
== openrc ==
  ok   ...
PASS openrc
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_openrc` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_openrc`](../../tests/src/) -- a program linked against openrc the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - replace with a real check

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | openrc 0.64.4-r0 | ❌ FAIL | 2026-12-05 | [log](../../tests/logs/8.0.6/aarch64le/openrc-0.64.4-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | openrc 0.64.4-r1 | ❌ FAIL | 2026-12-05 | [log](../../tests/logs/8.0.6/aarch64le/openrc-0.64.4-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | openrc 0.64.4-r4 | ✅ PASS | 2026-12-05 | [log](../../tests/logs/8.0.6/aarch64le/openrc-0.64.4-r4.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | openrc 0.64.4-r0 | ❌ FAIL | 2026-12-05 | [log](../../tests/logs/8.0.6/x86_64/openrc-0.64.4-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | openrc 0.64.4-r1 | ❌ FAIL | 2026-12-05 | [log](../../tests/logs/8.0.6/x86_64/openrc-0.64.4-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | openrc 0.64.4-r4 | ✅ PASS | 2026-12-05 | [log](../../tests/logs/8.0.6/x86_64/openrc-0.64.4-r4.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **0.64.4**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add openrc=<version>`), sources in `ported/openrc/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates openrc`; port one with `scripts/port-update openrc`.

<details><summary>recipe.sh</summary>

```bash
# openrc: a dependency-based service manager (init scripts with depend(),
# rc-service, rc-update, rc-status, start-stop-daemon, supervise-daemon), run
# on top of QNX's own startup. Ported by request; see ports/openrc/README.md.
# Carries QNX's own port (qnx-ports/openrc, the package oss.qnx.com ships) onto
# 0.64.4 as one patch. No Linux or BSD service scripts are installed (they
# manage /proc, devfs, mounts and kernel modules), and neither are openrc-init,
# fstabinfo and mountinfo: QNX starts from its own startup scripts and has no
# fstab. Under $PREFIX like every port: commands in bin and sbin, services and
# run levels in $PREFIX/etc (the run levels start empty), state in /run/openrc.
# No PAM, SELinux or audit (Linux only).
# openrc clears the environment before it runs a service; on QNX it keeps
# LD_LIBRARY_PATH (the patch), which /usr/local programs need for their libraries.
# The run-level directories start empty; a .keep in each (openrc skips dot
# files) keeps them in the package, which leaves out empty directories.
VERSION=0.64.4; GIT=https://github.com/OpenRC/openrc.git; REF=0.64.4
DEPS=""
BUILDSYS=meson
MESON_ARGS_EXTRA=( -Dbindir=bin -Dsbindir=sbin -Dsysconfdir="$PREFIX/etc" -Dpam=false -Dselinux=disabled -Daudit=disabled -Dbash-completions=false -Dzsh-completions=false -Dpkgconfig=true )
do_install() {
  DESTDIR="$STAGE" ninja -C "$B" install
  for r in boot default nonetwork shutdown sysinit; do : > "$STAGE$PREFIX/etc/runlevels/$r/.keep"; done
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
